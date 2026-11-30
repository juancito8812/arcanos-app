import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:arcanos_mayores/services/database_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  test('guarda, lista sin duplicar y borra un Pináculo', () async {
    for (final fila in await DatabaseService.obtenerPinaculosGuardados()) {
      await DatabaseService.eliminarPinaculoGuardado(fila['id'] as int);
    }

    await DatabaseService.guardarPinaculoGuardado({
      'nombre': 'Juancito Perez',
      'fechaNacimiento': DateTime(1984, 7, 18).toIso8601String(),
      'fechaCreacion': DateTime(2026, 11, 30, 10).toIso8601String(),
    });
    await DatabaseService.guardarPinaculoGuardado({
      'nombre': 'Maria Gonzalez',
      'fechaNacimiento': DateTime(1990, 5, 5).toIso8601String(),
      'fechaCreacion': DateTime(2026, 11, 30, 11).toIso8601String(),
    });

    var lista = await DatabaseService.obtenerPinaculosGuardados();
    expect(lista.length, 2);
    // el más reciente primero
    expect(lista.first['nombre'], 'Maria Gonzalez');

    // misma persona + misma fecha no duplica: actualiza la fila
    await DatabaseService.guardarPinaculoGuardado({
      'nombre': 'Juancito Perez',
      'fechaNacimiento': DateTime(1984, 7, 18).toIso8601String(),
      'fechaCreacion': DateTime(2026, 11, 30, 12).toIso8601String(),
    });
    lista = await DatabaseService.obtenerPinaculosGuardados();
    expect(lista.length, 2);
    expect(lista.first['nombre'], 'Juancito Perez');

    final id = lista.first['id'] as int;
    await DatabaseService.eliminarPinaculoGuardado(id);
    lista = await DatabaseService.obtenerPinaculosGuardados();
    expect(lista.length, 1);
    expect(lista.first['nombre'], 'Maria Gonzalez');

    for (final fila in lista) {
      await DatabaseService.eliminarPinaculoGuardado(fila['id'] as int);
    }
  });
}
