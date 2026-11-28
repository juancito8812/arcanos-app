import 'package:flutter/material.dart';
import '../theme.dart';

/// Barra inferior flotante estilo Yummy: píldora blanca, iconos morados y
/// el destino activo resaltado con una pastilla lavanda.
class YummyNavBar extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;
  final List<IconData> icons;
  final List<IconData> activeIcons;
  final List<String> labels;

  const YummyNavBar({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
    required this.icons,
    required this.activeIcons,
    required this.labels,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Container(
      decoration: BoxDecoration(
        color: isDark ? AppTheme.darkCard : Colors.white,
        borderRadius: BorderRadius.circular(30),
        boxShadow: const [
          BoxShadow(color: Color(0x1A1A1523), blurRadius: 26, offset: Offset(0, 10)),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: List.generate(labels.length, (i) {
            final activo = i == selectedIndex;
            return Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelected(i),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  decoration: BoxDecoration(
                    color: activo
                        ? (isDark ? AppTheme.purplePrimary.withValues(alpha: 0.18) : AppTheme.lavanda)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(22),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        activo ? activeIcons[i] : icons[i],
                        size: 22,
                        color: activo
                            ? AppTheme.purplePrimary
                            : (isDark ? AppTheme.textLight : AppTheme.inkSuave),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        labels[i],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: activo ? FontWeight.w700 : FontWeight.w500,
                          color: activo
                              ? AppTheme.purplePrimary
                              : (isDark ? AppTheme.textLight : AppTheme.inkSuave),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
