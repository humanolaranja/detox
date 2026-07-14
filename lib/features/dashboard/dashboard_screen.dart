import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/services/storage_service.dart';
import '../../core/services/app_usage_service.dart';
import '../../core/theme/app_theme.dart';
import '../blocker/blocker_screen.dart';
import '../settings/settings_screen.dart';
import '../permissions/permissions_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  static const _channel = MethodChannel('com.example.detox/permissions');

  List<Map<String, String>> _blockedApps = [];
  Map<String, String> _usageMap = {};
  Map<String, AppInfo?> _appInfoMap = {};
  bool _loading = true;
  bool _allPermissionsGranted = true;

  @override
  void initState() {
    super.initState();
    _loadData();
    _checkPermissions();
  }

  Future<void> _checkPermissions() async {
    bool accessibility = false;
    bool usageStats = false;
    bool battery = false;
    try {
      accessibility = await _channel.invokeMethod('isAccessibilityEnabled') ?? false;
      usageStats = await _channel.invokeMethod('isUsageStatsEnabled') ?? false;
      battery = await _channel.invokeMethod('isBatteryOptimizationIgnored') ?? false;
    } catch (_) {}
    if (mounted) {
      setState(() => _allPermissionsGranted = accessibility && usageStats && battery);
    }
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final storage = await StorageService.getInstance();
    final apps = await storage.getBlockedApps();
    final usageService = AppUsageService.getInstance();

    final Map<String, String> usage = {};
    final Map<String, AppInfo?> appInfoMap = {};
    for (final app in apps) {
      final pkg = app['packageName'] ?? '';
      if (pkg.isNotEmpty) {
        usage[pkg] = await usageService.getUsageToday(pkg);
        try {
          appInfoMap[pkg] = await InstalledApps.getAppInfo(pkg);
        } catch (_) {
          appInfoMap[pkg] = null;
        }
      }
    }

    if (mounted) {
      setState(() {
        _blockedApps = apps;
        _usageMap = usage;
        _appInfoMap = appInfoMap;
        _loading = false;
      });
    }
  }

  Future<void> _removeApp(String packageName) async {
    final storage = await StorageService.getInstance();
    await storage.removeBlockedApp(packageName);
    await _loadData();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.backgroundColor,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Image.asset(
              'assets/logo.png',
              height: 32,
              errorBuilder: (context, error, stackTrace) =>
                  const Icon(Icons.spa, color: AppTheme.accentColor, size: 32),
            ),
            const SizedBox(width: 10),
            const Text('Detox Digital'),
          ],
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.security, color: AppTheme.textPrimary),
            tooltip: 'Permissões',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const PermissionsScreen()));
            },
          ),
          IconButton(
            icon: const Icon(Icons.add_circle_outline, color: AppTheme.accentColor),
            tooltip: 'Adicionar app',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              _loadData();
            },
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentColor))
          : _blockedApps.isEmpty
          ? _buildEmptyState()
          : _buildAppList(),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.phone_android, color: AppTheme.textSecondary, size: 72),
          const SizedBox(height: 16),
          const Text(
            'Nenhum app restrito ainda',
            style: TextStyle(color: AppTheme.textPrimary, fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          const Text(
            'Toque no + para adicionar aplicativos\nque você quer limitar o uso.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14),
          ),
          const SizedBox(height: 24),
          ElevatedButton.icon(
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              _loadData();
            },
            icon: const Icon(Icons.add),
            label: const Text('Adicionar apps'),
          ),
        ],
      ),
    );
  }

  Widget _buildAppList() {
    return RefreshIndicator(
      onRefresh: _loadData,
      color: AppTheme.accentColor,
      backgroundColor: AppTheme.surfaceColor,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Header
          const Text(
            'Apps Monitorados',
            style: TextStyle(color: AppTheme.textSecondary, fontSize: 13, letterSpacing: 1.2),
          ),
          const SizedBox(height: 12),

          // App cards
          ..._blockedApps.map((app) => _buildAppCard(app)),

          const SizedBox(height: 16),

          // Add more button
          OutlinedButton.icon(
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              _loadData();
            },
            icon: const Icon(Icons.add, color: AppTheme.accentColor),
            label: const Text('Adicionar mais apps', style: TextStyle(color: AppTheme.accentColor)),
            style: OutlinedButton.styleFrom(
              side: const BorderSide(color: AppTheme.accentColor),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
          ),

          const SizedBox(height: 24),

          // Permissions reminder — only shown when permissions are missing
          if (!_allPermissionsGranted)
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppTheme.surfaceColor,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: AppTheme.warningColor.withValues(alpha: 0.4)),
              ),
              child: Row(
                children: [
                  const Icon(Icons.info_outline, color: AppTheme.warningColor, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Permissões necessárias',
                          style: TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'Para o bloqueio funcionar, ative a Acessibilidade e o Uso de Apps nas configurações.',
                          style: TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                        ),
                        const SizedBox(height: 8),
                        GestureDetector(
                          onTap: () async {
                            await Navigator.push(context, MaterialPageRoute(builder: (_) => const PermissionsScreen()));
                            _checkPermissions();
                          },
                          child: const Text(
                            'Verificar permissões →',
                            style: TextStyle(color: AppTheme.accentColor, fontSize: 12, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildAppCard(Map<String, String> app) {
    final packageName = app['packageName'] ?? '';
    final appName = app['appName'] ?? packageName;
    final usage = _usageMap[packageName] ?? '...';
    final appInfo = _appInfoMap[packageName];

    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        leading: appInfo?.icon != null
            ? ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: Image.memory(appInfo!.icon!, width: 48, height: 48),
              )
            : Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(color: AppTheme.primaryColor, borderRadius: BorderRadius.circular(8)),
                child: const Icon(Icons.android, color: AppTheme.textSecondary),
              ),
        title: Text(
          appName,
          style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600),
        ),
        subtitle: Row(
          children: [
            const Icon(Icons.access_time, size: 13, color: AppTheme.warningColor),
            const SizedBox(width: 4),
            Text('Hoje: $usage', style: const TextStyle(color: AppTheme.warningColor, fontSize: 12)),
          ],
        ),
        trailing: IconButton(
          icon: const Icon(Icons.remove_circle_outline, color: AppTheme.errorColor),
          onPressed: () => _showRemoveDialog(packageName, appName),
        ),
      ),
    );
  }

  void _showRemoveDialog(String packageName, String appName) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BlockerScreen(
          packageName: packageName,
          appName: appName,
          mode: BlockerMode.deactivateApp,
          onDeactivateConfirmed: () => _removeApp(packageName),
        ),
      ),
    );
  }
}
