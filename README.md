# RappoLink

> **Conecta. Comunica. Respeta.**

## 🎬 Demo del proyecto (Actividad 16)

Video de 1:42 min con los **3 roles**, cada uno con inicio y cierre de sesión:

**[▶ Ver video de la demo](demo/RappoLink_Demo_Actividad16.mp4)**

| Rol | Actividad principal que se muestra |
|---|---|
| **Administrador** | Panel de control → Usuarios y roles → Gestión → crea una **nueva asignación** → cerrar sesión |
| **Docente** (Carlos) | Dashboard → edita su **horario de atención** → bandeja de chats → queda *Fuera de horario* → cerrar sesión |
| **Alumno** (Ángel) | Mis docentes → escribe al profesor fuera de horario → **mensaje programado** para el lunes 08:00 → cerrar sesión |

## 🌐 Usar la app en línea (iPhone, Android y PC)

**[Abrir RappoLink en el navegador](https://1225100392cgvr-cell.github.io/RappoLink/)**

En iPhone: ábrelo en **Safari** → botón **Compartir** → **Agregar a inicio** para tenerla como app.

## 📲 Descargar la app (Android)

**[Descargar RappoLink.apk](https://github.com/1225100392cgvr-cell/RappoLink/raw/main/apk/RappoLink.apk)**

1. Abre el enlace desde tu celular Android y descarga el archivo.
2. Ábrelo y, si Android lo pide, permite *instalar apps de origen desconocido*.
3. Entra con una de las cuentas de prueba (hay botones de relleno en el login).

> Solo para Android. La app se conecta a la base de datos en Supabase, así que necesita internet.

## 1. Descripción breve

RappoLink es una app móvil (Flutter) de comunicación académica entre **alumnos y docentes** de una institución.
El acceso es con cuenta institucional y, según el **rol** del usuario, la app muestra una interfaz distinta.
Cada docente define su **horario de atención**; si un alumno escribe fuera de ese horario, el mensaje se
**programa** y se entrega en el siguiente periodo disponible.

Las pantallas siguen los mockups del documento *RappoLink_Mockups_Roles_ER* y el modelo ER:
`ROLES, USUARIOS, MATERIAS, GRUPOS, ASIGNACIONES, HORARIOS_ATENCION, CONVERSACIONES, MENSAJES, MENSAJES_PROGRAMADOS`.

## 2. Los 3 tipos de usuario y sus dashboards

| Rol | Dashboard | Pantallas |
|---|---|---|
| **Administrador** | Panel de control (resumen: usuarios, docentes, alumnos, grupos) | Usuarios y roles · Materias / Grupos / Asignaciones · Formulario nuevo usuario · Formulario nueva asignación · Perfil |
| **Docente** | "Hola, Carlos" (estado de horario, mis asignaciones, accesos rápidos) | Bandeja de chats · Chat · Horario de atención (formulario) · Perfil |
| **Alumno** | "Hola, Ángel" (horario institucional, accesos rápidos) | Mis docentes · Chats · Chat · Mensaje programado · Perfil |

Pantallas comunes: **Splash**, **Login** (con validación) y **Registro** (con selección de rol).

**Cuentas de prueba** (también hay botones de relleno en el login):

| Rol | Correo | Contraseña |
|---|---|---|
| Administrador | admin@institucion.edu.mx | admin123 |
| Docente | carlos@institucion.edu.mx | docente123 |
| Alumno | angel@institucion.edu.mx | alumno123 |

**Listas con datos dinámicos y estado vacío:** Usuarios, Asignaciones, Mis docentes y Chats (con búsqueda).
El estado vacío se ve, por ejemplo, con un alumno recién registrado en la pestaña *Chats* ("No hay conversaciones"),
o al buscar un texto sin coincidencias.

## 3. Manejo de estado elegido (y por qué)

**Provider + `ChangeNotifier`** (`lib/app_state.dart`).

- Es la solución recomendada por el equipo de Flutter para apps de tamaño medio y se entiende rápido.
- Un único `AppState` guarda sesión (rol), usuarios, asignaciones, horarios, conversaciones y mensajes programados.
- Las pantallas usan `context.watch<AppState>()`, así que cualquier cambio (crear usuario, enviar mensaje,
  guardar horario) se refleja al instante en todas las vistas.
- Las pestañas usan `IndexedStack`, por lo que **el estado persiste al navegar** entre pestañas, listas y formularios.
- `Root` decide qué mostrar según `AppState.actual` (Login o la interfaz del rol).

Estructura:

```
lib/
├── main.dart                 # runApp + Provider
├── theme.dart                # paleta de los mockups
├── models.dart               # entidades del ER
├── app_state.dart            # estado global y reglas de negocio
├── widgets.dart              # componentes reutilizables
└── screens/
    ├── splash_screen.dart    # splash + Root (router por rol)
    ├── auth_screens.dart     # login y registro
    ├── admin_screens.dart    # dashboard, usuarios, asignaciones, formularios
    ├── docente_screens.dart  # dashboard y horario de atención
    ├── alumno_screens.dart   # dashboard y mis docentes
    ├── chat_screens.dart     # bandeja, chat y mensaje programado
    └── perfil_screen.dart    # perfil + cerrar sesión
```

## 3b. Base de datos (Supabase)

Las cuentas usan **Supabase Auth** (contraseñas cifradas) y los datos viven en **PostgreSQL**,
con una tabla por entidad del ER: `roles, usuarios, materias, grupos, asignaciones,
horarios_atencion, conversaciones, mensajes, mensajes_programados` (ver `supabase/schema.sql`).
Las pantallas se actualizan en tiempo real con **Supabase Realtime**.

Configuración (una sola vez):
1. Crear el proyecto en supabase.com.
2. *SQL Editor* → pegar y ejecutar `supabase/schema.sql`.
3. *Authentication → Sign In / Providers → Email* → desactivar **Confirm email**.
4. Copiar *Project URL* y la *publishable/anon key* en `lib/supabase_config.dart`.

La primera vez que se abre la app crea las cuentas de prueba y los datos de ejemplo.
Si `supabase_config.dart` sigue en `PENDIENTE`, la app funciona sin conexión con datos de demostración.

## 4. Cómo ejecutar la app

Requisitos: Flutter **3.22 o superior** (Dart 3).

```bash
# 1) Genera las carpetas android/ios si aún no existen (no toca lib/ ni pubspec.yaml)
flutter create . --project-name rappolinkaplicacion --org mx.edu.rappolink

# 2) Dependencias
flutter pub get

# 3) Ejecutar en emulador o dispositivo físico
flutter run
```

> **Tip para la demo del horario:** en *Perfil → Demostración* puedes forzar "Dentro" o "Fuera" de horario
> para mostrar el flujo de **mensaje programado** sin esperar a una hora específica.
> Al cambiar a "Dentro" (o cuando llega la hora real del docente), los mensajes programados
> se **entregan automáticamente**: pasan a "entregado", aparecen en la bandeja del docente y suman a sus no leídos.
> El docente nunca ve un mensaje mientras está programado.

## 5. Demostración al docente

- Dispositivo/emulador usado: [Android/iOS · modelo/versión]
- Fecha y modalidad de la demostración: [presencial / videollamada]

Guion sugerido: splash → login (mostrar error de validación) → registro con rol → Admin (usuarios, nueva asignación)
→ cerrar sesión → Docente (horario, bandeja, chat) → Alumno (mis docentes, chat fuera de horario → programar)
→ estado vacío con un alumno nuevo.

## 6. Screenshots

### Splashscreen
![Splash](screenshots/01-splash.png)

### Autenticación
![Login](screenshots/02-login.png)
![Registro](screenshots/03-registro.png)

### Dashboards
![Dashboard Admin](screenshots/04-dashboard-admin.png)
![Dashboard Docente](screenshots/05-dashboard-docente.png)
![Dashboard Alumno](screenshots/06-dashboard-alumno.png)

### Listas
![Lista principal](screenshots/07-lista-principal.png)
![Lista detalle](screenshots/08-lista-detalle.png)
![Estado vacío](screenshots/09-lista-vacia.png)

### Formularios
![Formulario nuevo usuario](screenshots/10-formulario.png)
![Formulario horario](screenshots/10b-formulario-horario.png)

### Evidencia funcional
![Foto equipo](screenshots/11-foto-equipo.png)
![Navegación](screenshots/12-navegacion.png)
