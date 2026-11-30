import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:arcanos_mayores/data/pinnacles_data.dart';
import 'package:arcanos_mayores/services/database_service.dart';
import 'package:arcanos_mayores/services/pdf_export_service.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';
import 'package:arcanos_mayores/theme.dart';

/// Módulo Pináculo: el cuadro de 15 posiciones (A–O) que sale de la fecha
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
  final TextEditingController _nombreCtrl = TextEditingController();
  List<Map<String, dynamic>> _guardados = const [];

  @override
  void initState() {
    super.initState();
    _cargarPerfil();
    _cargarGuardados();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarPerfil() async {
    final perfiles = await DatabaseService.obtenerPerfiles();
    if (!mounted) return;
    setState(() {
      if (perfiles.isNotEmpty) {
        _fecha = DateTime.parse(perfiles.first['fechaNacimiento'] as String);
        _nombre = perfiles.first['nombre'] as String?;
        if (_nombreCtrl.text.isEmpty && (_nombre?.trim().isNotEmpty ?? false)) {
          _nombreCtrl.text = _nombre!;
        }
      }
    });
  }

  Future<void> _cargarGuardados() async {
    final lista = await DatabaseService.obtenerPinaculosGuardados();
    if (!mounted) return;
    setState(() => _guardados = lista);
  }

  /// Guarda nombre + fecha. El cuadro no se guarda: es determinista y se
  /// recalcula al abrirlo, así un cambio del formato no deja datos viejos.
  Future<void> _guardar() async {
    final fecha = _fecha;
    if (fecha == null) return;
    final messenger = ScaffoldMessenger.of(context);
    final nombre = _nombreCtrl.text.trim();
    final etiqueta = nombre.isEmpty ? 'Sin nombre' : nombre;
    await DatabaseService.guardarPinaculoGuardado({
      'nombre': etiqueta,
      'fechaNacimiento': fecha.toIso8601String(),
      'fechaCreacion': DateTime.now().toIso8601String(),
    });
    await _cargarGuardados();
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(content: Text('Pináculo guardado: $etiqueta')),
    );
  }

  void _abrirGuardado(Map<String, dynamic> fila) {
    final fecha = DateTime.tryParse((fila['fechaNacimiento'] as String?) ?? '');
    if (fecha == null) return;
    setState(() {
      _fecha = fecha;
      _nombre = (fila['nombre'] as String?) ?? '';
      _nombreCtrl.text = _nombre!;
    });
  }

  Future<void> _borrarGuardado(Map<String, dynamic> fila) async {
    final id = fila['id'] as int?;
    if (id == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Borrar Pináculo guardado'),
        content: Text('¿Eliminar «${fila['nombre'] ?? 'Sin nombre'}»?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Borrar')),
        ],
      ),
    );
    if (ok != true) return;
    await DatabaseService.eliminarPinaculoGuardado(id);
    await _cargarGuardados();
  }

  Future<void> _pdfDeGuardado(Map<String, dynamic> fila) async {
    final fecha = DateTime.tryParse((fila['fechaNacimiento'] as String?) ?? '');
    if (fecha == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await PdfExportService.sharePinnaclesPdf(
        cuadro: Pinaculos.calcular(fecha),
        nombre: (fila['nombre'] as String?) == 'Sin nombre' ? null : fila['nombre'] as String?,
        fechaConsulta: DateTime.now(),
      );
    } catch (e) {
      messenger.showSnackBar(
        SnackBar(content: Text('No se pudo generar el PDF: $e')),
      );
    }
  }

  Future<void> _exportarPdf() async {
    if (_fecha == null) return;
    final messenger = ScaffoldMessenger.of(context);
    try {
      await PdfExportService.sharePinnaclesPdf(
        cuadro: _cuadro,
        nombre: _nombreCtrl.text.trim().isEmpty ? null : _nombreCtrl.text.trim(),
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
      appBar: AppBar(title: const Text('Pináculo')),
      body: _fecha == null
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const SizedBox(height: 24),
                _SinFecha(onElegirFecha: _elegirFecha),
                const SizedBox(height: 16),
                _GuardadosCard(
                  guardados: _guardados,
                  onAbrir: _abrirGuardado,
                  onPdf: _pdfDeGuardado,
                  onBorrar: _borrarGuardado,
                  initiallyExpanded: true,
                ),
              ],
            )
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
                  TextField(
                    controller: _nombreCtrl,
                    textCapitalization: TextCapitalization.words,
                    onChanged: (v) => setState(() => _nombre = v),
                    decoration: const InputDecoration(
                      labelText: 'Nombre para el informe',
                      hintText: 'Nombre y apellido',
                      helperText: 'Sale impreso en el PDF. No cambia el cálculo.',
                      prefixIcon: Icon(Icons.person_outline),
                      border: OutlineInputBorder(),
                      isDense: true,
                    ),
                  ),
                  const SizedBox(height: 12),
                  _GuardadosCard(
                    guardados: _guardados,
                    onAbrir: _abrirGuardado,
                    onPdf: _pdfDeGuardado,
                    onBorrar: _borrarGuardado,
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
                    label: const Text('Exportar PDF completo'),
                  ),
                  const SizedBox(height: 8),
                  OutlinedButton.icon(
                    onPressed: _guardar,
                    icon: const Icon(Icons.bookmark_add_outlined),
                    label: const Text('Guardar este Pináculo'),
                  ),
                  const SizedBox(height: 20),
                  const _LeyendaPosiciones(),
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
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final color = posicion.esMaestro
        ? AppTheme.goldAccent
        : Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    final texto = posicion.esCero
        ? retoCero
        : mostrarLuz
            ? (info?.luz ?? '')
            : (info?.sombra ?? '');
    final formato = posicion.significado;
    final nombre = posicion.esCero
        ? 'Todos los retos: no hay uno solo, están todos a la vez.'
        : (formato?.nombre ?? info?.titulo ?? '');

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
            crossAxisAlignment: CrossAxisAlignment.start,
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
                      '$nombre · ${posicion.desglose}',
                      style: const TextStyle(fontSize: 13, height: 1.3, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      posicion.esCero ? 'Cuadro en sombra' : (info?.sello ?? ''),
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
          if (formato != null) ...[
            const SizedBox(height: 8),
            Text(
              formato.texto,
              style: TextStyle(fontSize: 12, height: 1.35, color: muted, fontStyle: FontStyle.italic),
            ),
          ],
          if (texto.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(texto, style: const TextStyle(fontSize: 13, height: 1.4)),
          ],
          if (!posicion.esCero) ...[
            const SizedBox(height: 2),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: () => _FichaNumero.abrir(context, posicion: posicion),
                style: TextButton.styleFrom(
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(0, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                icon: const Icon(Icons.menu_book_outlined, size: 16, color: AppTheme.goldAccent),
                label: Text(
                  'Ver el ${posicion.numero} completo',
                  style: const TextStyle(fontSize: 12, color: AppTheme.goldAccent),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// La ficha entera del número, tal como viene en el `Formato Pinaculo.xlsx`:
/// grupo, planeta, palabra clave, punto débil, dones y sombras.
class _FichaNumero extends StatelessWidget {
  final int numero;

  /// Qué posición del cuadro abrió la ficha (para explicar para qué vibra ahí).
  final PosicionPinaculo? posicion;

  const _FichaNumero({required this.numero, this.posicion});

  static bool _esMaestro(int n) => n == 11 || n == 22 || n == 33;

  /// Base del maestro para la mitad negativa: 11→2, 22→4, 33→6.
  static int _baseMaestro(int n) {
    var suma = n
        .toString()
        .split('')
        .fold<int>(0, (total, digito) => total + int.parse(digito));
    while (suma > 9) {
      suma = suma
          .toString()
          .split('')
          .fold<int>(0, (total, digito) => total + int.parse(digito));
    }
    return suma;
  }

  static Future<void> abrir(
    BuildContext context, {
    required PosicionPinaculo posicion,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _FichaNumero(numero: posicion.numero, posicion: posicion),
    );
  }

  @override
  Widget build(BuildContext context) {
    final info = numerosPinaculo[numero];
    final scheme = Theme.of(context).colorScheme;
    final muted = scheme.onSurface.withValues(alpha: 0.6);
    final formato = posicion?.significado;

    if (info == null) {
      return Padding(
        padding: const EdgeInsets.all(24),
        child: Text('El formato no trae ficha para el número $numero.',
            style: TextStyle(color: muted)),
      );
    }

    return ConstrainedBox(
      constraints: BoxConstraints(maxHeight: MediaQuery.of(context).size.height * 0.88),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 28),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 62,
                height: 62,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: AppTheme.goldAccent, width: 2),
                ),
                child: Text(
                  '$numero',
                  style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w800),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      info.titulo,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700, height: 1.25),
                    ),
                    const SizedBox(height: 3),
                    Text('${info.sello} · ${info.palabraClave}',
                        style: TextStyle(fontSize: 12, color: muted, height: 1.35)),
                    if (formato != null) ...[
                      const SizedBox(height: 6),
                      Text('En el cuadro: ${formato.nombre}',
                          style: const TextStyle(
                              fontSize: 12, color: AppTheme.goldAccent, fontWeight: FontWeight.w600)),
                    ],
                  ],
                ),
              ),
            ],
          ),
          if (formato != null) ...[
            const SizedBox(height: 14),
            _Aviso(texto: formato.texto),
          ],
          const SizedBox(height: 16),
          _Dato(icono: Icons.warning_amber_rounded, etiqueta: 'Punto débil', texto: info.puntoDebil),
          if (_esMaestro(numero)) ...[
            const SizedBox(height: 10),
            _Dato(
              icono: Icons.swap_vert,
              etiqueta: 'En negativo vibra en',
              texto: 'el ${_baseMaestro(numero)}. Arriba del cuadro el maestro se '
                  'respeta; abajo se reduce a un dígito.',
            ),
          ],
          const SizedBox(height: 20),
          _ListaFicha(
            titulo: 'DONES',
            subtitulo: 'Lo que este número pone a tu favor.',
            items: info.dones,
            icono: Icons.add_circle_outline,
            color: AppTheme.goldAccent,
          ),
          const SizedBox(height: 18),
          _ListaFicha(
            titulo: 'SOMBRAS',
            subtitulo: 'Lo mismo, cuando se vuelve en contra.',
            items: info.sombras,
            icono: Icons.remove_circle_outline,
            color: const Color(0xFFB3261E),
          ),
        ],
      ),
    );
  }
}

class _Aviso extends StatelessWidget {
  final String texto;

  const _Aviso({required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: AppTheme.goldAccent.withValues(alpha: 0.10),
        border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.35)),
      ),
      child: Text(texto, style: const TextStyle(fontSize: 13, height: 1.4)),
    );
  }
}

class _Dato extends StatelessWidget {
  final IconData icono;
  final String etiqueta;
  final String texto;

  const _Dato({required this.icono, required this.etiqueta, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icono, size: 17, color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6)),
        const SizedBox(width: 8),
        Expanded(
          child: RichText(
            text: TextSpan(
              style: DefaultTextStyle.of(context).style.copyWith(fontSize: 13, height: 1.4),
              children: [
                TextSpan(
                  text: '$etiqueta: ',
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                TextSpan(text: texto),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ListaFicha extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  final List<String> items;
  final IconData icono;
  final Color color;

  const _ListaFicha({
    required this.titulo,
    required this.subtitulo,
    required this.items,
    required this.icono,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icono, size: 16, color: color),
            const SizedBox(width: 6),
            Text(
              titulo,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.1,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        Padding(
          padding: const EdgeInsets.only(left: 22),
          child: Text(subtitulo, style: TextStyle(fontSize: 11, color: muted)),
        ),
        const SizedBox(height: 8),
        for (final item in items)
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.only(top: 6, right: 8),
                  child: Container(
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                  ),
                ),
                Expanded(child: Text(item, style: const TextStyle(fontSize: 13, height: 1.42))),
              ],
            ),
          ),
      ],
    );
  }
}

/// Qué significa cada letra del cuadro, con las palabras del formato.
class _LeyendaPosiciones extends StatelessWidget {
  const _LeyendaPosiciones();

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'QUÉ ES CADA POSICIÓN',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 1.1,
              color: muted,
            ),
          ),
          const SizedBox(height: 10),
          for (final entrada in significadoPosicion.entries)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 24,
                    child: Text(
                      entrada.key,
                      style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800),
                    ),
                  ),
                  Expanded(
                    child: RichText(
                      text: TextSpan(
                        style: DefaultTextStyle.of(context).style.copyWith(
                              fontSize: 12,
                              height: 1.4,
                              color: muted,
                            ),
                        children: [
                          TextSpan(
                            text: '${entrada.value.nombre}: ',
                            style: TextStyle(
                              fontWeight: FontWeight.w700,
                              color: Theme.of(context).colorScheme.onSurface,
                            ),
                          ),
                          TextSpan(text: entrada.value.texto),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

/// Lista de Pináculos guardados: abrir, exportar el PDF o borrar.
class _GuardadosCard extends StatelessWidget {
  final List<Map<String, dynamic>> guardados;
  final void Function(Map<String, dynamic>) onAbrir;
  final void Function(Map<String, dynamic>) onPdf;
  final void Function(Map<String, dynamic>) onBorrar;
  final bool initiallyExpanded;

  const _GuardadosCard({
    required this.guardados,
    required this.onAbrir,
    required this.onPdf,
    required this.onBorrar,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final muted = Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.2),
      ),
      child: ExpansionTile(
        initiallyExpanded: initiallyExpanded,
        shape: const Border(),
        collapsedShape: const Border(),
        leading: Icon(
          Icons.bookmarks_outlined,
          color: guardados.isEmpty ? muted : AppTheme.goldAccent,
        ),
        title: const Text(
          'Pináculos guardados',
          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
        ),
        subtitle: Text(
          guardados.isEmpty
              ? 'Todavía no has guardado ninguno'
              : '${guardados.length} ${guardados.length == 1 ? 'guardado' : 'guardados'}',
          style: TextStyle(fontSize: 12, color: muted),
        ),
        children: [
          if (guardados.isEmpty)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
              child: Text(
                'Con el cuadro en pantalla toca «Guardar este Pináculo» y quedará aquí '
                'con su nombre y su fecha, listo para volver a exportar el PDF.',
                style: TextStyle(fontSize: 12, height: 1.4, color: muted),
              ),
            )
          else
            for (final fila in guardados)
              ListTile(
                dense: true,
                leading: const Icon(Icons.person_outline, size: 20),
                title: Text(
                  (fila['nombre'] as String?) ?? 'Sin nombre',
                  style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
                ),
                subtitle: Text(
                  _fechaTexto(fila),
                  style: TextStyle(fontSize: 11.5, color: muted),
                ),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      tooltip: 'Exportar PDF',
                      onPressed: () => onPdf(fila),
                      icon: const Icon(Icons.picture_as_pdf, size: 20),
                    ),
                    IconButton(
                      tooltip: 'Borrar',
                      onPressed: () => onBorrar(fila),
                      icon: const Icon(Icons.delete_outline, size: 20),
                    ),
                  ],
                ),
                onTap: () => onAbrir(fila),
              ),
        ],
      ),
    );
  }

  static String _fechaTexto(Map<String, dynamic> fila) {
    final nacimiento = DateTime.tryParse((fila['fechaNacimiento'] as String?) ?? '');
    final creado = DateTime.tryParse((fila['fechaCreacion'] as String?) ?? '');
    final n = nacimiento == null ? '—' : DateFormat('dd/MM/yyyy').format(nacimiento);
    if (creado == null) return 'Nacimiento: $n';
    return 'Nacimiento: $n · guardado el ${DateFormat('dd/MM/yyyy').format(creado)}';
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
          const Text('Pináculo', style: TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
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
