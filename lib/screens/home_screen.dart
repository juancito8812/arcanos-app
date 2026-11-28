import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../theme.dart';
import '../utils/route_transitions.dart';
import '../utils/animated_widgets.dart';
import '../widgets/daily_card_banner.dart';
import '../services/update_service.dart';
import 'life_line/life_line_input_screen.dart';
import 'tarot/tarot_menu_screen.dart';
import 'regressions/regression_screen.dart';
import 'constellations/constellation_screen.dart';
import 'arrangements/numeric_arrangements_screen.dart';
import 'library/arcana_library_screen.dart';

/// Home estilo Yummy: cabecera con avatar, héroe (carta del día) y rejilla 2×2
/// de servicios sobre tarjetas blancas con iconos en pastilla lavanda.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  UpdateInfo? _updateInfo;
  String _nombre = '';

  static final List<_Servicio> _servicios = [
    _Servicio('Línea de Vida', 'Tus 5 arcanos', '🌟', AppTheme.lavanda,
        (_) => const LifeLineInputScreen()),
    _Servicio('Tarot', 'Lecturas guiadas', '🔮', const Color(0xFFF3E8FD),
        (_) => const TarotMenuScreen()),
    _Servicio('Regresiones', 'Viaje interior', '🧘', const Color(0xFFE6F7F1),
        (_) => const RegressionScreen()),
    _Servicio('Constelaciones', 'Sistema familiar', '👨‍👩‍👧', const Color(0xFFFDF1E3),
        (_) => const ConstellationScreen()),
  ];

  @override
  void initState() {
    super.initState();
    _cargarNombre();
    _checkForUpdates();
  }

  Future<void> _cargarNombre() async {
    final prefs = await SharedPreferences.getInstance();
    final n = prefs.getString('nombre_perfil') ?? prefs.getString('nombre') ?? '';
    if (!mounted) return;
    setState(() => _nombre = n.trim());
  }

  Future<void> _checkForUpdates() async {
    await Future.delayed(const Duration(seconds: 2));
    final info = await UpdateService.checkForUpdate();
    if (!mounted) return;
    setState(() {
      _updateInfo = (info != null && info.isNewer) ? info : null;
    });
    if (_updateInfo != null) {
      final prefs = await SharedPreferences.getInstance();
      final lastReminder = prefs.getInt('last_update_reminder') ?? 0;
      final now = DateTime.now().millisecondsSinceEpoch;
      if (now - lastReminder > 24 * 60 * 60 * 1000) {
        await prefs.setInt('last_update_reminder', now);
        if (mounted) _showUpdateDialog(context);
      }
    }
  }

  void _showUpdateDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Nueva versión ${_updateInfo!.version}'),
        content: SingleChildScrollView(
          child: Text(_updateInfo!.changelog ?? 'Nuevos cambios disponibles'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Más tarde'),
          ),
          ElevatedButton.icon(
            onPressed: () {
              Navigator.pop(ctx);
              _downloadAndInstall();
            },
            icon: const Icon(Icons.download, size: 18),
            label: const Text('Descargar e instalar'),
          ),
        ],
      ),
    );
  }

  Future<void> _downloadAndInstall() async {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (_) => _DownloadProgressDialog(url: _updateInfo!.downloadUrl),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final ancho = MediaQuery.of(context).size.width;
    final anchoTarjeta = (ancho - 40 - 14) / 2;

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              StaggeredFadeIn(index: 0, child: _Cabecera(nombre: _nombre)),
              if (_updateInfo != null)
                _UpdateBanner(
                  updateInfo: _updateInfo!,
                  onTap: () => _showUpdateDialog(context),
                ),
              const SizedBox(height: 18),
              const StaggeredFadeIn(index: 0, child: DailyCardBanner()),
              const SizedBox(height: 24),
              const _TituloSeccion('Explora', 'Tu sesión de hoy'),
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 14,
                children: List.generate(_servicios.length, (i) {
                  final s = _servicios[i];
                  return StaggeredFadeIn(
                    index: i + 1,
                    child: SizedBox(
                      width: anchoTarjeta,
                      child: _TarjetaServicio(
                        data: s,
                        onTap: () => navigateWithScale(context, s.builder(context)),
                      ),
                    ),
                  );
                }),
              ),
              const SizedBox(height: 24),
              const _TituloSeccion('Más herramientas', 'Para profundizar'),
              const SizedBox(height: 12),
              StaggeredFadeIn(
                index: 5,
                child: _TarjetaLista(
                  emoji: '🔢',
                  titulo: 'Arreglos numerológicos',
                  subtitulo: 'Analiza tu fecha y tus ciclos',
                  onTap: () => navigateWithScale(
                      context, const NumericArrangementsScreen()),
                ),
              ),
              const SizedBox(height: 12),
              StaggeredFadeIn(
                index: 6,
                child: _TarjetaLista(
                  emoji: '📚',
                  titulo: 'Biblioteca de arcanos',
                  subtitulo: 'Los 22 arcanos mayores',
                  onTap: () => navigateWithScale(
                      context, const ArcanaLibraryScreen()),
                ),
              ),
              const SizedBox(height: 24),
              StaggeredFadeIn(index: 7, child: _Banner(titulo: 'Lo nuevo ✨')),
              if (isDark) const SizedBox(height: 8),
            ],
          ),
        ),
      ),
    );
  }
}

// ─────────────────────────── cabecera ───────────────────────────

class _Cabecera extends StatelessWidget {
  final String nombre;
  const _Cabecera({required this.nombre});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final saludo = nombre.isEmpty ? 'Consultante' : nombre.split(' ').first;
    final inicial = saludo.characters.first.toUpperCase();

    return Row(children: [
      Container(
        width: 48,
        height: 48,
        decoration: BoxDecoration(
          gradient: AppTheme.degradadoMarca,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.sombraSuave,
        ),
        alignment: Alignment.center,
        child: Text(
          inicial,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
      const SizedBox(width: 12),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Hola, $saludo',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.w700,
                color: isDark ? Colors.white : AppTheme.ink,
                letterSpacing: -0.3,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              'Tu energía de hoy',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w500,
                color: isDark ? AppTheme.textLight : AppTheme.inkSuave,
              ),
            ),
          ],
        ),
      ),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: isDark ? AppTheme.darkCard : Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: AppTheme.sombraSuave,
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          const Text('✨', style: TextStyle(fontSize: 13)),
          const SizedBox(width: 5),
          Text(
            'Hoy',
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isDark ? Colors.white : AppTheme.purplePrimary,
            ),
          ),
        ]),
      ),
    ]);
  }
}

// ─────────────────────────── secciones ───────────────────────────

class _TituloSeccion extends StatelessWidget {
  final String titulo;
  final String subtitulo;
  const _TituloSeccion(this.titulo, this.subtitulo);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Text(
          titulo,
          style: TextStyle(
            fontSize: 17,
            fontWeight: FontWeight.w700,
            color: isDark ? Colors.white : AppTheme.ink,
            letterSpacing: -0.2,
          ),
        ),
        const SizedBox(width: 8),
        Padding(
          padding: const EdgeInsets.only(bottom: 2),
          child: Text(
            subtitulo,
            style: TextStyle(
              fontSize: 11.5,
              fontWeight: FontWeight.w500,
              color: isDark ? AppTheme.textLight : AppTheme.inkSuave,
            ),
          ),
        ),
      ],
    );
  }
}

class _Servicio {
  final String titulo;
  final String subtitulo;
  final String emoji;
  final Color fondoIcono;
  final WidgetBuilder builder;
  const _Servicio(
      this.titulo, this.subtitulo, this.emoji, this.fondoIcono, this.builder);
}

class _TarjetaServicio extends StatefulWidget {
  final _Servicio data;
  final VoidCallback onTap;
  const _TarjetaServicio({required this.data, required this.onTap});

  @override
  State<_TarjetaServicio> createState() => _TarjetaServicioState();
}

class _TarjetaServicioState extends State<_TarjetaServicio> {
  double _escala = 1;

  void _set(double v) => setState(() => _escala = v);

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return GestureDetector(
      onTapDown: (_) => _set(0.96),
      onTapCancel: () => _set(1),
      onTapUp: (_) {
        _set(1);
        widget.onTap();
      },
      child: AnimatedScale(
        scale: _escala,
        duration: const Duration(milliseconds: 140),
        curve: Curves.easeOut,
        child: Container(
          padding: const EdgeInsets.all(16),
          constraints: const BoxConstraints(minHeight: 132),
          decoration: BoxDecoration(
            color: isDark ? AppTheme.darkCard : Colors.white,
            borderRadius: BorderRadius.circular(AppTheme.radio),
            boxShadow: AppTheme.sombraSuave,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      widget.data.titulo,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 14,
                        height: 1.2,
                        fontWeight: FontWeight.w700,
                        color: isDark ? Colors.white : AppTheme.ink,
                      ),
                    ),
                  ),
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: isDark
                          ? widget.data.fondoIcono.withValues(alpha: 0.16)
                          : widget.data.fondoIcono,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    alignment: Alignment.center,
                    child: Text(widget.data.emoji,
                        style: const TextStyle(fontSize: 20)),
                  ),
                ],
              ),
              const Spacer(),
              Row(children: [
                Flexible(
                  child: Text(
                    widget.data.subtitulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppTheme.textLight : AppTheme.inkSuave,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                Icon(Icons.chevron_right_rounded,
                    size: 16,
                    color: isDark ? AppTheme.textLight : AppTheme.inkSuave),
              ]),
            ],
          ),
        ),
      ),
    );
  }
}

class _TarjetaLista extends StatelessWidget {
  final String emoji;
  final String titulo;
  final String subtitulo;
  final VoidCallback onTap;
  const _TarjetaLista({
    required this.emoji,
    required this.titulo,
    required this.subtitulo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return Material(
      color: isDark ? AppTheme.darkCard : Colors.white,
      borderRadius: BorderRadius.circular(AppTheme.radio),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTheme.radio),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: isDark
                    ? AppTheme.purplePrimary.withValues(alpha: 0.18)
                    : AppTheme.lavanda,
                borderRadius: BorderRadius.circular(15),
              ),
              alignment: Alignment.center,
              child: Text(emoji, style: const TextStyle(fontSize: 21)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: isDark ? Colors.white : AppTheme.ink,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w500,
                      color: isDark ? AppTheme.textLight : AppTheme.inkSuave,
                    ),
                  ),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded,
                color: isDark ? AppTheme.textLight : AppTheme.inkSuave),
          ]),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  final String titulo;
  const _Banner({required this.titulo});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: AppTheme.degradadoMarca,
        borderRadius: BorderRadius.circular(AppTheme.radio),
        boxShadow: [
          BoxShadow(
            color: AppTheme.purplePrimary.withValues(alpha: 0.28),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Row(children: [
        const Text('🌙', style: TextStyle(fontSize: 26)),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                titulo,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 3),
              Text(
                'Nuevas lecturas y ciclos cada semana',
                style: TextStyle(
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: Colors.white.withValues(alpha: 0.82),
                ),
              ),
            ],
          ),
        ),
      ]),
    );
  }
}

// ─────────────────────────── actualización ───────────────────────────

class _UpdateBanner extends StatelessWidget {
  final UpdateInfo updateInfo;
  final VoidCallback onTap;
  const _UpdateBanner({required this.updateInfo, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 14),
      child: Material(
        color: AppTheme.lavanda,
        borderRadius: BorderRadius.circular(18),
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(children: [
              const Icon(Icons.system_update_rounded,
                  color: AppTheme.purplePrimary, size: 20),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Nueva versión ${updateInfo.version} disponible',
                  style: const TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: AppTheme.purpleDark),
                ),
              ),
              const Icon(Icons.chevron_right_rounded,
                  color: AppTheme.purplePrimary),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DownloadProgressDialog extends StatefulWidget {
  final String url;
  const _DownloadProgressDialog({required this.url});

  @override
  State<_DownloadProgressDialog> createState() => _DownloadProgressDialogState();
}

class _DownloadProgressDialogState extends State<_DownloadProgressDialog> {
  double _progress = 0;
  bool _downloaded = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _empezarDescarga();
  }

  Future<void> _empezarDescarga() async {
    final file = await UpdateService.downloadApk(
      widget.url,
      onProgress: (p) {
        if (mounted) setState(() => _progress = p);
      },
    );
    if (!mounted) return;
    if (file != null) {
      setState(() => _downloaded = true);
      await UpdateService.installApk(file.path);
      if (mounted) Navigator.of(context).pop();
    } else {
      setState(() => _error = 'Error al descargar la actualización');
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Actualizando...'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (_error != null) ...[
            Icon(Icons.error, color: Colors.red[400], size: 48),
            const SizedBox(height: 12),
            Text(_error!),
            const SizedBox(height: 12),
            TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Cerrar'),
            ),
          ] else if (_downloaded) ...[
            const Icon(Icons.check_circle, color: Colors.green, size: 48),
            const SizedBox(height: 12),
            const Text('Descarga completada, instalando...'),
          ] else ...[
            const CircularProgressIndicator(),
            const SizedBox(height: 16),
            Text('${(_progress * 100).toStringAsFixed(0)}%'),
          ],
        ],
      ),
    );
  }
}
