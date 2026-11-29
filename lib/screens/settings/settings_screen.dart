import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:arcanos_mayores/services/notification_service.dart';
import '../../theme.dart';
import '../../services/database_service.dart';
import '../../services/update_service.dart';
import '../../services/theme_provider.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  UpdateStatus _updateStatus = UpdateStatus.idle;
  UpdateInfo? _updateInfo;
  double _downloadProgress = 0;
  final _apiKeyController = TextEditingController();
  final _baseUrlController = TextEditingController();
  final _modelController = TextEditingController();
  bool _notificationsEnabled = true;
  bool _ocultarApiKey = true;
  String _appVersion = '';

  @override
  void initState() {
    super.initState();
    _loadSettings();
    _loadVersion();
  }

  Future<void> _loadVersion() async {
    final info = await PackageInfo.fromPlatform();
    if (mounted) setState(() => _appVersion = info.version);
  }

  @override
  void dispose() {
    _apiKeyController.dispose();
    _baseUrlController.dispose();
    _modelController.dispose();
    super.dispose();
  }

  Future<void> _loadSettings() async {
    final prefs = await SharedPreferences.getInstance();
    final storage = FlutterSecureStorage();
    _apiKeyController.text = (await storage.read(key: 'arcano_ai_key')) ?? '';
    _baseUrlController.text = prefs.getString('arcano_ai_base_url') ?? '';
    _modelController.text = prefs.getString('arcano_ai_model') ?? '';
    _notificationsEnabled = prefs.getBool('notifications_enabled') ?? true;
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Configuración')),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Container(padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
          decoration: BoxDecoration(color: _superficie(context), borderRadius: BorderRadius.circular(22), border: Border.all(color: _borde(context))),
          child: Row(children: [
            Container(width: 40, height: 40, decoration: const BoxDecoration(color: Color(0xFF2A2A35), shape: BoxShape.circle),
              child: const Icon(Icons.auto_awesome, color: AppTheme.goldAccent, size: 20)),
            const SizedBox(width: 12),
            Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('PsicoTarot v$_appVersion', style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: _texto(context))),
              const SizedBox(height: 2),
              Text('Arcanos Mayores', style: TextStyle(fontSize: 13, color: _textoSuave(context))),
            ])),
            const Icon(Icons.verified_rounded, size: 26, color: AppTheme.exito),
          ])),
        const SizedBox(height: 20),
        _Card(title: 'Apariencia', icon: Icons.palette_outlined,
          child: _buildThemeSelector()),
        const SizedBox(height: 12),
        _Card(title: 'Carta del Dia', icon: Icons.notifications_outlined,
          child: _buildNotificationToggle()),
        const SizedBox(height: 12),
        _Card(title: 'API de IA', icon: Icons.key,
          child: _buildApiSection()),
        const SizedBox(height: 12),
        _Card(title: 'Acerca de', icon: Icons.info_outline,
          child: const Text('Herramienta terapeutica basada en PsicoTarot, Linea de Vida, Regresiones y Constelaciones Familiares.')),
        const SizedBox(height: 12),
        _Card(title: 'Privacidad', icon: Icons.security,
          child: const Text('Todos tus datos se almacenan localmente. No se comparte informacion personal.')),
        const SizedBox(height: 12),
        _Card(title: 'Actualizaciones', icon: Icons.system_update,
          child: _buildUpdateSection()),
        const SizedBox(height: 12),
        _Card(title: 'Gestion de Datos', icon: Icons.storage,
          child: TextButton.icon(onPressed: () => _borrar(context), icon: const Icon(Icons.delete_forever, color: Colors.red), label: const Text('Limpiar datos', style: TextStyle(color: Colors.red)))),
      ]),
    );
  }

  Widget _buildThemeSelector() {
    final themeProvider = context.watch<ThemeProvider>();
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      SegmentedButton<ThemeMode>(
        segments: const [
          ButtonSegment(value: ThemeMode.system, icon: Icon(Icons.brightness_auto), label: Text('Auto')),
          ButtonSegment(value: ThemeMode.light, icon: Icon(Icons.light_mode), label: Text('Claro')),
          ButtonSegment(value: ThemeMode.dark, icon: Icon(Icons.dark_mode), label: Text('Oscuro')),
        ],
        selected: {themeProvider.mode},
        onSelectionChanged: (mode) => themeProvider.setMode(mode.first),
      ),
      const SizedBox(height: 16),
      const Text('Paleta de color', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: AppTheme.purplePrimary)),
      const SizedBox(height: 8),
      Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: ThemeProvider.palettes.map((p) {
          final selected = themeProvider.palette == p;
          final seed = Color(AppTheme.paletteSeeds[p]!);
          return GestureDetector(
            onTap: () => themeProvider.setPalette(p),
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: 44, height: 44,
              decoration: BoxDecoration(
                color: seed,
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? AppTheme.goldAccent : seed.withAlpha(100),
                  width: selected ? 3 : 1,
                ),
                boxShadow: selected
                    ? [BoxShadow(color: seed.withAlpha(80), blurRadius: 8, spreadRadius: 1)]
                    : null,
              ),
              child: selected
                  ? const Icon(Icons.check, color: Colors.white, size: 22)
                  : null,
            ),
          );
        }).toList(),
      ),
    ]);
  }

  Widget _buildNotificationToggle() {
    return SwitchListTile(
      title: const Text('Recordatorio diario'),
      subtitle: const Text('Notificacion cada manana con tu carta del dia'),
      value: _notificationsEnabled,
      onChanged: (v) async {
        setState(() => _notificationsEnabled = v);
        final prefs = await SharedPreferences.getInstance();
        await prefs.setBool('notifications_enabled', v);
        if (v) {
          await NotificationService.scheduleDailyCard();
        } else {
          await NotificationService.cancelScheduled();
        }
      },
      contentPadding: EdgeInsets.zero,
    );
  }

  Widget _buildApiSection() {
    return Column(children: [
      _apiField('URL Base', 'https://api.openai.com/v1', _baseUrlController, 'arcano_ai_base_url'),
      const SizedBox(height: 12),
      _apiField('Modelo', 'gpt-4o-mini', _modelController, 'arcano_ai_model'),
      const SizedBox(height: 12),
      _apiKeyField(),
      Align(
        alignment: Alignment.centerRight,
        child: TextButton.icon(
          onPressed: () async {
            await _guardarApiKey(_apiKeyController.text);
            final prefs = await SharedPreferences.getInstance();
            await prefs.setString('arcano_ai_base_url', _baseUrlController.text.trim());
            await prefs.setString('arcano_ai_model', _modelController.text.trim());
          },
          icon: const Icon(Icons.save, size: 18),
          label: const Text('Guardar'),
        ),
      ),
      const SizedBox(height: 8),
      const Text('Compatible con OpenAI, Anthropic, Google, Ollama y cualquier API compatible con OpenAI.',
        style: TextStyle(fontSize: 11, color: Colors.grey)),
    ]);
  }

  Widget _apiKeyField() {
    return TextField(
      controller: _apiKeyController,
      obscureText: _ocultarApiKey,
      autocorrect: false,
      enableSuggestions: false,
      decoration: InputDecoration(
        labelText: 'API Key',
        hintText: 'sk-...',
        isDense: true,
        suffixIcon: IconButton(
          tooltip: _ocultarApiKey ? 'Mostrar' : 'Ocultar',
          icon: Icon(_ocultarApiKey ? Icons.visibility_off : Icons.visibility, size: 20),
          onPressed: () => setState(() => _ocultarApiKey = !_ocultarApiKey),
        ),
      ),
      onSubmitted: (v) => _guardarApiKey(v),
    );
  }

  Future<void> _guardarApiKey(String v) async {
    final storage = FlutterSecureStorage();
    await storage.write(key: 'arcano_ai_key', value: v.trim());
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('API Key guardada')),
      );
    }
  }

  Widget _apiField(String label, String hint, TextEditingController ctrl, String prefKey) {
    return TextField(
      controller: ctrl,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        isDense: true,
      ),
      onSubmitted: (v) async {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(prefKey, v);
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('$label guardado')),
          );
        }
      },
    );
  }

  Widget _buildUpdateSection() {
    return Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
      if (_updateStatus == UpdateStatus.idle)
        TextButton.icon(
          onPressed: _checkForUpdates,
          icon: const Icon(Icons.search, color: AppTheme.purplePrimary),
          label: const Text('Buscar actualizaciones', style: TextStyle(color: AppTheme.purplePrimary)),
        ),
      if (_updateStatus == UpdateStatus.checking)
        const Row(children: [
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 10),
          Text('Buscando actualizaciones...'),
        ]),
      if (_updateStatus == UpdateStatus.upToDate)
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.check_circle, color: Colors.green, size: 18),
            SizedBox(width: 6),
            Text('Ya tienes la ultima version', style: TextStyle(color: Colors.green)),
          ]),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: _checkForUpdates,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Verificar de nuevo'),
          ),
        ]),
      if (_updateStatus == UpdateStatus.available)
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.system_update, color: AppTheme.goldAccent, size: 18),
            SizedBox(width: 6),
            Text('Nueva version disponible', style: TextStyle(color: AppTheme.goldAccent, fontWeight: FontWeight.bold)),
          ]),
          const SizedBox(height: 8),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              onPressed: _downloadAndInstall,
              icon: const Icon(Icons.download, size: 18),
              label: const Text('Descargar e instalar'),
              style: ElevatedButton.styleFrom(
                backgroundColor: AppTheme.purplePrimary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ]),
      if (_updateStatus == UpdateStatus.downloading)
        Column(children: [
          LinearProgressIndicator(
            value: _downloadProgress,
            backgroundColor: Colors.grey[300],
            color: AppTheme.purplePrimary,
          ),
          const SizedBox(height: 6),
          Text('Descargando... ${(_downloadProgress * 100).toStringAsFixed(0)}%',
            style: const TextStyle(fontSize: 12, color: Colors.grey)),
        ]),
      if (_updateStatus == UpdateStatus.error)
        Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.error_outline, color: Colors.red, size: 18),
            SizedBox(width: 6),
            Text('Error al buscar actualizacion', style: TextStyle(color: Colors.red)),
          ]),
          const SizedBox(height: 6),
          TextButton.icon(
            onPressed: _checkForUpdates,
            icon: const Icon(Icons.refresh, size: 16),
            label: const Text('Intentar de nuevo'),
          ),
        ]),
      if (_updateStatus == UpdateStatus.installing)
        const Row(children: [
          SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
          SizedBox(width: 10),
          Text('Instalando...'),
        ]),
    ]);
  }

  Future<void> _checkForUpdates() async {
    setState(() => _updateStatus = UpdateStatus.checking);

    final info = await UpdateService.checkForUpdate();

    if (!mounted) return;

    if (info == null) {
      setState(() {
        _updateStatus = UpdateStatus.error;
        _updateInfo = null;
      });
    } else if (!info.isNewer) {
      setState(() {
        _updateStatus = UpdateStatus.upToDate;
        _updateInfo = null;
      });
    } else {
      setState(() {
        _updateStatus = UpdateStatus.available;
        _updateInfo = info;
      });
    }
  }

  Future<void> _downloadAndInstall() async {
    if (_updateInfo == null) return;

    setState(() {
      _updateStatus = UpdateStatus.downloading;
      _downloadProgress = 0;
    });

    final file = await UpdateService.downloadApk(
      _updateInfo!.downloadUrl,
      sha256Url: _updateInfo!.sha256Url,
      onProgress: (progress) {
        if (mounted) setState(() => _downloadProgress = progress);
      },
    );

    if (file == null || !mounted) {
      if (mounted) {
        setState(() {
          _updateStatus = UpdateStatus.error;
          _updateInfo = null;
        });
      }
      return;
    }

    setState(() => _updateStatus = UpdateStatus.installing);
    bool instalado = false;
    try {
      instalado = await UpdateService.installApk(file.path);
    } catch (_) {
      instalado = false;
    } finally {
      // Sin esto el spinner de "Instalando..." quedaba eterno si el
      // instalador fallaba (permiso denegado, APK corrupto, etc).
      if (mounted) {
        setState(() => _updateStatus = instalado ? UpdateStatus.idle : UpdateStatus.error);
      }
    }
  }

  void _borrar(BuildContext c) {
    showDialog(context: c, builder: (ctx) => AlertDialog(
      title: const Text('Limpiar Datos'),
      content: const Text('Se eliminaran todos los datos almacenados.'),
      actions: [TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Cancelar')),
        TextButton(onPressed: () async {
          Navigator.pop(ctx);
          await DatabaseService.deleteDatabase();
          if (c.mounted) {
            ScaffoldMessenger.of(c).showSnackBar(
              const SnackBar(content: Text('Datos eliminados correctamente')),
            );
          }
        }, child: const Text('Eliminar', style: TextStyle(color: Colors.red)))],
    ));
  }
}

enum UpdateStatus { idle, checking, upToDate, available, downloading, installing, error }

class _Card extends StatelessWidget {
  final String title; final IconData icon; final Widget child;
  const _Card({required this.title, required this.icon, required this.child});
  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOut,
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
      decoration: BoxDecoration(color: _superficie(context), borderRadius: BorderRadius.circular(22), border: Border.all(color: _borde(context))),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Row(children: [Icon(icon, color: AppTheme.purplePrimary, size: 18), const SizedBox(width: 8), Text(title, style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: _texto(context)))]),
        const SizedBox(height: 12), child,
      ]),
    );
  }
}

bool _oscuro(BuildContext c) => Theme.of(c).brightness == Brightness.dark;
Color _superficie(BuildContext c) => _oscuro(c) ? const Color(0xFF1C1C26) : AppTheme.superficie;
Color _borde(BuildContext c) => _oscuro(c) ? const Color(0xFF2E2E3A) : AppTheme.borde;
Color _texto(BuildContext c) => _oscuro(c) ? AppTheme.textLight : AppTheme.ink;
Color _textoSuave(BuildContext c) => _oscuro(c) ? const Color(0xFF9E9EA8) : AppTheme.inkSuave;
