import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../theme.dart';

/// Barra inferior tipo "bead": una cápsula con una muesca semicircular por la
/// que asoma una bolita sólida que se desliza (y se puede arrastrar) hasta el
/// tab activo. La muesca se recorta con [Path.combine] para que el hueco sea
/// real y la bolita no quede flotando por encima.
class YummyNavBar extends StatefulWidget {
  const YummyNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.icons,
    required this.activeIcons,
    required this.labels,
  });

  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<IconData> icons;
  final List<IconData> activeIcons;
  final List<String> labels;

  @override
  State<YummyNavBar> createState() => _YummyNavBarState();
}

class _YummyNavBarState extends State<YummyNavBar>
    with SingleTickerProviderStateMixin {
  static const double _altoCapsula = 60;
  static const double _topCapsula = 26;
  static const double _altoTotal = _topCapsula + _altoCapsula + 12;
  static const double _radioBead = 26;
  static const double _hPad = 10;
  static const double _radioMuesca = 28;

  late final AnimationController _ctrl = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 320),
    value: 1,
  );

  late Animation<double> _posAnim;
  double _posActual = 0;
  double _arrastre = 0;

  int get _cuenta => widget.labels.length;

  double get _posicion => _posActual + _arrastre;

  /// Indice que se pinta como activo: durante el arrastre sigue al dedo para
  /// que el icono y el resaltado no se queden atras.
  int get _indiceVisible => _arrastre.abs() < 0.02
      ? widget.selectedIndex
      : _posicion.round().clamp(0, _cuenta - 1);

  @override
  void initState() {
    super.initState();
    _posActual = widget.selectedIndex.toDouble();
    _posAnim = AlwaysStoppedAnimation(_posActual);
    _ctrl.addListener(_seguirAnimacion);
  }

  @override
  void didUpdateWidget(covariant YummyNavBar oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedIndex != widget.selectedIndex) {
      _animarHacia(widget.selectedIndex.toDouble());
    }
  }

  @override
  void dispose() {
    _ctrl.removeListener(_seguirAnimacion);
    _ctrl.dispose();
    super.dispose();
  }

  void _seguirAnimacion() => setState(() => _posActual = _posAnim.value);

  void _animarHacia(double destino) {
    _posAnim = Tween<double>(begin: _posActual, end: destino).animate(
      CurvedAnimation(parent: _ctrl, curve: Curves.easeOutCubic),
    );
    _ctrl.forward(from: 0);
  }

  void _alTocar(double dx, double anchoSlot) {
    final destino = ((dx - _hPad) / anchoSlot).floor().clamp(0, _cuenta - 1);
    if (destino == widget.selectedIndex) {
      if (_arrastre != 0) setState(() => _arrastre = 0);
      _animarHacia(destino.toDouble());
      return;
    }
    setState(() => _arrastre = 0);
    _posActual = widget.selectedIndex.toDouble();
    widget.onSelected(destino);
  }

  void _alSoltar(double anchoSlot) {
    final destino = _posicion.round().clamp(0, _cuenta - 1);
    // Se congela la posicion donde lo solto el dedo: si no, el bead saltaria
    // de vuelta al tab anterior antes de arrancar la animacion.
    final desde = _posicion;
    setState(() {
      _arrastre = 0;
      _posActual = desde;
    });
    if (destino != widget.selectedIndex) {
      widget.onSelected(destino);
    } else {
      _animarHacia(destino.toDouble());
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fondo = isDark ? AppTheme.darkCard : AppTheme.superficie;
    final borde = isDark
        ? Colors.white.withValues(alpha: 0.07)
        : AppTheme.borde;
    final activo = isDark ? const Color(0xFFB79BFF) : AppTheme.purplePrimary;
    final inactivo = isDark
        ? Colors.white.withValues(alpha: 0.45)
        : AppTheme.inkSuave;

    return SizedBox(
      height: _altoTotal,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final anchoSlot = (constraints.maxWidth - 2 * _hPad) / _cuenta;

          return GestureDetector(
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onHorizontalDragStart: (_) => _ctrl.stop(),
            onHorizontalDragUpdate: (d) => setState(() {
              _arrastre += d.delta.dx / anchoSlot;
              _arrastre = _arrastre.clamp(
                -_posActual,
                (_cuenta - 1) - _posActual,
              );
            }),
            onHorizontalDragEnd: (_) => _alSoltar(anchoSlot),
            onTapUp: (detalles) => _alTocar(detalles.localPosition.dx, anchoSlot),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: CustomPaint(
                    painter: _CapsulaPainter(
                      top: _topCapsula,
                      alto: _altoCapsula,
                      centroMuesca: _hPad + anchoSlot * (_posicion + 0.5),
                      radioMuesca: _radioMuesca,
                      color: fondo,
                      borde: borde,
                    ),
                  ),
                ),
                Positioned(
                  left: 0,
                  right: 0,
                  top: _topCapsula,
                  height: _altoCapsula,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: _hPad),
                    child: Row(
                      children: List.generate(_cuenta, (i) {
                        final esActivo = i == _indiceVisible;
                        return SizedBox(
                          width: anchoSlot,
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              // El tab activo deja hueco al bead, que dibuja
                              // su propio icono encima.
                              SizedBox(
                                height: 22,
                                child: esActivo
                                    ? const SizedBox.shrink()
                                    : Icon(widget.icons[i], size: 21, color: inactivo),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                widget.labels[i],
                                maxLines: 1,
                                overflow: TextOverflow.clip,
                                style: TextStyle(
                                  fontSize: 9.5,
                                  fontWeight: esActivo ? FontWeight.w700 : FontWeight.w500,
                                  color: esActivo ? activo : inactivo,
                                ),
                              ),
                            ],
                          ),
                        );
                      }),
                    ),
                  ),
                ),
                Positioned(
                  left: _hPad + anchoSlot * (_posicion + 0.5) - _radioBead,
                  top: _topCapsula - _radioBead,
                  width: _radioBead * 2,
                  height: _radioBead * 2,
                  child: IgnorePointer(
                    child: Container(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: const LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [AppTheme.purplePrimary, AppTheme.purpleDark],
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: AppTheme.purpleDark.withValues(alpha: 0.22),
                            blurRadius: 10,
                            offset: const Offset(0, 3),
                          ),
                        ],
                      ),
                      alignment: Alignment.center,
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Icon(
                          widget.activeIcons[_indiceVisible],
                          key: ValueKey(_indiceVisible),
                          size: 22,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _CapsulaPainter extends CustomPainter {
  const _CapsulaPainter({
    required this.top,
    required this.alto,
    required this.centroMuesca,
    required this.radioMuesca,
    required this.color,
    required this.borde,
  });

  final double top;
  final double alto;
  final double centroMuesca;
  final double radioMuesca;
  final Color color;
  final Color borde;

  @override
  void paint(Canvas canvas, Size size) {
    final capsula = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, top, size.width, alto),
          Radius.circular(alto / 2),
        ),
      );
    final muesca = Path()
      ..addOval(
        Rect.fromCircle(
          center: Offset(centroMuesca, top),
          radius: radioMuesca,
        ),
      );
    final forma = Path.combine(PathOperation.difference, capsula, muesca);

    canvas.drawPath(
      forma.shift(const Offset(0, 6)),
      Paint()
        ..color = Colors.black.withValues(alpha: 0.22)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10),
    );
    canvas.drawPath(forma, Paint()..color = color);
    canvas.drawPath(
      forma,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = borde,
    );
  }

  @override
  bool shouldRepaint(covariant _CapsulaPainter oldDelegate) =>
      oldDelegate.centroMuesca != centroMuesca ||
      oldDelegate.color != color ||
      oldDelegate.borde != borde;
}
