import 'package:flutter/material.dart';

import '../theme.dart';

/// Pila de tarjetas tipo "deck": la frontal se apoya sobre dos capas
/// desplazadas hacia arriba, de modo que solo asoma el canto superior de cada
/// una. El padding superior reserva el espacio de esas capas para que no se
/// recorten ni tapen el widget anterior.
class DeckStack extends StatelessWidget {
  const DeckStack({
    super.key,
    required this.child,
    this.capas = 3,
    this.desplazamiento = 11,
    this.encogimiento = 9,
  });

  final Widget child;
  final int capas;
  final double desplazamiento;
  final double encogimiento;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final fondo = isDark ? const Color(0xFF241C38) : Colors.white;
    final borde = isDark ? Colors.white.withValues(alpha: 0.08) : AppTheme.borde;

    return Padding(
      padding: EdgeInsets.only(top: desplazamiento * (capas - 1)),
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          for (var i = capas - 1; i >= 1; i--)
            Positioned.fill(
              child: Transform.translate(
                offset: Offset(0, -desplazamiento * i),
                child: Padding(
                  padding: EdgeInsets.symmetric(horizontal: encogimiento * i),
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      color: fondo,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: borde),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.06),
                          blurRadius: 10,
                          offset: const Offset(0, -2),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          child,
        ],
      ),
    );
  }
}

/// Cara frontal del deck: banda magnética, brillo diagonal, número tabular y
/// badge en pastilla. Se usa tanto para la carta del día como para su estado
/// vacío (sin carta generada todavía).
class DeckFace extends StatelessWidget {
  const DeckFace({
    super.key,
    required this.etiqueta,
    required this.numero,
    required this.titulo,
    this.subtitulo,
    this.badge,
    this.accion,
    this.miniatura,
    this.cargando = false,
    this.atenuada = false,
  });

  final String etiqueta;
  final String numero;
  final String titulo;
  final String? subtitulo;
  final String? badge;
  final Widget? accion;
  final Widget? miniatura;
  final bool cargando;
  final bool atenuada;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final texto = isDark ? Colors.white : AppTheme.ink;
    final suave = isDark ? Colors.white.withValues(alpha: 0.62) : AppTheme.inkSuave;

    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: isDark
              ? const [Color(0xFF2B2144), Color(0xFF382A5A)]
              : const [Color(0xFFF9F6FF), Color(0xFFE4D8FB)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: isDark
              ? Colors.white.withValues(alpha: 0.10)
              : AppTheme.purplePrimary.withValues(alpha: 0.14),
        ),
        boxShadow: const [
          BoxShadow(color: Color(0x141A1523), blurRadius: 18, offset: Offset(0, 8)),
        ],
      ),
      child: Stack(
        children: [
          const Positioned.fill(
            child: IgnorePointer(child: CustomPaint(painter: _BrilloCarta())),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            child: Opacity(
              opacity: atenuada ? 0.6 : 1,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          etiqueta.toUpperCase(),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1.6,
                            color: suave,
                          ),
                        ),
                      ),
                      if (badge != null) _Badge(texto: badge!),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Container(
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        colors: isDark
                            ? const [Color(0xFF191325), Color(0xFF2F2447)]
                            : const [Color(0xFF1C1C1E), Color(0xFF2C2C2E)],
                      ),
                      borderRadius: BorderRadius.circular(9),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              numero,
                              style: TextStyle(
                                fontSize: 28,
                                height: 1,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.4,
                                color: texto,
                                fontFeatures: const [FontFeature.tabularFigures()],
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              titulo,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w700,
                                color: texto,
                              ),
                            ),
                            if (subtitulo != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  subtitulo!,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 11.5, color: suave),
                                ),
                              ),
                            if (cargando)
                              Padding(
                                padding: const EdgeInsets.only(top: 6),
                                child: Row(
                                  children: [
                                    const SizedBox(
                                      width: 11,
                                      height: 11,
                                      child: CircularProgressIndicator(strokeWidth: 1.6),
                                    ),
                                    const SizedBox(width: 6),
                                    Text(
                                      'Consultando a los astros...',
                                      style: TextStyle(fontSize: 10.5, color: suave),
                                    ),
                                  ],
                                ),
                              ),
                          ],
                        ),
                      ),
                      if (miniatura != null) ...[
                        const SizedBox(width: 12),
                        miniatura!,
                      ],
                      if (accion != null) ...[
                        const SizedBox(width: 8),
                        accion!,
                      ],
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Botón circular de 36 px para acciones de la cara frontal (abrir, copiar…).
class DeckActionButton extends StatelessWidget {
  const DeckActionButton({
    super.key,
    required this.icono,
    required this.onTap,
    this.semantica,
  });

  final IconData icono;
  final VoidCallback onTap;
  final String? semantica;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Semantics(
      button: true,
      label: semantica,
      child: InkResponse(
        onTap: onTap,
        radius: 22,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            color: isDark
                ? Colors.white.withValues(alpha: 0.10)
                : Colors.white.withValues(alpha: 0.75),
            shape: BoxShape.circle,
            border: Border.all(
              color: isDark
                  ? Colors.white.withValues(alpha: 0.14)
                  : AppTheme.purplePrimary.withValues(alpha: 0.16),
            ),
          ),
          child: Icon(
            icono,
            size: 17,
            color: isDark ? Colors.white : AppTheme.purplePrimary,
          ),
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.texto});

  final String texto;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1C1C1E),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        texto.toUpperCase(),
        style: const TextStyle(
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.8,
          color: Colors.white,
        ),
      ),
    );
  }
}

/// Brillo diagonal + banda de luz que atraviesa la tarjeta de esquina a esquina.
class _BrilloCarta extends CustomPainter {
  const _BrilloCarta();

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    canvas.drawRect(
      rect,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0x24FFFFFF), Color(0x00FFFFFF), Color(0x14FFFFFF)],
          stops: [0.0, 0.45, 1.0],
        ).createShader(rect),
    );

    final banda = Path()
      ..moveTo(size.width * 0.30, 0)
      ..lineTo(size.width * 0.46, 0)
      ..lineTo(size.width * 0.16, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      banda,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white.withValues(alpha: 0.20), Colors.transparent],
        ).createShader(rect),
    );
  }

  @override
  bool shouldRepaint(covariant _BrilloCarta oldDelegate) => false;
}
