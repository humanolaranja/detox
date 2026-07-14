import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:installed_apps/installed_apps.dart';
import 'package:installed_apps/app_info.dart';
import '../../core/constants/app_constants.dart';
import '../../core/constants/motivational_phrases.dart';
import '../../core/services/app_usage_service.dart';
import '../../core/services/storage_service.dart';
import '../../core/theme/app_theme.dart';

enum BlockerMode { openApp, deactivateApp }

/// Bloqueia qualquer operação de paste/colar no TextField.
/// O usuário só consegue digitar manualmente.
class _NoPasteFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    // Rejeita entradas que adicionem mais de 1 caractere de uma vez (paste)
    final added = newValue.text.length - oldValue.text.length;
    if (added > 1) return oldValue;
    return newValue;
  }
}

class BlockerScreen extends StatefulWidget {
  final String packageName;
  final String appName;
  final BlockerMode mode;
  final VoidCallback? onDeactivateConfirmed;

  const BlockerScreen({
    super.key,
    required this.packageName,
    required this.appName,
    this.mode = BlockerMode.openApp,
    this.onDeactivateConfirmed,
  });

  @override
  State<BlockerScreen> createState() => _BlockerScreenState();
}

class _BlockerScreenState extends State<BlockerScreen> with TickerProviderStateMixin {
  static const _channel = MethodChannel('com.example.detox/permissions');
  static const _blockerChannel = MethodChannel('com.example.detox/blocker');

  late Timer _timer;
  int _secondsRemaining = kCountdownSeconds;
  bool _canEnterPassword = false;
  bool _passwordError = false;
  String _usageText = '...';
  AppInfo? _appInfo;
  late String _motivationalPhrase;
  late String _currentPassword;
  final TextEditingController _passwordController = TextEditingController();
  late AnimationController _countdownAnimController;
  late AnimationController _fadeAnimController;
  late Animation<double> _fadeAnimation;

  bool get _isDeactivationMode => widget.mode == BlockerMode.deactivateApp;

  @override
  void initState() {
    super.initState();
    _motivationalPhrase = _getRandomPhrase();
    _currentPassword = _isDeactivationMode ? kDeactivationPassword : _getNextPassword();
    _loadUsage();
    _loadAppInfo();

    _countdownAnimController = AnimationController(
      vsync: this,
      duration: Duration(seconds: kCountdownSeconds),
    )..forward();

    _fadeAnimController = AnimationController(vsync: this, duration: const Duration(milliseconds: 800));
    _fadeAnimation = CurvedAnimation(parent: _fadeAnimController, curve: Curves.easeIn);
    _fadeAnimController.forward();

    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_secondsRemaining > 0) {
        setState(() => _secondsRemaining--);
      } else {
        timer.cancel();
        setState(() => _canEnterPassword = true);
      }
    });
  }

  String _getRandomPhrase() {
    final random = Random();
    return motivationalPhrases[random.nextInt(motivationalPhrases.length)];
  }

  String _getNextPassword() {
    final currentIndex = StorageService.instance?.getInt(kPasswordIndexKey) ?? 0;
    final nextIndex = (currentIndex + 1) % kConfirmationPasswords.length;
    StorageService.instance?.setInt(kPasswordIndexKey, nextIndex);
    return kConfirmationPasswords[currentIndex];
  }

  Future<void> _loadUsage() async {
    final usage = await AppUsageService.getInstance().getUsageToday(widget.packageName);
    if (mounted) {
      setState(() => _usageText = usage);
    }
  }

  Future<void> _loadAppInfo() async {
    if (widget.packageName.isEmpty) return;
    try {
      final info = await InstalledApps.getAppInfo(widget.packageName);
      if (mounted) setState(() => _appInfo = info);
    } catch (_) {}
  }

  Future<void> _confirmAccess() async {
    try {
      await _blockerChannel.invokeMethod('confirmAccess', {'packageName': widget.packageName});
    } catch (_) {
      try {
        await _channel.invokeMethod('launchApp', {'packageName': widget.packageName});
      } catch (_) {}
      if (mounted) Navigator.of(context).pop(true);
    }
  }

  void _validatePassword() {
    final input = _passwordController.text.trim();
    if (input == _currentPassword) {
      _passwordController.clear();
      if (_isDeactivationMode) {
        widget.onDeactivateConfirmed?.call();
        if (mounted) Navigator.of(context).pop();
      } else {
        _confirmAccess();
      }
    } else {
      setState(() => _passwordError = true);
      HapticFeedback.heavyImpact();
      Future.delayed(const Duration(seconds: 2), () {
        if (mounted) setState(() => _passwordError = false);
      });
    }
  }

  Future<void> _goBack() async {
    if (_isDeactivationMode) {
      if (mounted) Navigator.of(context).pop();
      return;
    }
    try {
      await _blockerChannel.invokeMethod('dismiss');
    } catch (_) {}
  }

  @override
  void dispose() {
    _timer.cancel();
    _countdownAnimController.dispose();
    _fadeAnimController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _goBack();
      },
      child: Scaffold(
        backgroundColor: AppTheme.backgroundColor,
        body: SafeArea(
          child: FadeTransition(
            opacity: _fadeAnimation,
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_appInfo?.icon != null)
                        ClipRRect(
                          borderRadius: BorderRadius.circular(12),
                          child: Image.memory(_appInfo!.icon!, width: 40, height: 40),
                        )
                      else
                        Container(
                          width: 40,
                          height: 40,
                          decoration: BoxDecoration(
                            color: AppTheme.surfaceColor,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Icon(Icons.android, color: AppTheme.textSecondary, size: 24),
                        ),
                      const SizedBox(width: 10),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                        decoration: BoxDecoration(
                          color: AppTheme.surfaceColor,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          _isDeactivationMode
                              ? 'Você está desativando ${widget.appName}'
                              : 'Você está abrindo ${widget.appName}',
                          style: const TextStyle(color: AppTheme.textSecondary, fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),

                  // Motivational phrase
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppTheme.surfaceColor,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.3), width: 1),
                    ),
                    child: Text(
                      '"$_motivationalPhrase"',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: AppTheme.textPrimary,
                        fontSize: 16,
                        fontStyle: FontStyle.italic,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Screen time
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.access_time, color: AppTheme.warningColor, size: 18),
                      const SizedBox(width: 6),
                      Text(
                        'Tempo de tela hoje: $_usageText',
                        style: const TextStyle(color: AppTheme.warningColor, fontSize: 14, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                  const SizedBox(height: 32),

                  // Countdown circle
                  AnimatedBuilder(
                    animation: _countdownAnimController,
                    builder: (context, child) {
                      return Stack(
                        alignment: Alignment.center,
                        children: [
                          SizedBox(
                            width: 110,
                            height: 110,
                            child: CircularProgressIndicator(
                              value: _canEnterPassword ? 1.0 : _countdownAnimController.value,
                              strokeWidth: 6,
                              backgroundColor: AppTheme.surfaceColor,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                _canEnterPassword ? AppTheme.accentColor : AppTheme.warningColor,
                              ),
                            ),
                          ),
                          Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!_canEnterPassword)
                                Text(
                                  '$_secondsRemaining',
                                  style: const TextStyle(
                                    color: AppTheme.textPrimary,
                                    fontSize: 36,
                                    fontWeight: FontWeight.bold,
                                  ),
                                )
                              else
                                const Icon(Icons.lock_open, color: AppTheme.accentColor, size: 36),
                              Text(
                                _canEnterPassword ? 'Liberado' : 'segundos',
                                style: const TextStyle(color: AppTheme.textSecondary, fontSize: 12),
                              ),
                            ],
                          ),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: 32),

                  // Password section
                  AnimatedOpacity(
                    opacity: _canEnterPassword ? 1.0 : 0.3,
                    duration: const Duration(milliseconds: 400),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _canEnterPassword
                              ? (_isDeactivationMode
                                    ? 'Digite a senha especial para desativar:'
                                    : 'Digite a senha para continuar:')
                              : 'Aguarde para digitar a senha...',
                          style: TextStyle(
                            color: _canEnterPassword ? AppTheme.textPrimary : AppTheme.textSecondary,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 8),

                        // Senha visível apenas no modo openApp
                        if (!_isDeactivationMode) ...[
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.accentColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.accentColor.withValues(alpha: 0.4), width: 1),
                            ),
                            child: Text(
                              _currentPassword,
                              style: const TextStyle(
                                color: AppTheme.accentColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ] else ...[
                          // No modo desativação, exibe a senha de sabotagem (não selecionável)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                            decoration: BoxDecoration(
                              color: AppTheme.errorColor.withValues(alpha: 0.1),
                              borderRadius: BorderRadius.circular(10),
                              border: Border.all(color: AppTheme.errorColor.withValues(alpha: 0.4), width: 1),
                            ),
                            child: Text(
                              _currentPassword,
                              style: const TextStyle(
                                color: AppTheme.errorColor,
                                fontSize: 13,
                                fontWeight: FontWeight.w600,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                        ],

                        // Input field
                        TextField(
                          controller: _passwordController,
                          enabled: _canEnterPassword,
                          obscureText: false,
                          autocorrect: false,
                          enableSuggestions: false,
                          keyboardType: TextInputType.visiblePassword,
                          style: const TextStyle(color: AppTheme.textPrimary),
                          // Bloqueia paste em ambos os modos — o usuário deve digitar manualmente
                          inputFormatters: [_NoPasteFormatter()],
                          contextMenuBuilder: (context, editableTextState) => const SizedBox.shrink(),
                          decoration: InputDecoration(
                            hintText: _isDeactivationMode
                                ? 'Digite a senha de sabotagem...'
                                : 'Digite a senha acima...',
                            hintStyle: const TextStyle(color: AppTheme.textSecondary, fontSize: 13),
                            errorText: _passwordError ? 'Senha incorreta. Tente novamente.' : null,
                          ),
                          onSubmitted: _canEnterPassword ? (_) => _validatePassword() : null,
                        ),
                        const SizedBox(height: 20),

                        // Botão secundário — ação de confirmação
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton(
                            onPressed: _canEnterPassword ? _validatePassword : null,
                            style: OutlinedButton.styleFrom(
                              side: BorderSide(
                                color: _canEnterPassword
                                    ? (_isDeactivationMode
                                          ? AppTheme.errorColor.withValues(alpha: 0.6)
                                          : AppTheme.accentColor.withValues(alpha: 0.6))
                                    : AppTheme.surfaceColor,
                              ),
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: Text(
                              _isDeactivationMode ? 'Desativar este app' : 'Conceder exceção',
                              style: TextStyle(
                                color: _canEnterPassword
                                    ? (_isDeactivationMode ? AppTheme.errorColor : AppTheme.accentColor)
                                    : AppTheme.textSecondary,
                                fontSize: 15,
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),

                        // Botão primário — cancelar
                        SizedBox(
                          width: double.infinity,
                          child: ElevatedButton(
                            onPressed: _goBack,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppTheme.accentColor,
                              padding: const EdgeInsets.symmetric(vertical: 14),
                            ),
                            child: const Text(
                              'Deixa pra lá',
                              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
