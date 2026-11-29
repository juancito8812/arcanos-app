import 'package:flutter/material.dart';

import '../theme.dart';

class MorphItem {
  const MorphItem({
    required this.titulo,
    required this.descripcion,
    required this.emoji,
    required this.color,
    required this.onTap,
  });

  final String titulo;
  final String descripcion;
  final String emoji;
  final Color color;
  final VoidCallback onTap;
}

/// Carrusel paginado donde la tarjeta activa queda a escala 1.0 y las vecinas
/// se encogen al 0.9 con opacidad reducida. El page control alarga el punto
/// activo (6 → 18 px) en vez de solo cambiarle el color.
class MorphingCarousel extends StatefulWidget {
  const MorphingCarousel({
    super.key,
    required this.items,
    this.alto = 152,
  });

  final List<MorphItem> items;
  final double alto;

  @override
  State<MorphingCarousel> createState() => _MorphingCarouselState();
}

class _MorphingCarouselState extends State<MorphingCarousel> {
  late final PageController _ctrl = PageController(viewportFraction: 0.84);
  int _pagina = 0;

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Column(
      children: [
        SizedBox(
          height: widget.alto + 10,
          child: PageView.builder(
            controller: _ctrl,
            itemCount: widget.items.length,
            onPageChanged: (i) => setState(() => _pagina = i),
            itemBuilder: (context, i) {
              return AnimatedBuilder(
                animation: _ctrl,
                builder: (context, _) {
                  final pagina = _ctrl.hasClients && _ctrl.position.haveDimensions
                      ? (_ctrl.page ?? _ctrl.initialPage.toDouble())
                      : _ctrl.initialPage.toDouble();
                  final delta = (pagina - i).abs().clamp(0.0, 1.0);
                  return Transform.scale(
                    scale: 1 - 0.10 * delta,
                    child: Opacity(
                      opacity: (1 - 0.40 * delta).clamp(0.0, 1.0),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 5),
                        child: _TarjetaCarrusel(item: widget.items[i], isDark: isDark),
                      ),
                    ),
                  );
                },
              );
            },
          ),
        ),
        const SizedBox(height: 12),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: List.generate(widget.items.length, (i) {
            final activo = i == _pagina;
            return AnimatedContainer(
              duration: const Duration(milliseconds: 220),
              curve: Curves.easeOutCubic,
              margin: const EdgeInsets.symmetric(horizontal: 3),
              width: activo ? 18 : 6,
              height: 6,
              decoration: BoxDecoration(
                color: activo
                    ? (isDark ? Colors.white : AppTheme.ink)
                    : (isDark ? Colors.white24 : const Color(0xFFD1D1D6)),
                borderRadius: BorderRadius.circular(3),
              ),
            );
          }),
        ),
      ],
    );
  }
}

class _TarjetaCarrusel extends StatelessWidget {
  const _TarjetaCarrusel({required this.item, required this.isDark});

  final MorphItem item;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final fondo = isDark
        ? Color.alphaBlend(item.color.withValues(alpha: 0.22), AppTheme.darkCard)
        : item.color;
    final texto = isDark ? Colors.white : AppTheme.ink;
    final suave = isDark ? Colors.white.withValues(alpha: 0.66) : AppTheme.inkSuave;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(24),
        child: Ink(
          decoration: BoxDecoration(
            color: fondo,
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: isDark ? Colors.white.withValues(alpha: 0.06) : Colors.white,
            ),
            boxShadow: const [
              BoxShadow(color: Color(0x101A1523), blurRadius: 16, offset: Offset(0, 8)),
            ],
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: isDark
                            ? Colors.white.withValues(alpha: 0.10)
                            : Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      alignment: Alignment.center,
                      child: Text(item.emoji, style: const TextStyle(fontSize: 20)),
                    ),
                    const Spacer(),
                    Icon(Icons.arrow_outward_rounded, size: 18, color: suave),
                  ],
                ),
                const Spacer(),
                Text(
                  item.titulo,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                    color: texto,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  item.descripcion,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12.5, height: 1.35, color: suave),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
