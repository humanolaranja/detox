import 'package:app_usage/app_usage.dart';

class AppUsageService {
  static AppUsageService? _instance;

  AppUsageService._();

  static AppUsageService getInstance() {
    _instance ??= AppUsageService._();
    return _instance!;
  }

  /// Retorna o tempo de uso de um app específico hoje (formatado)
  Future<String> getUsageToday(String packageName) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final List<AppUsageInfo> infos = await AppUsage().getAppUsage(startOfDay, now);
      final matches = infos.where((i) => i.packageName == packageName);
      if (matches.isEmpty) return 'menos de 1min';
      return _formatDuration(matches.first.usage);
    } catch (e) {
      return 'N/D';
    }
  }

  /// Retorna a duração bruta de um app hoje
  Future<Duration> getUsageDurationToday(String packageName) async {
    try {
      final now = DateTime.now();
      final startOfDay = DateTime(now.year, now.month, now.day);
      final List<AppUsageInfo> infos = await AppUsage().getAppUsage(startOfDay, now);
      final matches = infos.where((i) => i.packageName == packageName);
      if (matches.isEmpty) return Duration.zero;
      return matches.first.usage;
    } catch (e) {
      return Duration.zero;
    }
  }

  String _formatDuration(Duration duration) {
    final hours = duration.inHours;
    final minutes = duration.inMinutes.remainder(60);
    if (hours > 0) {
      return '${hours}h ${minutes}min';
    } else if (minutes > 0) {
      return '${minutes}min';
    } else {
      return 'menos de 1min';
    }
  }
}
