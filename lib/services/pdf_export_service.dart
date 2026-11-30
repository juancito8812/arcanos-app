import 'dart:io';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../data/personal_numbers_data.dart';
import '../data/pinnacles_data.dart';
import '../models/daily_card.dart';
import '../models/destiny_matrix.dart';
import 'pinnacles.dart';

class PdfExportService {
  /// Quita acentos y caracteres fuera de WinAnsi: la fuente por defecto del
  /// paquete pdf (Helvetica) no los renderiza (mismo criterio que los otros PDF).
  static String _textoPdf(String s) {
    const map = {
      '\u2014': '-', '\u2013': '-', '\u2212': '-', '\u2012': '-', '\u2015': '-',
      '\u2026': '...', '\u2022': '\u00b7', '\u25cf': '\u00b7',
      '\u201c': '"', '\u201d': '"', '\u201e': '"',
      '\u2018': "'", '\u2019': "'", '\u201a': "'",
      '\u00a0': ' ', '\u202f': ' ', '\u2009': ' ', '\u200b': '',
      '\u2192': '->', '\u2265': '>=', '\u2264': '<=', '\u00bd': '1/2',
    };
    final limpio = s.splitMapJoin('', onNonMatch: (c) => map[c] ?? c);
    // Helvetica solo cubre latin-1: acentos, enie y signos (¿ ¡ « ») pasan tal cual;
    // el resto (emoji, simbolos fuera de latin-1) se descarta.
    return String.fromCharCodes(limpio.runes.where((r) => r < 0x100));
  }

  static Future<PdfGenerado> buildDailyCardPdf(DailyCard card) {
    pw.Document construir(double s) {
      final doc = pw.Document();
      doc.addPage(pw.MultiPage(
        margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 30),
        build: (ctx) => [
          pw.Center(
            child: pw.Text('PsicoTarot · Carta del Día',
              style: pw.TextStyle(fontSize: 22 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro)),
          ),
          pw.SizedBox(height: 8 * s),
          pw.Center(
            child: pw.Text(_textoPdf('${card.arcanoNombreRomano} - ${card.arcanoNombre}'),
              style: pw.TextStyle(fontSize: 18 * s, color: _purpura)),
          ),
          pw.SizedBox(height: 6 * s),
          pw.Divider(color: _dorado),
          pw.SizedBox(height: 10 * s),
          pw.Text('Fecha: ${card.date.day}/${card.date.month}/${card.date.year}',
            style: pw.TextStyle(fontSize: 11.4 * s, color: PdfColors.grey700)),
          pw.SizedBox(height: 14 * s),
          if (card.aiInterpretation != null) ...[
            pw.Text('INTERPRETACIÓN',
              style: pw.TextStyle(fontSize: 12.4 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro, letterSpacing: 0.7)),
            pw.SizedBox(height: 6 * s),
            pw.Text(_textoPdf(card.aiInterpretation!),
              style: pw.TextStyle(fontSize: 11.4 * s, lineSpacing: 2.7 * s, color: PdfColors.grey900)),
          ],
        ],
      ));
      return doc;
    }
    return _fitToOnePage(construir);
  }

  static Future<PdfGenerado> buildDestinyMatrixPdf(DestinyMatrix matrix) {
    pw.Document construir(double s) {
      final doc = pw.Document();
      doc.addPage(pw.MultiPage(
        margin: const pw.EdgeInsets.fromLTRB(36, 30, 36, 30),
        build: (ctx) => [
          pw.Center(
            child: pw.Text('PsicoTarot · Matriz del Destino',
              style: pw.TextStyle(fontSize: 22 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro)),
          ),
          pw.SizedBox(height: 8 * s),
          pw.Center(
            child: pw.Text(
              'Nacimiento: ${matrix.birthDate.day}/${matrix.birthDate.month}/${matrix.birthDate.year}',
              style: pw.TextStyle(fontSize: 14 * s, color: PdfColors.grey700)),
          ),
          pw.SizedBox(height: 6 * s),
          pw.Divider(color: _dorado),
          pw.SizedBox(height: 12 * s),
          ...matrix.positions.map((pos) => pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Text(_textoPdf('${pos.key}: ${pos.nombreRomano} - ${pos.nombre}'),
                style: pw.TextStyle(fontSize: 13 * s, color: PdfColors.grey900)),
              pw.SizedBox(height: 6 * s),
            ],
          )),
        ],
      ));
      return doc;
    }
    return _fitToOnePage(construir);
  }

  /// Genera el PDF y, si el contenido desborda, lo reencoge hasta que quepa
  /// en una sola pagina (el diseno se mantiene, solo cambia la escala).
  static Future<PdfGenerado> _fitToOnePage(
    pw.Document Function(double escala) construir, {
    double minEscala = 0.5,
  }) async {
    var escala = 1.0;
    var doc = construir(escala);
    var bytes = await doc.save();
    while (doc.document.pdfPageList.pages.length > 1 && escala > minEscala) {
      escala -= 0.04;
      doc = construir(escala);
      bytes = await doc.save();
    }
    return PdfGenerado(bytes, doc.document.pdfPageList.pages.length, escala);
  }


  static Future<void> shareDailyCardPdf(DailyCard card) async {
    final pdf = await buildDailyCardPdf(card);
    await _shareBytes(pdf.bytes, 'carta_del_dia.pdf');
  }

  static Future<void> shareDestinyMatrixPdf(DestinyMatrix matrix) async {
    final pdf = await buildDestinyMatrixPdf(matrix);
    await _shareBytes(pdf.bytes, 'matriz_destino.pdf');
  }

  /// PDF entregable de Numerologia Personal: Número de Vida y Año Personal
  /// con su lectura completa (esencia, dones, sombras, karma, año, recomendaciones).
  static const _purpura = PdfColor.fromInt(0xFF6A1B9A);
  static const _purpuraOscuro = PdfColor.fromInt(0xFF4A148C);
  static const _dorado = PdfColor.fromInt(0xFFB8860B);
  static const _fondoCard = PdfColor.fromInt(0xFFF7F1FA);

  static Future<void> sharePersonalNumbersPdf({
    required String nombreCompleto,
    required DateTime fechaNacimiento,
    required DateTime fechaConsulta,
    required int numeroVida,
    required int anoPersonal,
  }) async {
    final pdf = await buildPersonalNumbersPdf(
      nombreCompleto: nombreCompleto,
      fechaNacimiento: fechaNacimiento,
      fechaConsulta: fechaConsulta,
      numeroVida: numeroVida,
      anoPersonal: anoPersonal,
    );
    await _shareBytes(pdf.bytes, 'numeros_personales.pdf');
  }

  /// Construye el PDF y garantiza que salga en una sola pagina.
  static Future<PdfGenerado> buildPersonalNumbersPdf({
    required String nombreCompleto,
    required DateTime fechaNacimiento,
    required DateTime fechaConsulta,
    required int numeroVida,
    required int anoPersonal,
  }) async {
    final infoVida = vidaInfo[numeroVida]!;
    final infoAno = anoInfo[anoPersonal]!;

    // Todo el documento se construye a una escala s para poder reencogerlo
    // hasta que entre en una sola pagina.
    pw.Document construir(double s) {
      final doc = pw.Document();

      pw.Widget seccion(String titulo, String texto) => pw.Container(
        width: double.infinity,
        margin: pw.EdgeInsets.only(bottom: 10 * s),
        padding: pw.EdgeInsets.fromLTRB(14 * s, 9 * s, 14 * s, 10 * s),
        decoration: pw.BoxDecoration(
          color: _fondoCard,
          borderRadius: pw.BorderRadius.circular(6 * s),
          border: pw.Border.all(color: PdfColors.purple100, width: 0.8),
        ),
        child: pw.Column(
          crossAxisAlignment: pw.CrossAxisAlignment.start,
          children: [
            pw.Row(children: [
              pw.Container(width: 3.5 * s, height: 12 * s, color: _dorado, margin: pw.EdgeInsets.only(right: 6 * s)),
              pw.Expanded(
                child: pw.Text(_textoPdf(titulo.toUpperCase()),
                  style: pw.TextStyle(fontSize: 12.4 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro, letterSpacing: 0.7)),
              ),
            ]),
            pw.SizedBox(height: 5 * s),
            pw.Text(_textoPdf(texto),
              style: pw.TextStyle(fontSize: 11.4 * s, lineSpacing: 2.7 * s, color: PdfColors.grey900)),
          ],
        ),
      );

      pw.Widget numeroHero(int numero, String etiqueta) => pw.Column(
        children: [
          pw.Container(
            width: 74 * s, height: 74 * s,
            alignment: pw.Alignment.center,
            decoration: pw.BoxDecoration(
              shape: pw.BoxShape.circle,
              gradient: pw.LinearGradient(colors: const [_purpura, _purpuraOscuro], begin: pw.Alignment.topLeft, end: pw.Alignment.bottomRight),
              border: pw.Border.all(color: _dorado, width: 2),
            ),
            child: pw.Text('$numero',
              style: pw.TextStyle(fontSize: 32 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
          ),
          pw.SizedBox(height: 6 * s),
          pw.Text(_textoPdf(etiqueta),
            style: pw.TextStyle(fontSize: 10.4 * s, fontWeight: pw.FontWeight.bold, color: _dorado, letterSpacing: 0.8)),
        ],
      );

      pw.Widget tituloBloque(String t) => pw.Text(t,
        style: pw.TextStyle(fontSize: 14 * s, fontWeight: pw.FontWeight.bold, color: _purpura, letterSpacing: 1));

      doc.addPage(
        pw.MultiPage(
          margin: const pw.EdgeInsets.fromLTRB(36, 28, 36, 26),
          footer: (ctx) => pw.Container(
            padding: pw.EdgeInsets.only(top: 6 * s),
            decoration: const pw.BoxDecoration(border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.5))),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(_textoPdf(nombreCompleto),
                  style: pw.TextStyle(fontSize: 9.4 * s, color: PdfColors.grey600)),
                pw.Text('Numerología Personal',
                  style: pw.TextStyle(fontSize: 8 * s, color: PdfColors.grey600)),
              ],
            ),
          ),
          build: (ctx) => [
            pw.Container(
              width: double.infinity,
              padding: pw.EdgeInsets.symmetric(vertical: 22 * s, horizontal: 16 * s),
              decoration: pw.BoxDecoration(
                gradient: const pw.LinearGradient(colors: [_purpuraOscuro, _purpura]),
                borderRadius: pw.BorderRadius.circular(8 * s),
              ),
              child: pw.Column(
                children: [
                  pw.Text('NUMEROLOGÍA PERSONAL',
                    style: pw.TextStyle(fontSize: 23 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 2)),
                  pw.SizedBox(height: 4 * s),
                  pw.Container(width: 60 * s, height: 2, color: _dorado),
                  pw.SizedBox(height: 7 * s),
                  pw.Text(_textoPdf(nombreCompleto.toUpperCase()),
                    style: pw.TextStyle(fontSize: 16.5 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                  pw.SizedBox(height: 4 * s),
                  pw.Text(
                    'Nacimiento: ${fechaNacimiento.day}/${fechaNacimiento.month}/${fechaNacimiento.year}'
                    '   -   Consulta: ${fechaConsulta.day}/${fechaConsulta.month}/${fechaConsulta.year}',
                    style: pw.TextStyle(fontSize: 11.6 * s, color: PdfColors.purple100)),
                ],
              ),
            ),
            pw.SizedBox(height: 18 * s),
            pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceEvenly,
              children: [
                numeroHero(numeroVida, 'NÚMERO DE VIDA'),
                pw.Container(width: 1, height: 88 * s, color: PdfColors.grey300),
                numeroHero(anoPersonal, 'AÑO PERSONAL ${fechaConsulta.year}'),
              ],
            ),
            pw.SizedBox(height: 18 * s),
            tituloBloque('TU NÚMERO DE VIDA'),
            pw.SizedBox(height: 6 * s),
            seccion('Esencia', infoVida.esencia),
            seccion('Dones y habilidades', infoVida.dones),
            seccion('Sombras y debilidades', infoVida.sombras),
            seccion('Lección kármica', infoVida.karma),
            seccion('Recomendación', infoVida.recomendacion),
            pw.SizedBox(height: 11 * s),
            tituloBloque('TU AÑO PERSONAL EN ${fechaConsulta.year}'),
            pw.SizedBox(height: 6 * s),
            seccion('Lo positivo del año', infoAno.positivo),
            seccion('Lo negativo del año', infoAno.negativo),
            seccion('Recomendación', infoAno.recomendacion),
          ],
        ),
      );
      return doc;
    }

    return _fitToOnePage(construir);
  }

  // ── Pináculos ──────────────────────────────────────────────────────────

  /// Coordenadas relativas (0–1) del cuadro A–O, las mismas del rombo que
  /// se dibuja en pantalla (`_RomboPainter` de `pinnacles_screen.dart`).
  static const Map<String, List<double>> _romboPos = {
    'H': [0.373, 0.07],
    'G': [0.373, 0.19],
    'J': [0.90, 0.26],
    'I': [0.373, 0.33],
    'E': [0.217, 0.38],
    'F': [0.53, 0.38],
    'A': [0.10, 0.51],
    'B': [0.373, 0.51],
    'C': [0.647, 0.51],
    'D': [0.90, 0.51],
    'K': [0.217, 0.64],
    'L': [0.53, 0.64],
    'O': [0.373, 0.70],
    'M': [0.373, 0.82],
    'N': [0.373, 0.94],
  };

  static const List<List<String>> _romboLineas = [
    ['H', 'G'], ['G', 'I'],
    ['H', 'E'], ['H', 'F'], ['G', 'E'], ['G', 'F'],
    ['E', 'A'], ['E', 'B'], ['F', 'B'], ['F', 'C'],
    ['A', 'B'], ['B', 'C'], ['C', 'D'],
    ['H', 'J'], ['J', 'D'],
    ['A', 'K'], ['B', 'K'], ['B', 'L'], ['C', 'L'],
    ['K', 'M'], ['L', 'M'], ['K', 'O'], ['L', 'O'],
    ['M', 'N'],
  ];

  /// Comparte (o guarda) el informe completo de Pináculo.
  static Future<void> sharePinnaclesPdf({
    required CuadroPinaculo cuadro,
    String? nombre,
    DateTime? fechaConsulta,
  }) async {
    final pdf = await buildPinnaclesPdf(
      cuadro: cuadro,
      nombre: nombre,
      fechaConsulta: fechaConsulta,
    );
    final limpio = (nombre ?? '').trim();
    final archivo = limpio.isEmpty
        ? 'pinaculo.pdf'
        : 'pinaculo-${limpio.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '-').replaceAll(RegExp(r'^-+|-+$'), '')}.pdf';
    await _shareBytes(pdf.bytes, archivo, texto: 'Numerologia - Pinaculo');
  }

  /// Quita los rótulos del formato («Don:», «Sombras:») y los textos vacíos:
  /// en el Excel la primera fila de cada lista es el título de la lista.
  static List<String> _limpiarLista(List<String> items) {
    final rotulo = RegExp(r'^(don|dones|sombra|sombras|positivo|negativo|reto)\s*:?$',
        caseSensitive: false);
    return [
      for (final t in items)
        if (t.trim().isNotEmpty && !rotulo.hasMatch(t.trim())) t.trim(),
    ];
  }

  /// Informe completo de Pináculo.
  ///
  /// Página 1: el rombo A–O, las tres reglas del método y la síntesis.
  /// Página 2: las 15 casillas con su desglose y, a continuación, una ficha
  /// por cada número que aparece en el cuadro con grupo, planeta, palabra
  /// clave, punto débil, ángel, voz del miedo, **dones y sombras completos**
  /// (los mismos textos del `Formato Pinaculo.xlsx`) y el cierre de retos.
  static Future<PdfGenerado> buildPinnaclesPdf({
    required CuadroPinaculo cuadro,
    String? nombre,
    DateTime? fechaConsulta,
  }) async {
    final consulta = fechaConsulta ?? DateTime.now();
    final quien = (nombre == null || nombre.trim().isEmpty)
        ? 'Consulta de numerología'
        : nombre.trim();
    final f = cuadro.fecha;

    // Un bloque por número distinto del cuadro, en el orden en que se lee el
    // rombo: base, positivo y negativo (así no se repite el texto cinco veces).
    final Map<int, List<PosicionPinaculo>> porNumero = <int, List<PosicionPinaculo>>{};
    for (final p in cuadro.todas) {
      porNumero.putIfAbsent(p.numero, () => <PosicionPinaculo>[]).add(p);
    }
    final orden = porNumero.keys.toList(growable: false);

    final rojo = const PdfColor.fromInt(0xFF8C2F2F);
    final rojoSuave = const PdfColor.fromInt(0xFFFBF0F0);

    pw.Document construir(double s) {
      final doc = pw.Document();
      const margen = pw.EdgeInsets.fromLTRB(34, 28, 34, 26);

      pw.Widget cabecera() => pw.Container(
            width: double.infinity,
            padding: pw.EdgeInsets.symmetric(vertical: 15 * s, horizontal: 14 * s),
            decoration: pw.BoxDecoration(
              gradient: const pw.LinearGradient(colors: [_purpuraOscuro, _purpura]),
              borderRadius: pw.BorderRadius.circular(8 * s),
            ),
            child: pw.Column(
              children: [
                pw.Text('NUMEROLOGÍA · PINÁCULO',
                    style: pw.TextStyle(fontSize: 19 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.white, letterSpacing: 1.6)),
                pw.SizedBox(height: 4 * s),
                pw.Container(width: 54 * s, height: 2, color: _dorado),
                pw.SizedBox(height: 6 * s),
                pw.Text(_textoPdf(quien.toUpperCase()),
                    style: pw.TextStyle(fontSize: 14 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                pw.SizedBox(height: 3 * s),
                pw.Text(
                    'Nacimiento: ${f.day}/${f.month}/${f.year}'
                    '   -   Consulta: ${consulta.day}/${consulta.month}/${consulta.year}',
                    style: pw.TextStyle(fontSize: 10.6 * s, color: PdfColors.purple100)),
              ],
            ),
          );

      // Un nodo del rombo: letra pequeña arriba, número grande debajo.
      pw.Widget nodo(PosicionPinaculo p, double d) {
        final color = p.esMaestro
            ? _dorado
            : p.letra.codeUnitAt(0) >= 0x4B
                ? rojo
                : _purpura;
        return pw.Container(
          width: d,
          height: d,
          alignment: pw.Alignment.center,
          decoration: pw.BoxDecoration(
            shape: pw.BoxShape.circle,
            color: PdfColors.white,
            border: pw.Border.all(color: color, width: p.esMaestro ? 1.8 : 1),
          ),
          child: pw.Column(
            mainAxisAlignment: pw.MainAxisAlignment.center,
            children: [
              pw.Text(p.letra,
                  style: pw.TextStyle(fontSize: 0.26 * d, height: 1, fontWeight: pw.FontWeight.bold, color: color)),
              pw.Text('${p.numero}',
                  style: pw.TextStyle(fontSize: 0.42 * d, height: 1.05, fontWeight: pw.FontWeight.bold, color: PdfColors.grey900)),
            ],
          ),
        );
      }

      pw.Widget rombo() {
        final ancho = 236 * s;
        final alto = ancho * 520 / 360;
        final d = ancho * 0.088;
        return pw.Center(
          child: pw.SizedBox(
            width: ancho,
            height: alto,
            child: pw.Stack(
              children: [
                pw.Positioned(
                  left: 0,
                  top: 0,
                  child: pw.CustomPaint(
                    size: PdfPoint(ancho, alto),
                    painter: (canvas, size) {
                      canvas.setStrokeColor(PdfColor.fromInt(0xFFB4AAC8));
                      canvas.setLineWidth(0.9);
                      for (final linea in _romboLineas) {
                        final a = _romboPos[linea[0]]!;
                        final b = _romboPos[linea[1]]!;
                        canvas.moveTo(a[0] * size.x, size.y - a[1] * size.y);
                        canvas.lineTo(b[0] * size.x, size.y - b[1] * size.y);
                        canvas.strokePath();
                      }
                    },
                  ),
                ),
                for (final p in cuadro.todas)
                  pw.Positioned(
                    left: _romboPos[p.letra]![0] * ancho - d / 2,
                    top: _romboPos[p.letra]![1] * alto - d / 2,
                    child: nodo(p, d),
                  ),
              ],
            ),
          ),
        );
      }

      pw.Widget nota(String texto) => pw.Text(_textoPdf(texto),
          textAlign: pw.TextAlign.center,
          style: pw.TextStyle(fontSize: 9.2 * s, color: PdfColors.grey700));

      pw.Widget tituloBloque(String t) => pw.Row(
            children: [
              pw.Container(width: 3.5 * s, height: 12 * s, color: _dorado),
              pw.SizedBox(width: 6 * s),
              pw.Text(_textoPdf(t),
                  style: pw.TextStyle(fontSize: 12.6 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro, letterSpacing: 0.9)),
            ],
          );

      pw.Widget regla(String n, String texto) => pw.Container(
            margin: pw.EdgeInsets.only(bottom: 4 * s),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Container(
                  width: 14 * s,
                  height: 14 * s,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(shape: pw.BoxShape.circle, color: _purpuraOscuro),
                  child: pw.Text(n, style: pw.TextStyle(fontSize: 8 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.white)),
                ),
                pw.SizedBox(width: 6 * s),
                pw.Expanded(
                  child: pw.Text(_textoPdf(texto),
                      style: pw.TextStyle(fontSize: 8.8 * s, lineSpacing: 2.1 * s, color: PdfColors.grey800)),
                ),
              ],
            ),
          );

      pw.Widget hero(String etiqueta, int numero, String detalle, PdfColor color) => pw.Container(
            height: 64 * s,
            margin: pw.EdgeInsets.only(right: 5 * s),
            padding: pw.EdgeInsets.symmetric(vertical: 6 * s, horizontal: 4 * s),
            decoration: pw.BoxDecoration(
              color: _fondoCard,
              border: pw.Border(top: pw.BorderSide(color: color, width: 2)),
            ),
            child: pw.Column(
              mainAxisAlignment: pw.MainAxisAlignment.center,
              children: [
                pw.Text('$numero',
                    style: pw.TextStyle(fontSize: 20 * s, height: 1, fontWeight: pw.FontWeight.bold, color: color)),
                pw.SizedBox(height: 2 * s),
                pw.Text(_textoPdf(etiqueta.toUpperCase()),
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(fontSize: 7 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro, letterSpacing: 0.4)),
                pw.SizedBox(height: 2 * s),
                pw.Text(_textoPdf(detalle),
                    textAlign: pw.TextAlign.center,
                    style: pw.TextStyle(fontSize: 7 * s, color: PdfColors.grey700)),
              ],
            ),
          );

      pw.Widget filaCasilla(PosicionPinaculo p) => pw.Container(
            padding: pw.EdgeInsets.symmetric(vertical: 2.8 * s, horizontal: 5 * s),
            decoration: const pw.BoxDecoration(
              border: pw.Border(bottom: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
            ),
            child: pw.Row(
              crossAxisAlignment: pw.CrossAxisAlignment.center,
              children: [
                pw.SizedBox(
                  width: 13 * s,
                  child: pw.Text(p.letra,
                      style: pw.TextStyle(fontSize: 9.4 * s, fontWeight: pw.FontWeight.bold, color: _purpura)),
                ),
                pw.Container(
                  width: 20 * s,
                  height: 20 * s,
                  alignment: pw.Alignment.center,
                  decoration: pw.BoxDecoration(
                    shape: pw.BoxShape.circle,
                    color: _fondoCard,
                    border: pw.Border.all(color: p.esMaestro ? _dorado : _purpura, width: 1),
                  ),
                  child: pw.Text('${p.numero}',
                      style: pw.TextStyle(fontSize: 9.2 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro)),
                ),
                pw.SizedBox(width: 7 * s),
                pw.SizedBox(
                  width: 112 * s,
                  child: pw.Column(
                    crossAxisAlignment: pw.CrossAxisAlignment.start,
                    children: [
                      pw.Text(_textoPdf(p.nombreFormato),
                          style: pw.TextStyle(fontSize: 9 * s, fontWeight: pw.FontWeight.bold, color: PdfColors.grey800)),
                      pw.Text(_textoPdf(p.titulo),
                          style: pw.TextStyle(fontSize: 7.2 * s, color: PdfColors.grey600)),
                    ],
                  ),
                ),
                pw.Expanded(
                  child: pw.Text(_textoPdf(p.desglose),
                      style: pw.TextStyle(fontSize: 8.4 * s, color: PdfColors.grey700)),
                ),
              ],
            ),
          );

      pw.Widget destacado(String etiqueta, String texto, PdfColor color) => pw.Container(
            margin: pw.EdgeInsets.only(bottom: 5 * s),
            padding: pw.EdgeInsets.fromLTRB(7 * s, 4 * s, 8 * s, 5 * s),
            decoration: pw.BoxDecoration(
              color: _fondoCard,
              border: pw.Border(left: pw.BorderSide(color: color, width: 2.2)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Text(_textoPdf(etiqueta),
                    style: pw.TextStyle(fontSize: 7.4 * s, fontWeight: pw.FontWeight.bold, color: color, letterSpacing: 0.6)),
                pw.SizedBox(height: 1.6 * s),
                pw.Text(_textoPdf(texto),
                    style: pw.TextStyle(fontSize: 8.8 * s, lineSpacing: 2.1 * s, color: PdfColors.grey900)),
              ],
            ),
          );

      pw.Widget etiquetaLista(String t, PdfColor color) => pw.Container(
            margin: pw.EdgeInsets.only(top: 4 * s, bottom: 2 * s),
            child: pw.Text(_textoPdf(t),
                style: pw.TextStyle(fontSize: 7.6 * s, fontWeight: pw.FontWeight.bold, color: color, letterSpacing: 0.7)),
          );

      // Cada viñeta es su propio widget: así el flujo de la página puede
      // cortar una lista larga sin desbordarse.
      pw.Widget vineta(String t, PdfColor color) => pw.Row(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Container(
                width: 2 * s,
                height: 2 * s,
                margin: pw.EdgeInsets.only(top: 3.6 * s, right: 4 * s),
                decoration: pw.BoxDecoration(shape: pw.BoxShape.circle, color: color),
              ),
              pw.Expanded(
                child: pw.Text(_textoPdf(t),
                    style: pw.TextStyle(fontSize: 8.2 * s, lineSpacing: 1.9 * s, color: PdfColors.grey800)),
              ),
            ],
          );

      // Cada viñeta va suelta y no agrupada en un Column: los bloques que no
      // se pueden partir los pinta pdf fuera del margen y se montan encima del
      // pie de página. Sueltas, MultiPage las reparte sin solaparse.
      List<pw.Widget> lista(String titulo, List<String> items, PdfColor color) {
        if (items.isEmpty) return const [];
        return [
          etiquetaLista(titulo, color),
          for (final t in items) vineta(t, color),
        ];
      }

      List<pw.Widget> ficha(int numero) {
        final info = numerosPinaculo[numero];
        final sitios = porNumero[numero] ?? const <PosicionPinaculo>[];
        final maestro = numero == 11 || numero == 22 || numero == 33;
        final base = numero == 11
            ? 2
            : numero == 22
                ? 4
                : numero == 33
                    ? 6
                    : numero;
        final color = maestro ? _dorado : _purpura;
        final dones = _limpiarLista(info?.dones ?? const <String>[]);
        final sombras = _limpiarLista(info?.sombras ?? const <String>[]);
        final donde = sitios
            .map((p) => '${p.letra} · ${_textoPdf(p.nombreFormato)}${p.letra.codeUnitAt(0) >= 0x4B ? ' (neg.)' : ' (pos.)'}')
            .join('     ');
        final sello = [info?.sello ?? '', info?.palabraClave ?? '']
            .where((e) => e.trim().isNotEmpty)
            .join('   ·   ');
        return [
          pw.Container(
            margin: pw.EdgeInsets.only(top: 6 * s, bottom: 5 * s),
            padding: pw.EdgeInsets.fromLTRB(9 * s, 7 * s, 9 * s, 7 * s),
            decoration: pw.BoxDecoration(
              color: _fondoCard,
              border: pw.Border(left: pw.BorderSide(color: color, width: 3)),
            ),
            child: pw.Column(
              crossAxisAlignment: pw.CrossAxisAlignment.start,
              children: [
                pw.Row(
                  children: [
                    pw.Container(
                      width: 34 * s,
                      height: 34 * s,
                      alignment: pw.Alignment.center,
                      decoration: pw.BoxDecoration(
                        shape: pw.BoxShape.circle,
                        color: PdfColors.white,
                        border: pw.Border.all(color: color, width: 1.4),
                      ),
                      child: pw.Text('$numero',
                          style: pw.TextStyle(fontSize: 15 * s, fontWeight: pw.FontWeight.bold, color: color)),
                    ),
                    pw.SizedBox(width: 8 * s),
                    pw.Expanded(
                      child: pw.Column(
                        crossAxisAlignment: pw.CrossAxisAlignment.start,
                        children: [
                          pw.Text(_textoPdf((info?.titulo ?? 'Reto').toUpperCase()),
                              style: pw.TextStyle(fontSize: 10.4 * s, fontWeight: pw.FontWeight.bold, color: _purpuraOscuro, letterSpacing: 0.5)),
                          if (sello.isNotEmpty) ...[
                            pw.SizedBox(height: 1 * s),
                            pw.Text(_textoPdf(sello),
                                style: pw.TextStyle(fontSize: 8.2 * s, color: PdfColors.grey700)),
                          ],
                        ],
                      ),
                    ),
                  ],
                ),
                if (donde.isNotEmpty) ...[
                  pw.SizedBox(height: 4 * s),
                  pw.Text('Aparece en: $donde',
                      style: pw.TextStyle(fontSize: 7.8 * s, fontWeight: pw.FontWeight.bold, color: _purpura)),
                ],
                if (maestro) ...[
                  pw.SizedBox(height: 2.5 * s),
                  pw.Text('Número maestro: arriba se conserva el $numero; abajo vibra en $base.',
                      style: pw.TextStyle(fontSize: 7.8 * s, color: PdfColors.grey700)),
                ],
              ],
            ),
          ),
          if (info == null)
            destacado('RETO', retoCero, rojo)
          else ...[
            destacado('EL ÁNGEL · LO QUE HACE BIEN', info.luz, color),
            destacado('LA VOZ DEL MIEDO · SU SOMBRA', info.sombra, rojo),
            if (info.puntoDebil.trim().isNotEmpty)
              pw.Container(
                margin: pw.EdgeInsets.only(bottom: 4 * s),
                child: pw.Text(_textoPdf('Punto débil: ${info.puntoDebil}'),
                    style: pw.TextStyle(fontSize: 8.2 * s, fontStyle: pw.FontStyle.italic, color: rojo)),
              ),
            ...lista('DONES', dones, color),
            ...lista('SOMBRAS', sombras, rojo),
          ],
        ];
      }

      pw.Widget footer(pw.Context ctx) => pw.Container(
            padding: pw.EdgeInsets.only(top: 5 * s),
            decoration: const pw.BoxDecoration(
              border: pw.Border(top: pw.BorderSide(color: PdfColors.grey300, width: 0.5)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text(_textoPdf(quien),
                    style: pw.TextStyle(fontSize: 8.6 * s, color: PdfColors.grey600)),
                pw.Text('Numerología · Pináculo  ·  página ${ctx.pageNumber} de ${ctx.pagesCount}',
                    style: pw.TextStyle(fontSize: 8 * s, color: PdfColors.grey600)),
              ],
            ),
          );

      // Página 1: el cuadro, las reglas y la síntesis.
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: margen,
          footer: footer,
          build: (ctx) => [
            cabecera(),
            pw.SizedBox(height: 9 * s),
            rombo(),
            pw.SizedBox(height: 4 * s),
            nota('Arriba (+): lo que ya tienes, tu ángel. Abajo (-): la misma energía en sombra, la voz del miedo.'),
            pw.SizedBox(height: 11 * s),
            tituloBloque('LAS TRES REGLAS DEL MÉTODO'),
            pw.SizedBox(height: 5 * s),
            regla('1', 'Día, mes y año se reducen por separado y después se suman. Cada casilla muestra su cuenta en el desglose.'),
            regla('2', 'Arriba (+), los maestros 11, 22 y 33 se conservan tal como salen.'),
            regla('3', 'Abajo (-), el maestro baja a su base (11 a 2, 22 a 4, 33 a 6) y todo se reduce a un dígito; el 0 significa que están todos los retos a la vez.'),
            pw.SizedBox(height: 11 * s),
            tituloBloque('TU SÍNTESIS'),
            pw.SizedBox(height: 6 * s),
            pw.Row(
              children: [
                pw.Expanded(child: hero('Misión (D)', cuadro.mision, cuadro.porLetra('D').titulo, _purpura)),
                pw.Expanded(child: hero('Pareja (J)', cuadro.pareja, cuadro.porLetra('J').titulo, _purpura)),
                pw.Expanded(child: hero('Angelito (I)', cuadro.intuicion, 'intuición positiva', _dorado)),
                pw.Expanded(child: hero('Diablito (O)', cuadro.intuicionNegativa, 'intuición negativa', rojo)),
              ],
            ),
            pw.Container(
              margin: pw.EdgeInsets.only(top: 7 * s),
              padding: pw.EdgeInsets.symmetric(vertical: 6 * s, horizontal: 7 * s),
              decoration: pw.BoxDecoration(
                color: rojoSuave,
                border: pw.Border(left: pw.BorderSide(color: rojo, width: 2.4)),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('LOS CUATRO RETOS (K, L, M, N)',
                      style: pw.TextStyle(fontSize: 7.6 * s, fontWeight: pw.FontWeight.bold, color: rojo, letterSpacing: 0.7)),
                  pw.SizedBox(height: 3 * s),
                  for (final letra in const ['K', 'L', 'M', 'N'])
                    pw.Text(
                      _textoPdf('$letra · ${cuadro.paraLetra(letra)} - '
                          '${cuadro.paraLetra(letra) == 0 ? 'Todos los retos' : (nombreReto[cuadro.paraLetra(letra)] ?? '')}'),
                      style: pw.TextStyle(fontSize: 8.4 * s, color: PdfColors.grey800),
                    ),
                ],
              ),
            ),
            if (cuadro.retos.contains(0)) ...[
              pw.SizedBox(height: 3 * s),
              nota(retoCero),
            ],
          ],
        ),
      );

      // Página 2 y siguientes: las 15 casillas y las fichas completas.
      doc.addPage(
        pw.MultiPage(
          pageFormat: PdfPageFormat.a4,
          margin: margen,
          footer: footer,
          build: (ctx) => [
            tituloBloque('LAS 15 CASILLAS · CÓMO SE CALCULA CADA UNA'),
            pw.SizedBox(height: 5 * s),
            for (final p in cuadro.todas) filaCasilla(p),
            pw.SizedBox(height: 12 * s),
            tituloBloque('TUS NÚMEROS, CON TODO SU SIGNIFICADO'),
            pw.SizedBox(height: 2 * s),
            nota('Un bloque por número distinto del cuadro, con el texto completo del formato: dones, sombras, ángel y voz del miedo.'),
            for (final numero in orden) ...ficha(numero),
            pw.SizedBox(height: 10 * s),
            tituloBloque('LOS RETOS, EN PALABRAS'),
            pw.SizedBox(height: 4 * s),
            for (final letra in const ['K', 'L', 'M', 'N'])
              pw.Text(
                _textoPdf('$letra · reto ${cuadro.paraLetra(letra)}: '
                    '${cuadro.paraLetra(letra) == 0 ? 'todos los retos a la vez' : (nombreReto[cuadro.paraLetra(letra)] ?? '')}'),
                style: pw.TextStyle(fontSize: 8.6 * s, lineSpacing: 2.1 * s, color: PdfColors.grey900),
              ),
            pw.SizedBox(height: 8 * s),
            tituloBloque('CÓMO SE LEE ESTE INFORME'),
            pw.SizedBox(height: 4 * s),
            pw.Text(
              _textoPdf('La línea base (A, B, C, D) sale de la fecha de nacimiento: A del mes (karma), '
                  'B del día (alma), C del año (vidas pasadas) y D de la suma de los tres (misión). '
                  'El resto del rombo combina esas cuatro casillas. La mitad de arriba describe lo que ya '
                  'está disponible; la de abajo, los retos K, L, M y N, que son las mismas energías en '
                  'sombra: lo que se repite hasta que se aprende.'),
              style: pw.TextStyle(fontSize: 8.6 * s, lineSpacing: 2.4 * s, color: PdfColors.grey800),
            ),
            pw.SizedBox(height: 14 * s),
            pw.Container(
              width: double.infinity,
              padding: pw.EdgeInsets.symmetric(vertical: 10 * s, horizontal: 11 * s),
              decoration: pw.BoxDecoration(
                gradient: const pw.LinearGradient(colors: [_purpuraOscuro, _purpura]),
                borderRadius: pw.BorderRadius.circular(7 * s),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text('EN UNA FRASE',
                      style: pw.TextStyle(fontSize: 9 * s, fontWeight: pw.FontWeight.bold, color: _dorado, letterSpacing: 1.4)),
                  pw.SizedBox(height: 5 * s),
                  pw.Text(
                    _textoPdf('Tu misión es el ${cuadro.mision}, tu complemento el ${cuadro.pareja}, '
                        'tu ángel el ${cuadro.intuicion} y tu voz del miedo el ${cuadro.intuicionNegativa}. '
                        'Los retos ${cuadro.paraLetra('K')}, ${cuadro.paraLetra('L')}, '
                        '${cuadro.paraLetra('M')} y ${cuadro.paraLetra('N')} son el aprendizaje que '
                        'vuelve hasta que se integra.'),
                    style: pw.TextStyle(fontSize: 10 * s, lineSpacing: 3 * s, color: PdfColors.white),
                  ),
                  pw.SizedBox(height: 7 * s),
                  pw.Container(width: 40 * s, height: 1.5, color: _dorado),
                  pw.SizedBox(height: 6 * s),
                  pw.Text(
                    _textoPdf('Lee primero tu misión: es la dirección. Después mira el ángel: es lo que '
                        'ya tienes para llegar. Y cuando algo se repita, busca su sombra en la lista de '
                        'abajo: ahí está la pista.'),
                    style: pw.TextStyle(fontSize: 8.6 * s, lineSpacing: 2.6 * s, color: PdfColors.purple100),
                  ),
                ],
              ),
            ),
          ],
        ),
      );

      return doc;
    }

    final doc = construir(1);
    final bytes = await doc.save();
    return PdfGenerado(bytes, doc.document.pdfPageList.pages.length, 1);
  }

  static Future<void> _shareBytes(Uint8List bytes, String filename, {String texto = 'Numerologia Personal'}) async {
    final dir = await getTemporaryDirectory();
    final file = File('${dir.path}/$filename');
    await file.writeAsBytes(bytes);
    await Share.shareXFiles([XFile(file.path)], text: texto);
  }
}

/// Resultado de generar un PDF: bytes listos y metadatos de ajuste.
class PdfGenerado {
  final Uint8List bytes;
  final int paginas;
  final double escala;

  const PdfGenerado(this.bytes, this.paginas, this.escala);
}
