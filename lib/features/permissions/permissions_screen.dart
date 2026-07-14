import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:permission_handler/permission_handler.dart';
import '../../core/constants/app_constants.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

class PermissionsScreen extends StatefulWidget {
  final bool isOnboarding;
  const PermissionsScreen({super.key, this.isOnboarding = false});

  @override
  State<PermissionsScreen> createState() => _PermissionsScreenState();
}

class _PermissionsScreenState extends State<PermissionsScreen> with WidgetsBindingObserver {
  static const _channel = MethodChannel('com.example.detox/permissions');

  bool _hasAccessibility = false;
  bool _hasUsageStats = false;
  bool _hasBatteryOptimization = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _checkPermissions();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Auto-refresh when the user returns from system settings
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      _checkPermissions();
    }
  }

  Future<void> _checkPermissions() async {
    setState(() => _loading = true);
    bool accessibility = false;
    bool usageStats = false;
    bool battery = false;

    try {
      accessibility = await _channel.invokeMethod('isAccessibilityEnabled') ?? false;
    } catch (_) {}

    try {
      usageStats = await _channel.invokeMethod('isUsageStatsEnabled') ?? false;
    } catch (_) {}

    try {
      battery = await _channel.invokeMethod('isBatteryOptimizationIgnored') ?? false;
    } catch (_) {}

    if (mounted) {
      setState(() {
        _hasAccessibility = accessibility;
        _hasUsageStats = usageStats;
        _hasBatteryOptimization = battery;
        _loading = false;
      });
    }
  }

  Future<void> _openAccessibilitySettings() async {
    try {
      await _channel.invokeMethod('openAccessibilitySettings');
    } catch (_) {
      await openAppSettings();
    }
    // WidgetsBindingObserver will auto-refresh on resume
  }

  Future<void> _openAppSystemSettings() async {
    await openAppSettings();
  }

  Future<void> _openUsageStatsSettings() async {
    try {
      await _channel.invokeMethod('openUsageStatsSettings');
    } catch (_) {}
  }

  Future<void> _requestBatteryOptimization() async {
    try {
      await _channel.invokeMethod('requestIgnoreBatteryOptimization');
    } catch (_) {}
  }

  bool get _allGranted => _hasAccessibility && _hasUsageStats && _hasBatteryOptimization;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppTheme.backgroundColor,
      appBar: widget.isOnboarding
          ? AppBar(
              title: const Text('Configurar Detox'),
              backgroundColor: AppTheme.backgroundColor,
              automaticallyImplyLeading: false,
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppTheme.textPrimary),
                  onPressed: _checkPermissions,
                  tooltip: 'Verificar novamente',
                ),
              ],
            )
          : AppBar(
              title: const Text('Permissões'),
              backgroundColor: AppTheme.backgroundColor,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back, color: AppTheme.textPrimary),
                onPressed: () => Navigator.pop(context),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.refresh, color: AppTheme.textPrimary),
                  onPressed: _checkPermissions,
                  tooltip: 'Verificar novamente',
                ),
              ],
            ),
      body: _loading
          ? const Center(child: CircularProgressIndicator(color: AppTheme.accentColor))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (widget.isOnboarding) ...[
                    // Onboarding welcome header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(16)),
                      child: Column(
                        children: [
                          Image.asset(
                            'assets/logo.png',
                            height: 64,
                            errorBuilder: (context, error, stackTrace) =>
                                const Icon(Icons.spa, color: AppTheme.accentColor, size: 64),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Bem-vindo ao Detox!',
                            style: TextStyle(color: AppTheme.textPrimary, fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          const Text(
                            'Para funcionar corretamente, o Detox precisa de algumas permissões. '
                            'Siga os passos abaixo para configurar tudo.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppTheme.textSecondary, fontSize: 14, height: 1.5),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 24),
                  ],

                  // Status banner
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: _allGranted
                          ? AppTheme.accentColor.withValues(alpha: 0.15)
                          : AppTheme.warningColor.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: _allGranted ? AppTheme.accentColor : AppTheme.warningColor, width: 1),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          _allGranted ? Icons.check_circle : Icons.warning_amber_rounded,
                          color: _allGranted ? AppTheme.accentColor : AppTheme.warningColor,
                          size: 28,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            _allGranted
                                ? 'Tudo pronto! O Detox está funcionando corretamente.'
                                : 'Algumas permissões são necessárias para o bloqueio funcionar.',
                            style: TextStyle(
                              color: _allGranted ? AppTheme.accentColor : AppTheme.warningColor,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 28),

                  const Text(
                    'PERMISSÕES NECESSÁRIAS',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 16),

                  _PermissionCard(
                    icon: Icons.accessibility_new,
                    title: 'Serviço de Acessibilidade',
                    description:
                        'Permite detectar qual aplicativo está em uso e exibir a tela de bloqueio quando necessário.\n\n'
                        'ⓘ Se aparecer "Controlada por configurações restritas": primeiro abra as configurações do app (botão abaixo), toque nos 3 pontos (⋮) e selecione "Permitir configurações restritas". Depois volte e ative a Acessibilidade.',
                    isGranted: _hasAccessibility,
                    onTap: _hasAccessibility ? null : _openAccessibilitySettings,
                    buttonLabel: 'Ativar Acessibilidade',
                    extraButton: _hasAccessibility
                        ? null
                        : _ExtraButton(
                            label: 'Abrir configurações do app',
                            icon: Icons.settings,
                            onTap: _openAppSystemSettings,
                          ),
                  ),
                  const SizedBox(height: 12),

                  // Usage Stats
                  _PermissionCard(
                    icon: Icons.bar_chart,
                    title: 'Acesso ao Uso de Apps',
                    description: 'Permite visualizar quanto tempo você passou em cada aplicativo hoje.',
                    isGranted: _hasUsageStats,
                    onTap: _hasUsageStats ? null : _openUsageStatsSettings,
                    buttonLabel: 'Permitir Uso de Apps',
                  ),
                  const SizedBox(height: 12),

                  // Battery optimization
                  _PermissionCard(
                    icon: Icons.battery_charging_full,
                    title: 'Ignorar Otimização de Bateria',
                    description: 'Impede que o Android encerre o serviço de monitoramento para economizar bateria.',
                    isGranted: _hasBatteryOptimization,
                    onTap: _hasBatteryOptimization ? null : _requestBatteryOptimization,
                    buttonLabel: 'Configurar Bateria',
                  ),

                  const SizedBox(height: 32),

                  const Text(
                    'POR QUE ESSAS PERMISSÕES?',
                    style: TextStyle(
                      color: AppTheme.textSecondary,
                      fontSize: 12,
                      letterSpacing: 1.5,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(color: AppTheme.surfaceColor, borderRadius: BorderRadius.circular(12)),
                    child: const Text(
                      'O Detox funciona monitorando qual app está em primeiro plano. '
                      'Diferente de outros bloqueadores, não precisamos ser seu launcher padrão — '
                      'rodamos em segundo plano de forma discreta. '
                      'Seus dados nunca saem do dispositivo.',
                      style: TextStyle(color: AppTheme.textSecondary, height: 1.6, fontSize: 14),
                    ),
                  ),

                  const SizedBox(height: 24),

                  if (_allGranted) ...[
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: () {
                          if (widget.isOnboarding) {
                            StorageService.instance?.setBool(kOnboardingDoneKey, true);
                            Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                          } else {
                            Navigator.pop(context);
                          }
                        },
                        icon: Icon(widget.isOnboarding ? Icons.check : Icons.arrow_back),
                        label: Text(widget.isOnboarding ? 'Começar o Detox!' : 'Voltar ao início'),
                      ),
                    ),
                  ] else if (widget.isOnboarding) ...[
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () {
                          StorageService.instance?.setBool(kOnboardingDoneKey, true);
                          Navigator.of(context).pushNamedAndRemoveUntil('/', (route) => false);
                        },
                        child: const Text('Configurar depois', style: TextStyle(color: AppTheme.textSecondary)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }
}

class _ExtraButton {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _ExtraButton({required this.label, required this.icon, required this.onTap});
}

class _PermissionCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;
  final bool isGranted;
  final VoidCallback? onTap;
  final String buttonLabel;
  final _ExtraButton? extraButton;

  const _PermissionCard({
    required this.icon,
    required this.title,
    required this.description,
    required this.isGranted,
    required this.onTap,
    required this.buttonLabel,
    this.extraButton,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppTheme.surfaceColor,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: isGranted ? AppTheme.accentColor.withValues(alpha: 0.5) : AppTheme.surfaceColor,
          width: 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, color: isGranted ? AppTheme.accentColor : AppTheme.textSecondary, size: 22),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(color: AppTheme.textPrimary, fontWeight: FontWeight.w600, fontSize: 15),
                ),
              ),
              Icon(
                isGranted ? Icons.check_circle : Icons.radio_button_unchecked,
                color: isGranted ? AppTheme.accentColor : AppTheme.textSecondary,
                size: 22,
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(description, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13, height: 1.4)),
          if (!isGranted) ...[
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton(
                onPressed: onTap,
                style: OutlinedButton.styleFrom(
                  side: const BorderSide(color: AppTheme.accentColor),
                  padding: const EdgeInsets.symmetric(vertical: 10),
                ),
                child: Text(buttonLabel, style: const TextStyle(color: AppTheme.accentColor)),
              ),
            ),
            if (extraButton != null) ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: TextButton.icon(
                  onPressed: extraButton!.onTap,
                  icon: Icon(extraButton!.icon, size: 16, color: AppTheme.textSecondary),
                  label: Text(extraButton!.label, style: const TextStyle(color: AppTheme.textSecondary, fontSize: 13)),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
