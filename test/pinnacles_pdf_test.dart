import 'dart:io';

import 'package:arcanos_mayores/services/pdf_export_service.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el informe de pinaculos incluye el contenido nuevo del formato', () async {
    final cuadro = Pinaculos.calcular(DateTime(1984, 7, 18));
    final pdf = await PdfExportService.buildPinnaclesPdf(
      cuadro: cuadro,
      nombre: 'Juancito Perez',
      fechaConsulta: DateTime(2026, 11, 28),
    );
    // Se escribe en el temporal del sistema: en CI esa ruta existe, una ruta
    // absoluta del homelab no.
    final f = File('${Directory.systemTemp.path}/pinaculos_18071984.pdf');
    await f.writeAsBytes(pdf.bytes);
    // ignore: avoid_print
    print('paginas=${pdf.paginas} escala=${pdf.escala} bytes=${pdf.bytes.length} -> ${f.path}');
    // La línea principal A-D va a fondo (varias páginas) y el resto del rombo
    // en filas de resumen: ya no hay tablas de reglas ni de las 15 casillas.
    expect(pdf.paginas, greaterThanOrEqualTo(4));
    expect(pdf.bytes.length, greaterThan(25000));
    expect(f.lengthSync(), pdf.bytes.length);
  });

  test('un cuadro con reto 0 tambien se exporta', () async {
    final cuadro = Pinaculos.calcular(DateTime(1990, 5, 5));
    final pdf = await PdfExportService.buildPinnaclesPdf(
      cuadro: cuadro,
      fechaConsulta: DateTime(2026, 11, 28),
    );
    expect(pdf.paginas, greaterThanOrEqualTo(2));
    expect(pdf.bytes.length, greaterThan(12000));
  });
}
