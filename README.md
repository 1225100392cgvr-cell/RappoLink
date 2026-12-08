# RappoLink

> **Conecta. Comunica. Respeta.**

## 🎬 Demo del proyecto (Actividad 16)

Video de 1:42 min con los **3 roles**, cada uno con inicio y cierre de sesión:

https://github.com/user-attachments/assets/98d9de70-d39c-45d1-a1c5-d9f7a9da74ff

¿No se reproduce? **[Descargar el video](demo/RappoLink_Demo_Actividad16.mp4)**

| Rol | Actividad principal que se muestra |
|---|---|
| **Administrador** | Panel de control → Usuarios y roles → Gestión → crea una **nueva asignación** → cerrar sesión |
| **Docente** (Carlos) | Dashboard → edita su **horario de atención** → bandeja de chats → queda *Fuera de horario* → cerrar sesión |
| **Alumno** (Ángel) | Mis docentes → escribe al profesor fuera de horario → **mensaje programado** para el lunes 08:00 → cerrar sesión |

## 🚀 Página oficial de descarga

**[👉 https://1225100392cgvr-cell.github.io/mis-apps/rappolink/](https://1225100392cgvr-cell.github.io/mis-apps/rappolink/)**

Página de presentación de RappoLink con sus características, capturas de pantalla y **dos botones de descarga**:

| Botón | Para | Qué hace |
|---|---|---|
| **Descargar para Android** | Celulares Android | Descarga el instalador `RappoLink.apk` |
| **Abrir en iPhone** | iPhone (Safari) y computadora | Abre la versión web; en iPhone se agrega a inicio como app |

## 📑 Documentación del Proyecto Final

**Cliente:** Adriana Karina Ramírez Hernández — Docente de la materia de Administración, **EDUCEM** (San Luis de la Paz, Gto.)  
**Integrante:** Cristopher Gerardo Villanueva Ramírez · **Docente revisor:** Anastacio Rodríguez García

| Entregable | Enlace |
|---|---|
| 📊 Análisis de las pruebas con 10 usuarios (PDF) | [Ver en el repositorio](docs/Analisis_Pruebas_RappoLink.pdf) · [Ver en Drive](https://drive.google.com/file/d/1cty13998nS1kRk9Hl8Sua5ob_gjmg2_C/view) |
| 📁 Evidencia en la nube de las pruebas (análisis + respuestas) | [Carpeta "Pruebas con usuarios - RappoLink"](https://drive.google.com/drive/folders/1yvoUPtb3SnqHmWykh7WnjfaWtDRr45j2) |
| 📝 Encuesta aplicada (Google Forms) | [Abrir encuesta](https://docs.google.com/forms/d/e/1FAIpQLSdG1u2WjakAW8O4tjd1Yz3eBGOjHGBLjYlb-Yfe-l80aqg0wA/viewform) |
| 🎥 Video del cliente | [Ver en YouTube](https://youtube.com/shorts/G__53n_Lorw?feature=share) |
| ✉️ Carta de agradecimiento firmada por el cliente (formato CAEAM) | [Ver PDF](docs/Carta_agradecimiento_firmada_RappoLink.pdf) |
| 📁 Video y carta del cliente | [Carpeta "Cliente - Video y carta - RappoLink"](https://drive.google.com/drive/folders/1O5xeiC-lNd6v_ZSNa7Btm0MeVnyFrYC1) |

### Resultados de las pruebas con usuarios

10 personas probaron la app desde la web y el APK y contestaron la encuesta (escala 1 a 7):

| Dimensión | Promedio |
|---|---|
| Facilidad de uso | 5.97 |
| Calidad de la información | 5.77 |
| Calidad de la interfaz | 5.87 |
| **Promedio general** | **5.87 / 7** |

<p align="center">
  <a href="docs/Analisis_Pruebas_RappoLink.pdf"><img src="docs/analisis-1.jpg" width="45%" alt="Análisis de pruebas con usuarios"></a>
</p>

### Carta de agradecimiento del cliente

<p align="center">
  <a href="docs/Carta_agradecimiento_firmada_RappoLink.pdf"><img src="docs/carta_firmada-1.jpg" width="45%" alt="Carta de agradecimiento, página 1"></a>
  <a href="docs/Carta_agradecimiento_firmada_RappoLink.pdf"><img src="docs/carta_firmada-2.jpg" width="45%" alt="Carta de agradecimiento, página 2"></a>
</p>

> Firmada por el cliente. La firma del docente revisor se agrega al revisar la entrega.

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

Capturas reales de la app en funcionamiento (versión web), una por pantalla principal de cada rol.

### Inicio de sesión y Administrador

| <img src="https://github.com/user-attachments/assets/e62962bf-6b91-401b-9595-eedd92d29ca6" width="190" alt="Login con validación"><br><sub>Login con validación</sub> | <img src="https://github.com/user-attachments/assets/e215c42a-481f-4987-8119-da46ee10eb3a" width="190" alt="Panel de control"><br><sub>Panel de control</sub> | <img src="https://github.com/user-attachments/assets/c4617c78-2be9-4657-8d2e-0ca1c577474c" width="190" alt="Usuarios y roles"><br><sub>Usuarios y roles</sub> |
| :---: | :---: | :---: |
| <img src="https://github.com/user-attachments/assets/8522ff2b-a3a1-4f6a-9115-b49f31219ed2" width="190" alt="Asignaciones activas"><br><sub>Asignaciones activas</sub> | <img src="https://github.com/user-attachments/assets/38a0b5f5-fd4a-4dc0-aef6-f78bb03d1003" width="190" alt="Formulario nueva asignación"><br><sub>Formulario nueva asignación</sub> | <img src="https://github.com/user-attachments/assets/02d3f1b5-ea22-4962-81e1-76d66f634573" width="190" alt="Asignación creada"><br><sub>Asignación creada</sub> |

### Docente

| <img src="https://github.com/user-attachments/assets/723c7628-5884-4a84-bbc3-7fdc5ce1451a" width="190" alt="Dashboard del docente"><br><sub>Dashboard del docente</sub> | <img src="https://github.com/user-attachments/assets/eefd8a1a-2c46-4d15-ae50-6dd85ecbef77" width="190" alt="Formulario de horario"><br><sub>Formulario de horario</sub> | <img src="https://github.com/user-attachments/assets/66e643d2-4068-49a3-b68f-c51d15e571d0" width="190" alt="Bandeja de chats"><br><sub>Bandeja de chats</sub> | <img src="https://github.com/user-attachments/assets/bbfad181-b7fd-467f-a48b-5ef855759038" width="190" alt="Ahora está fuera de horario"><br><sub>Ahora está fuera de horario</sub> |
| :---: | :---: | :---: | :---: |

### Alumno

| <img src="https://github.com/user-attachments/assets/95aaac3a-b62f-4dfd-8adb-91c8065be2ef" width="190" alt="Mis docentes y disponibilidad"><br><sub>Mis docentes y disponibilidad</sub> | <img src="https://github.com/user-attachments/assets/e82430a4-4311-4005-84e1-81e122606999" width="190" alt="Mensaje programado fuera de horario"><br><sub>Mensaje programado fuera de horario</sub> |
| :---: | :---: |
