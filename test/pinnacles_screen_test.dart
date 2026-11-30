import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import 'package:arcanos_mayores/data/pinnacles_data.dart';
import 'package:arcanos_mayores/screens/numerology/pinnacles_screen.dart';
import 'package:arcanos_mayores/services/database_service.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  testWidgets('PinnaclesScreen arranca sin perfil y ofrece elegir fecha',
      (tester) async {
    await tester.runAsync(() async {
      await tester.pumpWidget(
        const MaterialApp(home: PinnaclesScreen()),
      );
      await Future.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();
    expect(find.byType(PinnaclesScreen), findsOneWidget);
    expect(find.text('Elegir fecha'), findsOneWidget);
  });

  group('Contenido del Formato Pinaculo.xlsx', () {
    test('trae ficha de todos los números del cuadro', () {
      for (final n in [1, 2, 3, 4, 5, 6, 7, 8, 9, 11, 22, 33]) {
        final info = numerosPinaculo[n];
        expect(info, isNotNull, reason: 'falta el número $n');
        expect(info!.grupo, isNotEmpty);
        expect(info.palabraClave, isNotEmpty);
        expect(info.puntoDebil, isNotEmpty);
        expect(info.dones, isNotEmpty, reason: 'sin dones el $n');
        expect(info.sombras, isNotEmpty, reason: 'sin sombras el $n');
        expect(info.luz, isNotEmpty);
        expect(info.sombra, isNotEmpty);
      }
    });

    test('los maestros traen su propia ficha, no la del dígito base', () {
      expect(numerosPinaculo[11]!.titulo, contains('11'));
      expect(numerosPinaculo[22]!.titulo, contains('22'));
      expect(numerosPinaculo[33]!.titulo, contains('33'));
      expect(numerosPinaculo[11]!.dones, isNot(numerosPinaculo[2]!.dones));
    });

    test('las posiciones llevan el nombre del formato', () {
      final c = Pinaculos.calcular(DateTime(1984, 7, 18));
      expect(c.porLetra('D').nombreFormato, 'Misión');
      expect(c.porLetra('J').nombreFormato, 'Pareja o complemento');
      expect(c.porLetra('A').nombreFormato, 'Karma');
      expect(c.porLetra('O').nombreFormato, 'Intuición negativa');
      expect(c.porLetra('E').significado, isNull);
    });
  });

  testWidgets('el nombre del perfil llega al campo del informe y se puede cambiar',
      (tester) async {
    await tester.runAsync(() async {
      await DatabaseService.guardarPerfil({
        'nombre': 'Juancito Perez',
        'fechaNacimiento': '1984-07-18',
        'fechaCreacion': DateTime.now().toIso8601String(),
      });
      await tester.pumpWidget(const MaterialApp(home: PinnaclesScreen()));
      await Future.delayed(const Duration(milliseconds: 300));
    });
    await tester.pump();

    expect(find.text('Pináculo'), findsWidgets);
    expect(find.text('Nombre para el informe'), findsOneWidget);
    final campo = tester.widget<TextField>(find.byType(TextField).first);
    expect(campo.controller?.text, 'Juancito Perez');

    await tester.enterText(find.byType(TextField).first, 'Maria Gonzalez');
    await tester.pump();
    expect(tester.widget<TextField>(find.byType(TextField).first).controller?.text,
        'Maria Gonzalez');
  });
}
