import 'dart:io';

import 'package:arcanos_mayores/services/pdf_export_service.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('el PDF de pinaculos cabe en 2 paginas', () async {
    final cuadro = Pinaculos.calcular(DateTime(1984, 7, 18));
    final pdf = await PdfExportService.buildPinnaclesPdf(
      cuadro: cuadro,
      nombre: 'Juancito Perez',
      fechaConsulta: DateTime(2026, 11, 28),
    );
    final f = File('/home/debianserver/.hermes/cache/scratch/pinaculos_18071984.pdf');
    await f.writeAsBytes(pdf.bytes);
    // ignore: avoid_print
    print('paginas=${pdf.paginas} escala=${pdf.escala} bytes=${pdf.bytes.length}');
    expect(pdf.paginas, 2);
    expect(pdf.bytes.length, greaterThan(8000));
  });
}
