-- =====================================================================
-- RappoLink · Base de datos en Supabase (PostgreSQL)
-- Ejecuta TODO este archivo en: Supabase → SQL Editor → New query → Run
-- Se puede ejecutar varias veces sin problema.
-- Modelo ER: ROLES, USUARIOS, MATERIAS, GRUPOS, ASIGNACIONES,
--            HORARIOS_ATENCION, CONVERSACIONES, MENSAJES, MENSAJES_PROGRAMADOS
-- =====================================================================

create extension if not exists pgcrypto;

-- ------------------------------------------------------------- ROLES
create table if not exists public.roles (
  clave  text primary key,          -- 'admin' | 'docente' | 'alumno'
  nombre text not null
);
insert into public.roles (clave, nombre) values
  ('admin', 'Administrador'), ('docente', 'Docente'), ('alumno', 'Alumno')
on conflict (clave) do nothing;

-- ---------------------------------------------------- GRUPOS / MATERIAS
create table if not exists public.grupos (
  id     bigint generated always as identity primary key,
  nombre text not null unique
);

create table if not exists public.materias (
  id     bigint generated always as identity primary key,
  nombre text not null unique
);

-- ----------------------------------------------------------- USUARIOS
-- Perfil del usuario. La contraseña la guarda Supabase Auth (cifrada).
create table if not exists public.usuarios (
  id     uuid primary key references auth.users (id) on delete cascade,
  nombre text not null,
  correo text not null unique,
  rol    text not null references public.roles (clave),
  activo boolean not null default true,
  grupo  text references public.grupos (nombre) on update cascade on delete set null,
  creado timestamptz not null default now()
);

-- ------------------------------------------------------- ASIGNACIONES
create table if not exists public.asignaciones (
  id         bigint generated always as identity primary key,
  docente_id uuid not null references public.usuarios (id) on delete cascade,
  materia    text not null references public.materias (nombre) on update cascade,
  grupo      text not null references public.grupos (nombre) on update cascade,
  unique (docente_id, materia, grupo)
);

-- -------------------------------------------------- HORARIOS_ATENCION
-- dia: 1 = lunes … 5 = viernes. Horas en formato 'HH:MM'.
create table if not exists public.horarios_atencion (
  docente_id uuid not null references public.usuarios (id) on delete cascade,
  dia        smallint not null check (dia between 1 and 5),
  inicio     text not null check (inicio ~ '^\d{2}:\d{2}$'),
  fin        text not null check (fin ~ '^\d{2}:\d{2}$'),
  activo     boolean not null default true,
  primary key (docente_id, dia)
);

-- ----------------------------------------------------- CONVERSACIONES
create table if not exists public.conversaciones (
  id                uuid primary key default gen_random_uuid(),
  alumno_id         uuid not null references public.usuarios (id) on delete cascade,
  docente_id        uuid not null references public.usuarios (id) on delete cascade,
  materia           text not null,
  no_leidos_docente int not null default 0,
  no_leidos_alumno  int not null default 0,
  creada            timestamptz not null default now(),
  unique (alumno_id, docente_id, materia)
);

-- ----------------------------------------------------------- MENSAJES
create table if not exists public.mensajes (
  id               uuid primary key default gen_random_uuid(),
  conversacion_id  uuid not null references public.conversaciones (id) on delete cascade,
  de_id            uuid not null references public.usuarios (id) on delete cascade,
  texto            text not null,
  hora             timestamptz not null default now(),
  estado           text not null default 'entregado'
                   check (estado in ('entregado', 'programado')),
  etiqueta_entrega text
);

-- ------------------------------------------------ MENSAJES_PROGRAMADOS
-- Un mensaje escrito fuera de horario. Al entregarse se borra de aquí y el
-- mensaje pasa a estado 'entregado'.
create table if not exists public.mensajes_programados (
  id              uuid primary key references public.mensajes (id) on delete cascade,
  conversacion_id uuid not null references public.conversaciones (id) on delete cascade,
  remitente_id    uuid not null references public.usuarios (id) on delete cascade,
  texto           text not null,
  entrega         timestamptz not null
);

-- ------------------------------------------------------------- CONFIG
-- Marca si ya se cargaron los datos de demostración.
create table if not exists public.config (
  clave text primary key,
  valor jsonb
);

-- ============================================================ FUNCIONES
-- Envía un mensaje y suma 1 a los "no leídos" del otro participante.
create or replace function public.enviar_mensaje(p_conversacion uuid, p_texto text)
returns void language plpgsql security invoker set search_path = public as $$
declare
  c public.conversaciones;
begin
  select * into c from public.conversaciones where id = p_conversacion;
  if not found then
    raise exception 'Conversación no encontrada';
  end if;
  insert into public.mensajes (conversacion_id, de_id, texto)
  values (p_conversacion, auth.uid(), p_texto);
  if auth.uid() = c.alumno_id then
    update public.conversaciones set no_leidos_docente = no_leidos_docente + 1
    where id = p_conversacion;
  else
    update public.conversaciones set no_leidos_alumno = no_leidos_alumno + 1
    where id = p_conversacion;
  end if;
end $$;

-- Guarda un mensaje escrito fuera del horario del docente.
create or replace function public.programar_mensaje(
  p_conversacion uuid, p_texto text, p_entrega timestamptz, p_etiqueta text)
returns uuid language plpgsql security invoker set search_path = public as $$
declare
  m uuid;
begin
  insert into public.mensajes (conversacion_id, de_id, texto, estado, etiqueta_entrega)
  values (p_conversacion, auth.uid(), p_texto, 'programado', p_etiqueta)
  returning id into m;
  insert into public.mensajes_programados (id, conversacion_id, remitente_id, texto, entrega)
  values (m, p_conversacion, auth.uid(), p_texto, p_entrega);
  return m;
end $$;

-- Entrega un mensaje programado. Si otro dispositivo ya lo entregó, no hace nada.
create or replace function public.entregar_programado(p_id uuid)
returns boolean language plpgsql security invoker set search_path = public as $$
declare
  p public.mensajes_programados;
begin
  delete from public.mensajes_programados where id = p_id returning * into p;
  if not found then
    return false;
  end if;
  update public.mensajes
     set estado = 'entregado', hora = now(), etiqueta_entrega = null
   where id = p_id;
  update public.conversaciones set no_leidos_docente = no_leidos_docente + 1
   where id = p.conversacion_id;
  return true;
end $$;

-- ============================================== PERMISOS Y SEGURIDAD (RLS)
grant usage on schema public to anon, authenticated;
grant select, insert, update, delete on all tables in schema public to authenticated;
grant select on public.roles, public.grupos, public.config to anon;
grant execute on function public.enviar_mensaje(uuid, text) to authenticated;
grant execute on function public.programar_mensaje(uuid, text, timestamptz, text) to authenticated;
grant execute on function public.entregar_programado(uuid) to authenticated;

do $$
declare
  t text;
begin
  foreach t in array array['roles', 'grupos', 'materias', 'usuarios', 'asignaciones',
                           'horarios_atencion', 'conversaciones', 'mensajes',
                           'mensajes_programados', 'config'] loop
    execute format('alter table public.%I enable row level security', t);
    execute format('drop policy if exists "usuarios con sesion" on public.%I', t);
    execute format('create policy "usuarios con sesion" on public.%I
                    for all to authenticated using (true) with check (true)', t);
  end loop;
end $$;

-- Sin iniciar sesión solo se pueden leer roles, grupos (pantalla de registro)
-- y la configuración.
drop policy if exists "lectura publica" on public.roles;
create policy "lectura publica" on public.roles for select to anon using (true);
drop policy if exists "lectura publica" on public.grupos;
create policy "lectura publica" on public.grupos for select to anon using (true);
drop policy if exists "lectura publica" on public.config;
create policy "lectura publica" on public.config for select to anon using (true);

-- ============================================== TIEMPO REAL (Realtime)
do $$
declare
  t text;
begin
  foreach t in array array['grupos', 'materias', 'usuarios', 'asignaciones',
                           'horarios_atencion', 'conversaciones', 'mensajes',
                           'mensajes_programados'] loop
    begin
      execute format('alter publication supabase_realtime add table public.%I', t);
    exception when duplicate_object then
      null; -- ya estaba agregada
    end;
  end loop;
end $$;
