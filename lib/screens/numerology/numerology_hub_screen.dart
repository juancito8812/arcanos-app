import 'package:flutter/material.dart';

import 'package:arcanos_mayores/screens/numerology/personal_numbers_screen.dart';
import 'package:arcanos_mayores/screens/numerology/pinnacles_screen.dart';
import 'package:arcanos_mayores/theme.dart';

/// Sección Numerología: dos tarjetas de entrada, una por módulo.
/// 1) Números Personales — Número de Vida y Año Personal.
/// 2) Pináculos — los 4 ciclos de vida y los retos por fecha de nacimiento.
class NumerologyHubScreen extends StatelessWidget {
  const NumerologyHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Numerología')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _Tarjeta(
            icono: Icons.calculate_outlined,
            titulo: 'Números Personales',
            detalle: 'Tu Número de Vida (fijo de nacimiento) y tu Año Personal '
                '(la energía del año en curso).',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PersonalNumbersScreen()),
            ),
          ),
          const SizedBox(height: 16),
          _Tarjeta(
            icono: Icons.timeline,
            titulo: 'Pináculos',
            detalle: 'Los 4 ciclos de tu vida desde la fecha de nacimiento, '
                'con sus edades, su energía y los retos de cada etapa.',
            onTap: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const PinnaclesScreen()),
            ),
          ),
        ],
      ),
    );
  }
}

class _Tarjeta extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String detalle;
  final VoidCallback onTap;

  const _Tarjeta({
    required this.icono,
    required this.titulo,
    required this.detalle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: 0.4),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppTheme.goldAccent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: AppTheme.purplePrimary.withValues(alpha: 0.9),
              ),
              child: Icon(icono, color: Colors.white, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(titulo,
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 4),
                  Text(
                    detalle,
                    style: TextStyle(
                      fontSize: 13,
                      height: 1.35,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                    ),
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right, color: AppTheme.goldAccent),
          ],
        ),
      ),
    );
  }
}
