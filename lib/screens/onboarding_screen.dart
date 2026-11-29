import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../navigation.dart';

/// Onboarding de tres pantallas a sangre sobre negro: ilustración circular,
/// titular grande, subtítulo gris y CTA en píldora blanca.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  static const String clavePref = 'onboarding_v1_done';

  /// Onboarding la primera vez; la app normal en cualquier arranque posterior.
  static Future<Widget> destinoInicial() async {
    final prefs = await SharedPreferences.getInstance();
    final visto = prefs.getBool(clavePref) ?? false;
    return visto ? const MainNavigation() : const OnboardingScreen();
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _ctrl = PageController();
  int _pagina = 0;

  static const List<_Pagina> _paginas = [
    _Pagina(
      emoji: '✨',
      titulo: 'Tus arcanos,\nsiempre contigo',
      subtitulo: 'Línea de Vida, tarot y numerología en una sola app.',
      colores: [Color(0xFF7B4FD8), Color(0xFF3B1D7A)],
    ),
    _Pagina(
      emoji: '🔢',
      titulo: 'Numerología\nque habla de ti',
      subtitulo: 'Pináculos, matriz de destino y números personales.',
      colores: [Color(0xFF6D3FD1), Color(0xFF22143F)],
    ),
    _Pagina(
      emoji: '🔒',
      titulo: 'Privado\npor diseño',
      subtitulo: 'Todo se guarda en tu teléfono. Tú decides qué compartes.',
      colores: [Color(0xFF8B5CF6), Color(0xFF2B1B52)],
    ),
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  Future<void> _terminar() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(OnboardingScreen.clavePref, true);
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainNavigation(),
        transitionsBuilder: (_, a, __, child) => FadeTransition(opacity: a, child: child),
        transitionDuration: const Duration(milliseconds: 450),
      ),
    );
  }

  void _siguiente() {
    if (_pagina == _paginas.length - 1) {
      _terminar();
      return;
    }
    _ctrl.nextPage(
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final ultima = _pagina == _paginas.length - 1;

    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 8, 12, 0),
                child: TextButton(
                  onPressed: _terminar,
                  child: Text(
                    'Saltar',
                    style: TextStyle(
                      fontSize: 14,
                      color: Colors.white.withValues(alpha: ultima ? 0 : 0.55),
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _ctrl,
                itemCount: _paginas.length,
                onPageChanged: (i) => setState(() => _pagina = i),
                itemBuilder: (context, i) => _PaginaVista(pagina: _paginas[i]),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_paginas.length, (i) {
                final activo = i == _pagina;
                return AnimatedContainer(
                  duration: const Duration(milliseconds: 220),
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: activo ? 20 : 7,
                  height: 7,
                  decoration: BoxDecoration(
                    color: activo ? Colors.white : const Color(0xFF4D4D4D),
                    borderRadius: BorderRadius.circular(4),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 26, 24, 26),
              child: GestureDetector(
                onTap: _siguiente,
                child: Container(
                  height: 56,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(28),
                  ),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        ultima ? 'Empezar' : 'Continuar',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(width: 8),
                      const Icon(Icons.arrow_forward_rounded, size: 18, color: Colors.black),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PaginaVista extends StatelessWidget {
  const _PaginaVista({required this.pagina});

  final _Pagina pagina;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 200,
              height: 200,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  center: const Alignment(-0.25, -0.3),
                  radius: 0.9,
                  colors: [
                    pagina.colores.first.withValues(alpha: 0.85),
                    pagina.colores.last,
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: pagina.colores.first.withValues(alpha: 0.35),
                    blurRadius: 60,
                    spreadRadius: 6,
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: Text(pagina.emoji, style: const TextStyle(fontSize: 68)),
            ),
          ),
          const SizedBox(height: 48),
          Text(
            pagina.titulo,
            style: const TextStyle(
              fontSize: 31,
              height: 1.16,
              fontWeight: FontWeight.w700,
              color: Colors.white,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            pagina.subtitulo,
            style: const TextStyle(
              fontSize: 14,
              height: 1.5,
              color: Color(0xFF9A9A9A),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pagina {
  const _Pagina({
    required this.emoji,
    required this.titulo,
    required this.subtitulo,
    required this.colores,
  });

  final String emoji;
  final String titulo;
  final String subtitulo;
  final List<Color> colores;
}
