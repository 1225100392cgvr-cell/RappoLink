import 'package:flutter_test/flutter_test.dart';

import 'package:rappolinkaplicacion/app_state.dart';
import 'package:rappolinkaplicacion/models.dart';

void main() {
  test('El mensaje programado se oculta al docente y se entrega en horario',
      () async {
    final s = AppState();
    final alumno = s.usuarios.firstWhere((u) => u.id == 'u6'); // Ángel
    final docente = s.usuarios.firstWhere((u) => u.id == 'u2'); // Carlos
    final c = s.conversacion('c1');

    // El alumno escribe fuera de horario → se programa.
    s.setModoHorario(ModoHorario.fuera);
    expect(await s.login(alumno.correo, 'alumno123'), isNull);
    s.programarMensaje(c.id, 'Hola profe', s.proximaDisponibilidad('u2'));

    expect(s.programados.length, 1);
    expect(s.mensajesVisibles(c, alumno).last.texto, 'Hola profe');
    expect(s.mensajesVisibles(c, docente).any((m) => m.texto == 'Hola profe'),
        isFalse);
    final noLeidosAntes = c.noLeidosDocente;

    // El docente entra a su horario → se entrega.
    s.setModoHorario(ModoHorario.dentro);

    expect(s.programados, isEmpty);
    expect(s.mensajesVisibles(c, docente).last.texto, 'Hola profe');
    expect(c.mensajes.last.estado, EstadoMensaje.entregado);
    expect(c.noLeidosDocente, noLeidosAntes + 1);
    s.dispose();
  });
}
