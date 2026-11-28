import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'package:arcanos_mayores/data/pinnacles_data.dart';
import 'package:arcanos_mayores/services/database_service.dart';
import 'package:arcanos_mayores/services/personal_numbers.dart';
import 'package:arcanos_mayores/services/pinnacles.dart';
import 'package:arcanos_mayores/theme.dart';

/// Módulo Pináculos: los 4 ciclos de vida que salen de la fecha de
/// nacimiento, con sus rangos de edad, interpretación y retos.
/// Segunda tarjeta de la sección Numerología.
class PinnaclesScreen extends StatefulWidget {
  const PinnaclesScreen({super.key});

  @override
  State<PinnaclesScreen> createState() => _PinnaclesScreenState();
}

class _PinnaclesScreenState extends State<PinnaclesScreen> {
  DateTime? _fecha;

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
      }
    });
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
    final hoy = DateTime.now();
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
                    style: TextStyle(
                      fontSize: 14,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Los ciclos se cuentan desde los 36 menos tu Número de Vida '
                    '(${36 - _cierre()} años el primero) y duran 9 años cada uno.',
                    style: TextStyle(
                      fontSize: 12,
                      height: 1.4,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.55),
                    ),
                  ),
                  const SizedBox(height: 16),
                  ..._tarjetas(hoy),
                  const SizedBox(height: 8),
                  const Divider(height: 32, color: AppTheme.goldAccent),
                  Text(
                    'RETOS DEL CAMINO',
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.7),
                    ),
                  ),
                  const SizedBox(height: 12),
                  ..._retos(),
                  const SizedBox(height: 16),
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

  int _cierre() => 36 - PersonalNumbers.numeroDeVida(_fecha!);

  List<Widget> _tarjetas(DateTime hoy) {
    final ciclos = Pinaculos.calcular(_fecha!);
    final actual = Pinaculos.indiceActual(_fecha!, hoy);
    return [
      for (var i = 0; i < ciclos.length; i++) ...[
        _PinaculoCard(pinaculo: ciclos[i], esActual: i == actual),
        const SizedBox(height: 14),
      ],
    ];
  }

  List<Widget> _retos() {
    final retos = Pinaculos.retos(_fecha!);
    final ciclos = Pinaculos.calcular(_fecha!);
    return [
      for (var i = 0; i < retos.length; i++)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Reto ${i + 1} · ${ciclos[i].rangoEdades}',
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppTheme.goldAccent,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                '${retoInfo[retos[i]]!.nombre} ($retos[i]): ${retoInfo[retos[i]]!.texto}',
                style: const TextStyle(fontSize: 14, height: 1.35),
              ),
            ],
          ),
        ),
    ];
  }
}

class _PinaculoCard extends StatelessWidget {
  final Pinaculo pinaculo;
  final bool esActual;

  const _PinaculoCard({required this.pinaculo, required this.esActual});

  @override
  Widget build(BuildContext context) {
    final info = pinaculoInfo[pinaculo.numero]!;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(alpha: esActual ? 0.6 : 0.35),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: AppTheme.goldAccent.withValues(alpha: esActual ? 0.9 : 0.25),
          width: esActual ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'CICLO ${pinaculo.ciclo} · ${pinaculo.rangoEdades.toUpperCase()}',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.8,
                    color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
                  ),
                ),
              ),
              if (esActual)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: AppTheme.goldAccent,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'EN CURSO',
                    style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: Colors.black),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Container(
                width: 66,
                height: 66,
                alignment: Alignment.center,
                decoration: const BoxDecoration(shape: BoxShape.circle, color: AppTheme.purplePrimary),
                child: Text(
                  '${pinaculo.numero}',
                  style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: Colors.white),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(info.titulo, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(
                      pinaculo.desglose,
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.65),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const Divider(height: 26, color: AppTheme.goldAccent),
          _Seccion(icono: Icons.auto_awesome_outlined, titulo: 'Esencia', texto: info.esencia),
          _Seccion(icono: Icons.trending_up, titulo: 'Oportunidad', texto: info.oportunidad),
          _Seccion(icono: Icons.lightbulb_outline, titulo: 'Recomendación', texto: info.recomendacion),
        ],
      ),
    );
  }
}

class _Seccion extends StatelessWidget {
  final IconData icono;
  final String titulo;
  final String texto;

  const _Seccion({required this.icono, required this.titulo, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [
            Icon(icono, size: 15, color: AppTheme.goldAccent),
            const SizedBox(width: 6),
            Text(
              titulo,
              style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: AppTheme.goldAccent),
            ),
          ]),
          const SizedBox(height: 3),
          Text(texto, style: const TextStyle(fontSize: 14, height: 1.35)),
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
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.timeline, size: 64, color: AppTheme.goldAccent),
            const SizedBox(height: 16),
            const Text(
              'Elige tu fecha de nacimiento',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(
              'Para calcular tus 4 pináculos y tus retos.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 14,
                color: Theme.of(context).colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: onElegirFecha,
              icon: const Icon(Icons.event),
              label: const Text('Elegir fecha'),
            ),
          ],
        ),
      ),
    );
  }
}
