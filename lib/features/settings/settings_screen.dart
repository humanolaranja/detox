import 'package:flutter/material.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  List<AppInfo> _installedApps = [];
  List<Map<String, String>> _blockedApps = [];
  bool _loading = true;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _loading = true);
    final storage = await StorageService.getInstance();
    final blocked = await storage.getBlockedApps();

    final apps = await InstalledApps.getInstalledApps(
      excludeSystemApps: false,
      excludeNonLaunchableApps: true,
      withIcon: true,
    );

    apps.sort((a, b) => a.name.compareTo(b.name));

    if (mounted) {
      setState(() {
        _installedApps = apps;
        _blockedApps = blocked;
        _loading = false;
      });
    }
  }

  bool _isBlocked(String packageName) {
    return _blockedApps.any((a) => a['packageName'] == packageName);
  }

  Future<void> _toggleApp(AppInfo app) async {
    final storage = await StorageService.getInstance();
    if (_isBlocked(app.packageName)) {
      await storage.removeBlockedApp(app.packageName);
    } else {
      await storage.addBlockedApp({'packageName': app.packageName, 'appName': app.name});
    }
    final updated = await storage.getBlockedApps();
    if (mounted) {
      setState(() => _blockedApps = updated);
    }
  }

  List<AppInfo> get _filteredApps {
    if (_searchQuery.isEmpty) return _installedApps;
    return _installedApps.where((a) => a.name.toLowerCase().contains(_searchQuery.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: AppBar(
        title: const Text('Gerenciar Apps'),
        backgroundColor: AppTheme.backgroundColor,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentColor))
          : Column(
              children: [
                // Search bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: TextField(
                    onChanged: (v) => setState(() => _searchQuery = v),
                    style: const TextStyle(color: AppTheme.textPrimary),
                    decoration: InputDecoration(
                      hintText: 'Buscar aplicativo...',
                      prefixIcon: const Icon(Icons.search, color: AppTheme.textSecondary),
                      filled: true,
                      fillColor: AppTheme.surfaceColor,
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12), borderSide: BorderSide.none),
                    ),
                  ),
                ),

                // Blocked count banner
                if (_blockedApps.isNotEmpty)
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 16),
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: AppTheme.accentColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.4)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.check_circle, color: AppTheme.accentColor, size: 18),
                        const SizedBox(width: 8),
                        Text(
                          '${_blockedApps.length} app(s) monitorado(s)',
                          style: const TextStyle(color: AppTheme.accentColor, fontWeight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 8),

                // App list
                Expanded(
                  child: ListView.builder(
                    itemCount: _filteredApps.length,
                    itemBuilder: (context, index) {
                      final app = _filteredApps[index];
                      final blocked = _isBlocked(app.packageName);
                      return ListTile(
                        leading: app.icon != null
                            ? ClipRRect(
                                borderRadius: BorderRadius.circular(8),
                                child: Image.memory(app.icon!, width: 44, height: 44),
                              )
                            : Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: AppTheme.primaryColor,
                                  borderRadius: BorderRadius.circular(8),
                                ),
                                child: const Icon(Icons.android, color: AppTheme.textSecondary),
                              ),
                        title: Text(
                          app.name,
                          style: TextStyle(
                            color: blocked ? AppTheme.textPrimary : AppTheme.textSecondary,
                            fontWeight: blocked ? FontWeight.w600 : FontWeight.normal,
                          ),
                        ),
                        subtitle: Text(
                          app.packageName,
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 11),
                          overflow: TextOverflow.ellipsis,
                        ),
                        trailing: Switch(
                          value: blocked,
                          onChanged: (_) => _toggleApp(app),
                          activeThumbColor: AppTheme.accentColor,
                        ),
                        onTap: () => _toggleApp(app),
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
