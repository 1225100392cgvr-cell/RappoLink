import 'dart:async';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart' as sb;

import 'models.dart';
import 'supabase_config.dart';

/// Modo de horario (solo para la demostración en vivo):
/// auto = usa la hora real; dentro/fuera = fuerza el resultado.
enum ModoHorario { auto, dentro, fuera }

const diasSemana = ['Lunes', 'Martes', 'Miércoles', 'Jueves', 'Viernes'];

int minutos(String hhmm) {
  final p = hhmm.split(':');
  return int.parse(p[0]) * 60 + int.parse(p[1]);
}

String fmtHora(DateTime d) =>
    '${d.hour.toString().padLeft(2, '0')}:${d.minute.toString().padLeft(2, '0')}';

typedef _Json = Map<String, dynamic>;

/// Estado global (Provider + ChangeNotifier).
///
/// * `conSupabase: true`  → las cuentas viven en Supabase Auth y los datos en
///   PostgreSQL (tablas del modelo ER, ver supabase/schema.sql). Las listas
///   se actualizan en tiempo real con Supabase Realtime (`stream()`).
/// * `conSupabase: false` → datos de demostración en memoria (pruebas y modo
///   sin conexión).
class AppState extends ChangeNotifier {
  AppState({this.conSupabase = false}) {
    if (conSupabase) {
      listo = _iniciarSupabase();
    } else {
      _seedLocal();
      listo = Future.value();
    }
    // Revisa cada 30 s si ya toca entregar algún mensaje programado.
    _timer = Timer.periodic(
        const Duration(seconds: 30), (_) => entregarProgramados());
  }

  final bool conSupabase;

  /// Se completa cuando la app terminó de conectarse (la espera el splash).
  late final Future<void> listo;

  /// Mensaje si no se pudo conectar con Supabase al abrir la app.
  String? errorInicio;

  Timer? _timer;
  final List<StreamSubscription> _subs = [];
  StreamSubscription? _subGrupos;
  final Map<String, List<_Json>> _docs = {};
  final Set<String> _entregando = {};

  final List<Usuario> usuarios = [];
  final List<Asignacion> asignaciones = [];
  final List<String> materias = [];
  final List<String> grupos = [];
  final Map<String, List<HorarioDia>> horarios = {};
  final List<Conversacion> conversaciones = [];
  final List<MensajeProgramado> programados = [];

  String? _actualId;
  Usuario? _actualCache;

  Usuario? get actual {
    if (_actualId == null) return null;
    for (final u in usuarios) {
      if (u.id == _actualId) return u;
    }
    return _actualCache;
  }

  ModoHorario modoHorario = ModoHorario.auto;
  int _seq = 100;
  String _id(String p) => '$p${_seq++}';

  sb.SupabaseClient get _db => sb.Supabase.instance.client;
  sb.GoTrueClient get _auth => _db.auth;

  @override
  void dispose() {
    _timer?.cancel();
    _subGrupos?.cancel();
    for (final s in _subs) {
      s.cancel();
    }
    super.dispose();
  }

  // ------------------------------------------------- datos de demostración
  static const _demoUsuarios = <(String, String, String, String, Rol, String?)>[
    ('u1', 'Administrador RappoLink', 'admin@institucion.edu.mx', 'admin123', Rol.admin, null),
    ('u2', 'Carlos Ramírez', 'carlos@institucion.edu.mx', 'docente123', Rol.docente, null),
    ('u3', 'Laura Hernández', 'laura@institucion.edu.mx', 'docente123', Rol.docente, null),
    ('u4', 'Jorge Pérez', 'jorge@institucion.edu.mx', 'docente123', Rol.docente, null),
    ('u5', 'Ana Torres', 'ana@institucion.edu.mx', 'docente123', Rol.docente, null),
    ('u6', 'Ángel Méndez', 'angel@institucion.edu.mx', 'alumno123', Rol.alumno, 'GSI-51'),
    ('u7', 'Sofía García', 'sofia@institucion.edu.mx', 'alumno123', Rol.alumno, 'GSI-51'),
    ('u8', 'Luis Torres', 'luis@institucion.edu.mx', 'alumno123', Rol.alumno, 'GSI-41'),
    ('u9', 'Mariana Ruiz', 'mariana@institucion.edu.mx', 'alumno123', Rol.alumno, 'GSI-51'),
  ];

  static const _demoMaterias = [
    'Programación III',
    'Programación II',
    'Bases de Datos',
    'Matemáticas',
    'Inglés',
  ];

  static const _demoGrupos = ['GSI-41', 'GSI-51', 'GSI-52'];

  static const _demoAsignaciones = <(String, String, String)>[
    ('u2', 'Programación III', 'GSI-51'),
    ('u3', 'Bases de Datos', 'GSI-51'),
    ('u4', 'Matemáticas', 'GSI-51'),
    ('u5', 'Inglés', 'GSI-51'),
    ('u2', 'Programación II', 'GSI-41'),
  ];

  /// (alumno, docente, materia, noLeídosDocente, noLeídosAlumno,
  ///  [(de, texto, minutos atrás)])
  static const _demoConversaciones =
      <(String, String, String, int, int, List<(String, String, int)>)>[
    ('u6', 'u2', 'Programación III', 2, 1, [
      ('u2', 'Recuerda revisar la actividad 4.', 40),
      ('u6', 'Profe, tengo una duda sobre el punto 3.', 20),
      ('u6', 'Tengo una duda con la actividad', 18),
    ]),
    ('u7', 'u2', 'Programación III', 0, 0, [
      ('u7', 'Gracias, profesor', 90),
    ]),
    ('u8', 'u2', 'Programación II', 1, 0, [
      ('u8', '¿Se entrega hoy?', 130),
    ]),
  ];

  List<HorarioDia> _horarioBase() => [
        HorarioDia('Lunes', '08:00', '16:00', true),
        HorarioDia('Martes', '08:00', '16:00', true),
        HorarioDia('Miércoles', '10:00', '15:00', true),
        HorarioDia('Jueves', '08:00', '14:00', true),
        HorarioDia('Viernes', '08:00', '14:00', false),
      ];

  void _seedLocal() {
    for (final d in _demoUsuarios) {
      usuarios.add(Usuario(
          id: d.$1,
          nombre: d.$2,
          correo: d.$3,
          password: d.$4,
          rol: d.$5,
          grupo: d.$6));
    }
    materias.addAll(_demoMaterias);
    grupos.addAll(_demoGrupos);
    var i = 1;
    for (final a in _demoAsignaciones) {
      asignaciones.add(Asignacion(
          id: 'a${i++}', docenteId: a.$1, materia: a.$2, grupo: a.$3));
    }
    for (final u in usuarios.where((u) => u.rol == Rol.docente)) {
      horarios[u.id] = _horarioBase();
    }
    final now = DateTime.now();
    var j = 1;
    for (final c in _demoConversaciones) {
      conversaciones.add(Conversacion(
        id: 'c${j++}',
        alumnoId: c.$1,
        docenteId: c.$2,
        materia: c.$3,
        noLeidosDocente: c.$4,
        noLeidosAlumno: c.$5,
        mensajes: [
          for (final m in c.$6)
            Mensaje(
                deId: m.$1,
                texto: m.$2,
                hora: now.subtract(Duration(minutes: m.$3))),
        ],
      ));
    }
  }

  // --------------------------------------------------------------- Supabase
  Future<void> _iniciarSupabase() async {
    try {
      await _sembrar();
      _escucharGrupos();
      final u = _auth.currentUser;
      if (u != null) await _abrirSesion(u.id); // sesión guardada
    } catch (e) {
      errorInicio =
          'No se pudo conectar con Supabase. Revisa tu internet, la URL/clave y que ejecutaste supabase/schema.sql.\n($e)';
      notifyListeners();
    }
  }

  /// Ejecuta una escritura en segundo plano y registra el error si falla.
  void _bg(Future<dynamic> f) {
    f.then((_) {}, onError: (Object e) => debugPrint('Error en Supabase: $e'));
  }

  bool _yaExiste(sb.AuthException e) =>
      e.code == 'user_already_exists' ||
      e.code == 'email_exists' ||
      e.message.toLowerCase().contains('already registered');

  /// Crea la cuenta en Supabase Auth con un cliente aparte, para no cerrar
  /// la sesión actual (por ejemplo, cuando el administrador da de alta).
  Future<String> _crearCuenta(String correo, String pass,
      {bool reutilizar = false}) async {
    final sec = sb.SupabaseClient(SupabaseConfig.url, SupabaseConfig.anonKey,
        authOptions: const sb.AuthClientOptions(
            autoRefreshToken: false, authFlowType: sb.AuthFlowType.implicit));
    try {
      final r = await sec.auth.signUp(email: correo, password: pass);
      final id = r.user?.id;
      if (id == null) throw const sb.AuthException('No se pudo crear la cuenta.');
      if (r.session == null) {
        throw const sb.AuthException('Confirmación de correo activada',
            code: 'email_not_confirmed');
      }
      return id;
    } on sb.AuthException catch (e) {
      if (!reutilizar || !_yaExiste(e)) rethrow;
      final r =
          await sec.auth.signInWithPassword(email: correo, password: pass);
      return r.user!.id;
    } finally {
      await sec.dispose();
    }
  }

  List<_Json> _horarioRows(String docenteId, List<HorarioDia> h) => [
        for (var i = 0; i < h.length; i++)
          {
            'docente_id': docenteId,
            'dia': i + 1,
            'inicio': h[i].inicio,
            'fin': h[i].fin,
            'activo': h[i].activo,
          }
      ];

  /// La primera vez que se abre la app carga los datos de demostración
  /// (cuentas de prueba, materias, grupos, asignaciones y chats).
  Future<void> _sembrar() async {
    final cfg = await _db
        .from('config')
        .select('clave')
        .eq('clave', 'sembrado')
        .maybeSingle();
    if (cfg != null) return;

    final ids = <String, String>{};
    for (final d in _demoUsuarios) {
      ids[d.$1] = await _crearCuenta(d.$3, d.$4, reutilizar: true);
    }
    // Se escribe con la sesión del administrador (las reglas piden sesión).
    await _auth.signInWithPassword(
        email: _demoUsuarios.first.$3, password: _demoUsuarios.first.$4);

    await _db.from('grupos').upsert(
        [for (final g in _demoGrupos) {'nombre': g}],
        onConflict: 'nombre');
    await _db.from('materias').upsert(
        [for (final m in _demoMaterias) {'nombre': m}],
        onConflict: 'nombre');
    await _db.from('usuarios').upsert([
      for (final d in _demoUsuarios)
        {
          'id': ids[d.$1],
          'nombre': d.$2,
          'correo': d.$3,
          'rol': d.$5.name,
          'activo': true,
          'grupo': d.$6,
        }
    ]);
    await _db.from('horarios_atencion').upsert([
      for (final d in _demoUsuarios)
        if (d.$5 == Rol.docente) ..._horarioRows(ids[d.$1]!, _horarioBase())
    ]);
    await _db.from('asignaciones').upsert([
      for (final a in _demoAsignaciones)
        {'docente_id': ids[a.$1], 'materia': a.$2, 'grupo': a.$3}
    ], onConflict: 'docente_id,materia,grupo');

    final now = DateTime.now();
    for (final c in _demoConversaciones) {
      final conv = await _db
          .from('conversaciones')
          .upsert({
            'alumno_id': ids[c.$1],
            'docente_id': ids[c.$2],
            'materia': c.$3,
            'no_leidos_docente': c.$4,
            'no_leidos_alumno': c.$5,
          }, onConflict: 'alumno_id,docente_id,materia')
          .select('id')
          .single();
      await _db.from('mensajes').insert([
        for (final m in c.$6)
          {
            'conversacion_id': conv['id'],
            'de_id': ids[m.$1],
            'texto': m.$2,
            'hora': now
                .subtract(Duration(minutes: m.$3))
                .toUtc()
                .toIso8601String(),
          }
      ]);
    }
    await _db.from('config').upsert({'clave': 'sembrado', 'valor': true});
    await _auth.signOut();
  }

  /// Los grupos se leen sin sesión (los necesita la pantalla de registro).
  void _escucharGrupos() {
    _subGrupos?.cancel();
    _subGrupos =
        _db.from('grupos').stream(primaryKey: ['id']).listen((rows) {
      _docs['grupos'] = rows;
      _reconstruir();
    }, onError: (Object e) => debugPrint('Error leyendo grupos: $e'));
  }

  static const _tablas = <String, List<String>>{
    'usuarios': ['id'],
    'materias': ['id'],
    'asignaciones': ['id'],
    'horarios_atencion': ['docente_id', 'dia'],
    'conversaciones': ['id'],
    'mensajes': ['id'],
    'mensajes_programados': ['id'],
  };

  /// Escucha las tablas en tiempo real (Supabase Realtime).
  Future<void> _escuchar() async {
    await _dejarDeEscuchar();
    final primeros = <Future<void>>[];
    for (final t in _tablas.entries) {
      final primero = Completer<void>();
      _subs.add(_db.from(t.key).stream(primaryKey: t.value).listen((rows) {
        _docs[t.key] = rows;
        _reconstruir();
        if (!primero.isCompleted) primero.complete();
      }, onError: (Object e) {
        debugPrint('Error leyendo ${t.key}: $e');
        if (!primero.isCompleted) primero.complete();
      }));
      primeros.add(primero.future);
    }
    await Future.wait(primeros).timeout(const Duration(seconds: 15),
        onTimeout: () => const []);
  }

  Future<void> _dejarDeEscuchar() async {
    for (final s in _subs) {
      await s.cancel();
    }
    _subs.clear();
    _docs.removeWhere((k, _) => k != 'grupos');
  }

  List<_Json> _d(String tabla) => _docs[tabla] ?? const [];

  DateTime _fecha(Object? v) => v is String
      ? (DateTime.tryParse(v)?.toLocal() ?? DateTime.now())
      : DateTime.now();

  Usuario _usuarioDe(_Json m) => Usuario(
        id: '${m['id']}',
        nombre: '${m['nombre'] ?? ''}',
        correo: '${m['correo'] ?? ''}',
        rol: Rol.values.firstWhere((r) => r.name == m['rol'],
            orElse: () => Rol.alumno),
        activo: m['activo'] != false,
        grupo: m['grupo'] as String?,
      );

  /// Convierte las filas de las tablas en los modelos de la app.
  void _reconstruir() {
    usuarios
      ..clear()
      ..addAll(_d('usuarios').map(_usuarioDe))
      ..sort((a, b) {
        final r = a.rol.index.compareTo(b.rol.index);
        return r != 0 ? r : a.nombre.compareTo(b.nombre);
      });
    materias
      ..clear()
      ..addAll(_d('materias').map((m) => '${m['nombre']}'))
      ..sort();
    grupos
      ..clear()
      ..addAll(_d('grupos').map((m) => '${m['nombre']}'))
      ..sort();
    asignaciones
      ..clear()
      ..addAll(_d('asignaciones').map((m) => Asignacion(
          id: '${m['id']}',
          docenteId: '${m['docente_id']}',
          materia: '${m['materia']}',
          grupo: '${m['grupo']}')));

    horarios.clear();
    for (final m in _d('horarios_atencion')) {
      final id = '${m['docente_id']}';
      final dia = ((m['dia'] as num?)?.toInt() ?? 0) - 1;
      if (dia < 0 || dia > 4) continue;
      final h = horarios.putIfAbsent(id, _horarioBase);
      h[dia] = HorarioDia(diasSemana[dia], '${m['inicio']}', '${m['fin']}',
          m['activo'] == true);
    }
    for (final u in usuarios) {
      if (u.rol == Rol.docente) horarios.putIfAbsent(u.id, _horarioBase);
    }

    final porConv = <String, List<Mensaje>>{};
    final porId = <String, Mensaje>{};
    for (final m in _d('mensajes')) {
      final msg = Mensaje(
        id: '${m['id']}',
        deId: '${m['de_id']}',
        texto: '${m['texto'] ?? ''}',
        hora: _fecha(m['hora']),
        estado: m['estado'] == 'programado'
            ? EstadoMensaje.programado
            : EstadoMensaje.entregado,
        etiquetaEntrega: m['etiqueta_entrega'] as String?,
      );
      porId[msg.id] = msg;
      porConv.putIfAbsent('${m['conversacion_id']}', () => []).add(msg);
    }
    for (final l in porConv.values) {
      l.sort((a, b) => a.hora.compareTo(b.hora));
    }
    conversaciones
      ..clear()
      ..addAll(_d('conversaciones').map((m) => Conversacion(
            id: '${m['id']}',
            alumnoId: '${m['alumno_id']}',
            docenteId: '${m['docente_id']}',
            materia: '${m['materia']}',
            noLeidosDocente: (m['no_leidos_docente'] as num?)?.toInt() ?? 0,
            noLeidosAlumno: (m['no_leidos_alumno'] as num?)?.toInt() ?? 0,
            mensajes: porConv['${m['id']}'] ?? [],
          )));

    programados.clear();
    for (final m in _d('mensajes_programados')) {
      final msg = porId['${m['id']}'];
      if (msg == null || msg.estado != EstadoMensaje.programado) continue;
      programados.add(MensajeProgramado('${m['conversacion_id']}',
          '${m['texto'] ?? ''}', _fecha(m['entrega']), msg,
          id: '${m['id']}'));
    }
    notifyListeners();
  }

  Future<String?> _abrirSesion(String uid) async {
    final row =
        await _db.from('usuarios').select().eq('id', uid).maybeSingle();
    if (row == null) {
      await _auth.signOut();
      return 'Tu cuenta no tiene perfil en RappoLink. Contacta al administrador.';
    }
    final u = _usuarioDe(row);
    if (!u.activo) {
      await _auth.signOut();
      return 'Tu cuenta está desactivada. Contacta al administrador.';
    }
    await _escuchar();
    _actualCache = u;
    _actualId = uid;
    notifyListeners();
    return null;
  }

  Future<void> _guardarPerfil(
      String uid, String nombre, String correo, Rol rol, String? grupo) async {
    await _db.from('usuarios').insert({
      'id': uid,
      'nombre': nombre,
      'correo': correo,
      'rol': rol.name,
      'activo': true,
      'grupo': rol == Rol.alumno ? grupo : null,
    });
    if (rol == Rol.docente) {
      await _db
          .from('horarios_atencion')
          .upsert(_horarioRows(uid, _horarioBase()));
    }
  }

  String _mensajeAuth(sb.AuthException e) {
    if (e is sb.AuthRetryableFetchException) return 'Sin conexión a internet.';
    switch (e.code) {
      case 'invalid_credentials':
        return 'Correo o contraseña incorrectos.';
      case 'email_not_confirmed':
        return 'En Supabase desactiva "Confirm email" (Authentication → Sign In / Providers → Email).';
      case 'user_already_exists':
      case 'email_exists':
        return 'Ese correo ya está registrado.';
      case 'weak_password':
        return 'La contraseña es muy débil (mínimo 6 caracteres).';
      case 'email_address_invalid':
        return 'Correo no válido.';
      case 'over_request_rate_limit':
      case 'over_email_send_rate_limit':
        return 'Demasiados intentos. Espera un momento e inténtalo de nuevo.';
      case 'signup_disabled':
        return 'El registro está desactivado en Supabase.';
    }
    if (_yaExiste(e)) return 'Ese correo ya está registrado.';
    return e.message;
  }

  // ------------------------------------------------------------- consultas
  Usuario usuario(String id) => usuarios.firstWhere((u) => u.id == id,
      orElse: () => Usuario(
          id: id, nombre: 'Usuario', correo: '', rol: Rol.alumno));

  List<Usuario> get docentes =>
      usuarios.where((u) => u.rol == Rol.docente).toList();
  int contar(Rol r) => usuarios.where((u) => u.rol == r).length;

  List<Asignacion> asignacionesDe(String docenteId) =>
      asignaciones.where((a) => a.docenteId == docenteId).toList();

  /// Docentes que ve el alumno: asignaciones del grupo en el que está inscrito.
  List<Asignacion> docentesDeAlumno(Usuario alumno) =>
      asignaciones.where((a) => a.grupo == alumno.grupo).toList();

  List<Conversacion> conversacionesDe(Usuario u) {
    final l = conversaciones
        .where((c) => c.alumnoId == u.id || c.docenteId == u.id)
        // Al docente no le aparecen chats vacíos o solo con programados.
        .where((c) => c.alumnoId == u.id || ultimoVisible(c, u) != null)
        .toList();
    l.sort((a, b) {
      final ha = ultimoVisible(a, u)?.hora ?? DateTime(2000);
      final hb = ultimoVisible(b, u)?.hora ?? DateTime(2000);
      return hb.compareTo(ha);
    });
    return l;
  }

  /// Mensajes que puede ver [u] en la conversación: el docente no ve los
  /// mensajes programados hasta que se entregan.
  List<Mensaje> mensajesVisibles(Conversacion c, Usuario u) => u.id ==
          c.docenteId
      ? c.mensajes.where((m) => m.estado == EstadoMensaje.entregado).toList()
      : c.mensajes;

  Mensaje? ultimoVisible(Conversacion c, Usuario u) {
    final l = mensajesVisibles(c, u);
    return l.isEmpty ? null : l.last;
  }

  Conversacion conversacion(String id) =>
      conversaciones.firstWhere((c) => c.id == id);

  Conversacion? conversacionOrNull(String id) {
    for (final c in conversaciones) {
      if (c.id == id) return c;
    }
    return null;
  }

  int pendientesDocente(String docenteId) => conversaciones
      .where((c) => c.docenteId == docenteId)
      .fold(0, (s, c) => s + c.noLeidosDocente);

  int pendientesAlumno(String alumnoId) => conversaciones
      .where((c) => c.alumnoId == alumnoId)
      .fold(0, (s, c) => s + c.noLeidosAlumno);

  // --------------------------------------------------------------- horario
  bool dentroDeHorario(String docenteId) {
    if (modoHorario == ModoHorario.dentro) return true;
    if (modoHorario == ModoHorario.fuera) return false;
    final now = DateTime.now();
    if (now.weekday > 5) return false;
    final h = horarios[docenteId];
    if (h == null) return false;
    final d = h[now.weekday - 1];
    if (!d.activo) return false;
    final m = now.hour * 60 + now.minute;
    return m >= minutos(d.inicio) && m < minutos(d.fin);
  }

  /// Texto corto para mostrar disponibilidad del docente.
  String textoDisponibilidad(String docenteId) {
    if (dentroDeHorario(docenteId)) {
      final now = DateTime.now();
      final h = horarios[docenteId];
      if (modoHorario == ModoHorario.auto && h != null && now.weekday <= 5) {
        return 'Disponible hasta ${h[now.weekday - 1].fin}';
      }
      return 'Disponible ahora';
    }
    return 'Fuera de horario · ${proximaDisponibilidad(docenteId).etiqueta}';
  }

  Disponibilidad proximaDisponibilidad(String docenteId) {
    final now = DateTime.now();
    final h = horarios[docenteId] ?? [];
    if (h.isNotEmpty) {
      for (var i = 0; i < 8; i++) {
        final day = now.add(Duration(days: i));
        if (day.weekday > 5) continue;
        final d = h[day.weekday - 1];
        if (!d.activo) continue;
        final ini = minutos(d.inicio);
        final start =
            DateTime(day.year, day.month, day.day, ini ~/ 60, ini % 60);
        if (start.isAfter(now)) {
          final dia = i == 0
              ? 'Hoy'
              : i == 1
                  ? 'Mañana'
                  : diasSemana[day.weekday - 1];
          return Disponibilidad(start, '$dia · ${d.inicio}');
        }
      }
    }
    final t = now.add(const Duration(days: 1));
    return Disponibilidad(DateTime(t.year, t.month, t.day, 8), 'Mañana · 08:00');
  }

  void guardarHorarios(String docenteId, List<HorarioDia> nuevos) {
    horarios[docenteId] = nuevos.map((e) => e.copy()).toList();
    if (conSupabase) {
      _bg(_db
          .from('horarios_atencion')
          .upsert(_horarioRows(docenteId, horarios[docenteId]!)));
    }
    entregarProgramados();
    notifyListeners();
  }

  void setModoHorario(ModoHorario m) {
    modoHorario = m;
    entregarProgramados();
    notifyListeners();
  }

  /// Entrega los mensajes programados cuya hora ya llegó o cuyo docente
  /// ya está dentro de su horario (MENSAJES_PROGRAMADOS → MENSAJES).
  /// Devuelve cuántos se entregaron.
  int entregarProgramados({DateTime? ahora}) {
    final now = ahora ?? DateTime.now();
    final listos = programados.where((p) {
      final c = conversacionOrNull(p.conversacionId);
      if (c == null) return false;
      return !p.entrega.isAfter(now) || dentroDeHorario(c.docenteId);
    }).toList();
    if (listos.isEmpty) return 0;

    if (conSupabase) {
      if (actual == null) return 0;
      for (final p in listos) {
        if (_entregando.add(p.id)) {
          // La función SQL es segura si otro dispositivo ya lo entregó.
          _db
              .rpc('entregar_programado', params: {'p_id': p.id})
              .then((_) {}, onError: (Object e) {
            debugPrint('No se pudo entregar el mensaje programado: $e');
          }).whenComplete(() => _entregando.remove(p.id));
        }
      }
      return listos.length;
    }

    for (final p in listos) {
      final c = conversacion(p.conversacionId);
      p.mensaje
        ..estado = EstadoMensaje.entregado
        ..etiquetaEntrega = null
        ..hora = now;
      // Se mueve al final para que quede en orden de entrega.
      c.mensajes
        ..remove(p.mensaje)
        ..add(p.mensaje);
      c.noLeidosDocente++;
      programados.remove(p);
    }
    notifyListeners();
    return listos.length;
  }

  // ----------------------------------------------------------------- auth
  /// Devuelve null si todo está bien, o el mensaje de error.
  Future<String?> login(String correo, String pass) async {
    final c = correo.trim().toLowerCase();
    if (!conSupabase) {
      Usuario? u;
      for (final x in usuarios) {
        if (x.correo.toLowerCase() == c) u = x;
      }
      if (u == null) return 'No existe una cuenta con ese correo.';
      if (u.password != pass) return 'Contraseña incorrecta.';
      if (!u.activo) {
        return 'Tu cuenta está desactivada. Contacta al administrador.';
      }
      _actualId = u.id;
      notifyListeners();
      return null;
    }
    try {
      final r = await _auth.signInWithPassword(email: c, password: pass);
      return await _abrirSesion(r.user!.id);
    } on sb.AuthException catch (e) {
      return _mensajeAuth(e);
    } catch (e) {
      return 'No se pudo iniciar sesión: $e';
    }
  }

  Usuario _crearLocal(
      String nombre, String correo, String password, Rol rol, String? grupo) {
    final u = Usuario(
      id: _id('u'),
      nombre: nombre.trim(),
      correo: correo,
      password: password,
      rol: rol,
      grupo: rol == Rol.alumno
          ? (grupo ?? (grupos.isEmpty ? null : grupos.first))
          : null,
    );
    usuarios.add(u);
    if (rol == Rol.docente) horarios[u.id] = _horarioBase();
    return u;
  }

  Future<String?> registrar({
    required String nombre,
    required String correo,
    required String password,
    required Rol rol,
    String? grupo,
  }) async {
    final c = correo.trim().toLowerCase();
    if (!conSupabase) {
      if (usuarios.any((u) => u.correo.toLowerCase() == c)) {
        return 'Ese correo ya está registrado.';
      }
      _actualId = _crearLocal(nombre, c, password, rol, grupo).id;
      notifyListeners();
      return null;
    }
    try {
      final r = await _auth.signUp(email: c, password: password);
      if (r.user == null || r.session == null) {
        return _mensajeAuth(const sb.AuthException('Confirmación de correo activada',
            code: 'email_not_confirmed'));
      }
      await _guardarPerfil(r.user!.id, nombre.trim(), c, rol,
          grupo ?? (grupos.isEmpty ? null : grupos.first));
      return await _abrirSesion(r.user!.id);
    } on sb.AuthException catch (e) {
      return _mensajeAuth(e);
    } catch (e) {
      return 'No se pudo crear la cuenta: $e';
    }
  }

  Future<void> logout() async {
    _actualId = null;
    _actualCache = null;
    notifyListeners();
    if (conSupabase) {
      await _dejarDeEscuchar();
      await _auth.signOut();
    }
  }

  // ------------------------------------------------ administración (Admin)
  Future<String?> crearUsuario({
    required String nombre,
    required String correo,
    required String password,
    required Rol rol,
    String? grupo,
  }) async {
    final c = correo.trim().toLowerCase();
    if (usuarios.any((u) => u.correo.toLowerCase() == c)) {
      return 'Ese correo ya está registrado.';
    }
    if (!conSupabase) {
      _crearLocal(nombre, c, password, rol, grupo);
      notifyListeners();
      return null;
    }
    try {
      final uid = await _crearCuenta(c, password);
      await _guardarPerfil(uid, nombre.trim(), c, rol,
          grupo ?? (grupos.isEmpty ? null : grupos.first));
      return null;
    } on sb.AuthException catch (e) {
      return _mensajeAuth(e);
    } catch (e) {
      return 'No se pudo crear el usuario: $e';
    }
  }

  void cambiarRol(Usuario u, Rol r) {
    if (conSupabase) {
      _bg(_db.from('usuarios').update({
        'rol': r.name,
        if (r == Rol.alumno && u.grupo == null)
          'grupo': grupos.isEmpty ? null : grupos.first,
      }).eq('id', u.id));
      if (r == Rol.docente) {
        _bg(_db.from('horarios_atencion').upsert(
            _horarioRows(u.id, horarios[u.id] ?? _horarioBase())));
      }
      return;
    }
    u.rol = r;
    if (r == Rol.alumno) u.grupo ??= grupos.isEmpty ? null : grupos.first;
    if (r == Rol.docente) horarios.putIfAbsent(u.id, _horarioBase);
    notifyListeners();
  }

  void toggleActivo(Usuario u) {
    if (conSupabase) {
      _bg(_db.from('usuarios').update({'activo': !u.activo}).eq('id', u.id));
      return;
    }
    u.activo = !u.activo;
    notifyListeners();
  }

  void agregarMateria(String nombre) {
    final n = nombre.trim();
    if (n.isEmpty || materias.contains(n)) return;
    if (conSupabase) {
      _bg(_db.from('materias').insert({'nombre': n}));
      return;
    }
    materias.add(n);
    notifyListeners();
  }

  void agregarGrupo(String nombre) {
    final n = nombre.trim().toUpperCase();
    if (n.isEmpty || grupos.contains(n)) return;
    if (conSupabase) {
      _bg(_db.from('grupos').insert({'nombre': n}));
      return;
    }
    grupos.add(n);
    notifyListeners();
  }

  String? crearAsignacion(String docenteId, String materia, String grupo) {
    final dup = asignaciones.any((a) =>
        a.docenteId == docenteId && a.materia == materia && a.grupo == grupo);
    if (dup) return 'Esa asignación ya existe.';
    if (conSupabase) {
      _bg(_db.from('asignaciones').insert(
          {'docente_id': docenteId, 'materia': materia, 'grupo': grupo}));
      return null;
    }
    asignaciones.add(Asignacion(
        id: _id('a'), docenteId: docenteId, materia: materia, grupo: grupo));
    notifyListeners();
    return null;
  }

  // ------------------------------------------------------------ mensajería
  Future<Conversacion> conversacionPara(Usuario alumno, Asignacion a) async {
    for (final c in conversaciones) {
      if (c.alumnoId == alumno.id &&
          c.docenteId == a.docenteId &&
          c.materia == a.materia) {
        return c;
      }
    }
    var id = _id('c');
    if (conSupabase) {
      final row = await _db
          .from('conversaciones')
          .upsert({
            'alumno_id': alumno.id,
            'docente_id': a.docenteId,
            'materia': a.materia,
          }, onConflict: 'alumno_id,docente_id,materia')
          .select('id')
          .single();
      id = '${row['id']}';
      final ya = conversacionOrNull(id);
      if (ya != null) return ya;
    }
    final c = Conversacion(
        id: id, alumnoId: alumno.id, docenteId: a.docenteId, materia: a.materia);
    conversaciones.add(c);
    notifyListeners();
    return c;
  }

  void marcarLeida(String convId) {
    final c = conversacionOrNull(convId);
    final me = actual;
    if (c == null || me == null) return;
    String? campo;
    if (me.id == c.docenteId && c.noLeidosDocente > 0) {
      c.noLeidosDocente = 0;
      campo = 'no_leidos_docente';
    } else if (me.id == c.alumnoId && c.noLeidosAlumno > 0) {
      c.noLeidosAlumno = 0;
      campo = 'no_leidos_alumno';
    }
    if (campo == null) return;
    if (conSupabase) {
      _bg(_db.from('conversaciones').update({campo: 0}).eq('id', c.id));
    }
    notifyListeners();
  }

  void enviarMensaje(String convId, String texto) {
    final c = conversacion(convId);
    final me = actual!;
    final t = texto.trim();
    if (conSupabase) {
      _bg(_db.rpc('enviar_mensaje',
          params: {'p_conversacion': c.id, 'p_texto': t}));
      return;
    }
    c.mensajes.add(Mensaje(deId: me.id, texto: t, hora: DateTime.now()));
    if (me.id == c.alumnoId) {
      c.noLeidosDocente++;
    } else {
      c.noLeidosAlumno++;
    }
    notifyListeners();
  }

  void programarMensaje(String convId, String texto, Disponibilidad d) {
    final c = conversacion(convId);
    final me = actual!;
    final t = texto.trim();
    if (conSupabase) {
      _bg(_db.rpc('programar_mensaje', params: {
        'p_conversacion': c.id,
        'p_texto': t,
        'p_entrega': d.fecha.toUtc().toIso8601String(),
        'p_etiqueta': d.etiqueta,
      }));
      return;
    }
    final m = Mensaje(
      deId: me.id,
      texto: t,
      hora: DateTime.now(),
      estado: EstadoMensaje.programado,
      etiquetaEntrega: d.etiqueta,
    );
    c.mensajes.add(m);
    programados.add(MensajeProgramado(convId, t, d.fecha, m));
    notifyListeners();
  }
}
