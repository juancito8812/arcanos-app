import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:arcanos_mayores/data/pinnacles_data.dart';
import 'package:arcanos_mayores/services/database_service.dart';
import 'package:arcanos_mayores/services/pdf_export_service.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';
import 'package:arcanos_mayores/theme.dart';

/// Módulo Pináculos: el cuadro de 15 posiciones (A–O) que sale de la fecha
/// de nacimiento, con la mitad positiva (+) y la negativa (−).
/// Segunda tarjeta de la sección Numerología.
class PinnaclesScreen extends StatefulWidget {
  const PinnaclesScreen({super.key});

  @override
  State<PinnaclesScreen> createState() => _PinnaclesScreenState();
}

class _PinnaclesScreenState extends State<PinnaclesScreen> {
  DateTime? _fecha;
  String? _nombre;

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
  }

  Future<void> _cargarPerfil() async {
    final perfiles = await DatabaseService.obtenerPerfiles();
    if (!mounted) return;
    setState(() {
      if (perfiles.isNotEmpty) {
        _fecha = DateTime.parse(perfiles.first['fechaNacimiento'] as String);
        _nombre = perfiles.first['nombre'] as String?;
      }
    });
  }

  Future<void> _exportarPdf() async {
    if (_fecha == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await PdfExportService.sharePinnaclesPdf(
        cuadro: _cuadro,
        nombre: _nombre,
        fechaConsulta: DateTime.now(),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo generar el PDF: $e')),
      );
    }
  }

  Future<void> _elegirFecha() async {
    final elegida = await showDatePicker(
      context: context,
      initialDate: _fecha ?? DateTime(1990, 1, 1),
      firstDate: DateTime(1900),
      lastDate: DateTime.now(),
      helpText: 'Fecha de nacimiento',
    );
    if (elegida != null) setState(() => _fecha = elegida);
  }

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return Scaffold(
      appBar: AppBar(title: const Text('Pináculos')),
      body: _fecha == null
          ? _SinFecha(onElegirFecha: _elegirFecha)
          : RefreshIndicator(
              onRefresh: _cargarPerfil,
              child: ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  Text(
                    'Nacido el ${DateFormat('dd/MM/yyyy').format(_fecha!)}',
                    style: TextStyle(fontSize: 14, color: muted),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Día, mes y año se reducen por separado. Arriba los maestros '
                    '11, 22 y 33 se conservan; abajo se resta su base.',
                    style: TextStyle(fontSize: 12, height: 1.4, color: muted),
                  ),
                  const SizedBox(height: 16),
                  _CuadroCard(fecha: _fecha!),
                  const SizedBox(height: 24),
                  ..._seccion(
                    'LÍNEA BASE',
                    'De aquí sale todo el cuadro.',
                    _cuadro.base,
                    esPositivo: true,
                  ),
                  const SizedBox(height: 8),
                  ..._seccion(
                    'LADO POSITIVO (+)',
                    'Lo que ya tienes: tu ángel.',
                    _cuadro.positivo,
                    esPositivo: true,
                  ),
                  const SizedBox(height: 8),
                  ..._seccion(
                    'LADO NEGATIVO (−)',
                    'La misma energía en sombra: la voz del miedo.',
                    _cuadro.negativo,
                    esPositivo: false,
                  ),
                  const SizedBox(height: 8),
                  FilledButton.icon(
                    onPressed: _exportarPdf,
                    icon: const Icon(Icons.picture_as_pdf),
                    label: const Text('Exportar PDF (2 páginas)'),
                  ),
                  const SizedBox(height: 4),
                  TextButton.icon(
                    onPressed: _elegirFecha,
                    icon: const Icon(Icons.event),
                    label: const Text('Calcular con otra fecha'),
                  ),
                ],
              ),
            ),
    );
  }

  CuadroPinaculo get _cuadro => Pinaculos.calcular(_fecha!);

  List<Widget> _seccion(
    String titulo,
    String subtitulo,
    List<PosicionPinaculo> posiciones, {
    required bool esPositivo,
  }) {
    return [
      Row(
        children: [
          Container(
            width: 4,
            height: 16,
            decoration: BoxDecoration(
              color: esPositivo ? AppTheme.goldAccent : const Color(0xFFB3261E),
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(width: 8),
          Text(
            titulo,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1,
              color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.75),
            ),
          ),
        ],
      ),
      const SizedBox(height: 2),
      Padding(
        padding: const EdgeInsets.only(left: 12),
        child: Text(
          subtitulo,
          style: TextStyle(
            fontSize: 11,
            color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.5),
          ),
        ),
      ),
      const SizedBox(height: 10),
      for (final p in posiciones)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: _PosicionTile(posicion: p, mostrarLuz: esPositivo),
        ),
    ];
  }
}

/// El rombo del cuadro, dibujado como en el vídeo.
class _CuadroCard extends StatelessWidget {
  final DateTime fecha;

  const _CuadroCard({required this.fecha});

  @override
  Widget build(BuildContext context) {
    final cuadro = Pinaculos.calcular(fecha);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 8),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.3)),
      ),
      child: FittedBox(
        fit: BoxFit.contain,
        child: SizedBox(
          width: _RomboPainter.ancho,
          height: _RomboPainter.alto,
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: _RomboPainter())),
              for (final p in cuadro.todas)
                Positioned(
                  left: _RomboPainter.x(p.letra) * _RomboPainter.ancho - _Nodo.radio,
                  top: _RomboPainter.y(p.letra) * _RomboPainter.alto - _Nodo.radio,
                  child: _Nodo(posicion: p),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Nodo extends StatelessWidget {
  static const double radio = 23;

  final PosicionPinaculo posicion;

  const _Nodo({required this.posicion});

  @override
  Widget build(BuildContext context) {
    final esReto = posicion.letra.codeUnitAt(0) >= 0x4B; // K..O
    final color = posicion.esMaestro
        ? AppTheme.goldAccent
        : esReto
            ? const Color(0xFF8C6A6A)
            : const Color(0xFF9FA8DA);
    return Container(
      width: radio * 2,
      height: radio * 2,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: Theme.of(context).colorScheme.surface,
        border: Border.all(color: color, width: posicion.esMaestro ? 2.5 : 1.4),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            posicion.letra,
            style: TextStyle(
              fontSize: 9,
              height: 1,
              fontWeight: FontWeight.w700,
              color: color,
            ),
          ),
          Text(
            '${posicion.numero}',
            style: const TextStyle(
              fontSize: 16,
              height: 1.1,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }
}

class _RomboPainter extends CustomPainter {
  static const double ancho = 360;
  static const double alto = 520;

  /// Coordenadas relativas (0–1) copiadas del cuadro del vídeo.
  static const Map<String, List<double>> _pos = {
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

  static const List<List<String>> _lineas = [
    ['H', 'G'], ['G', 'I'],
    ['H', 'E'], ['H', 'F'], ['G', 'E'], ['G', 'F'],
    ['E', 'A'], ['E', 'B'], ['F', 'B'], ['F', 'C'],
    ['A', 'B'], ['B', 'C'], ['C', 'D'],
    ['H', 'J'], ['J', 'D'],
    ['A', 'K'], ['B', 'K'], ['B', 'L'], ['C', 'L'],
    ['K', 'M'], ['L', 'M'], ['K', 'O'], ['L', 'O'],
    ['M', 'N'],
  ];

  static double x(String letra) => _pos[letra]![0];

  static double y(String letra) => _pos[letra]![1];

  @override
  void paint(Canvas canvas, Size size) {
    final pincel = Paint()
      ..color = const Color(0x55FFFFFF)
      ..strokeWidth = 1.2
      ..style = PaintingStyle.stroke;
    for (final linea in _lineas) {
      canvas.drawLine(
        Offset(x(linea[0]) * size.width, y(linea[0]) * size.height),
        Offset(x(linea[1]) * size.width, y(linea[1]) * size.height),
        pincel,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _RomboPainter oldDelegate) => false;
}

class _PosicionTile extends StatelessWidget {
  final PosicionPinaculo posicion;
  final bool mostrarLuz;

  const _PosicionTile({required this.posicion, required this.mostrarLuz});

  @override
  Widget build(BuildContext context) {
    final info = numerosPinaculo[posicion.numero];
    final color = posicion.esMaestro
        ? AppTheme.goldAccent
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final texto = posicion.esCero
        ? retoCero
        : mostrarLuz
            ? (info?.luz ?? '')
            : (info?.sombra ?? '');
    final nombre = posicion.esCero
        ? 'Todos los retos: no hay uno solo, están todos a la vez.'
        : (info?.titulo ?? '');

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.28),
        border: Border.all(color: color.withValues(alpha: 0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: color, width: 1.4),
                ),
                child: Text(
                  posicion.letra,
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: color),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${posicion.titulo} · ${posicion.desglose}',
                      style: const TextStyle(fontSize: 12, height: 1.3),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      nombre,
                      style: TextStyle(fontSize: 11, color: color),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${posicion.numero}',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                  color: color,
                ),
              ),
            ],
          ),
          if (texto.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(texto, style: const TextStyle(fontSize: 13, height: 1.4)),
          ],
        ],
      ),
    );
  }
}

class _SinFecha extends StatelessWidget {
  final VoidCallback onElegirFecha;

  const _SinFecha({required this.onElegirFecha});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.auto_awesome, size: 48, color: AppTheme.goldAccent.withValues(alpha: 0.7)),
          const SizedBox(height: 12),
          const Text('Pináculos', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 32),
            child: Text(
              'Elige tu fecha de nacimiento para ver el cuadro completo.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(onPressed: onElegirFecha, child: const Text('Elegir fecha')),
        ],
      ),
    );
  }
}
