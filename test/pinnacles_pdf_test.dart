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
    // Se escribe en el temporal del sistema: en CI esa ruta existe, una ruta
    // absoluta del homelab no.
    final f = File('${Directory.systemTemp.path}/pinaculos_18071984.pdf');
    await f.writeAsBytes(pdf.bytes);
    // ignore: avoid_print
    print('paginas=${pdf.paginas} escala=${pdf.escala} bytes=${pdf.bytes.length} -> ${f.path}');
    expect(pdf.paginas, 2);
    expect(pdf.bytes.length, greaterThan(8000));
    expect(f.lengthSync(), pdf.bytes.length);
  });
}
