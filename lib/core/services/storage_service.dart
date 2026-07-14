import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';
import '../constants/app_constants.dart';

class StorageService {
  static StorageService? _instance;
  static SharedPreferences? _prefs;

  StorageService._();

  static StorageService? get instance => _instance;

  static Future<StorageService> getInstance() async {
    _instance ??= StorageService._();
    _prefs ??= await SharedPreferences.getInstance();
    return _instance!;
  }

  // Blocked Apps
  Future<List<Map<String, String>>> getBlockedApps() async {
    final String? json = _prefs?.getString(kBlockedAppsKey);
    if (json == null) return [];
    final List<dynamic> decoded = jsonDecode(json);
    return decoded.map((e) => Map<String, String>.from(e)).toList();
  }

  Future<void> saveBlockedApps(List<Map<String, String>> apps) async {
    await _prefs?.setString(kBlockedAppsKey, jsonEncode(apps));
  }

  Future<void> addBlockedApp(Map<String, String> app) async {
    final apps = await getBlockedApps();
    if (!apps.any((a) => a['packageName'] == app['packageName'])) {
      apps.add(app);
      await saveBlockedApps(apps);
    }
  }

  Future<void> removeBlockedApp(String packageName) async {
    final apps = await getBlockedApps();
    apps.removeWhere((a) => a['packageName'] == packageName);
    await saveBlockedApps(apps);
  }

  Future<bool> isAppBlocked(String packageName) async {
    final apps = await getBlockedApps();
    return apps.any((a) => a['packageName'] == packageName);
  }

  // Permissions flag
  Future<bool> arePermissionsGranted() async {
    return _prefs?.getBool(kPermissionsGrantedKey) ?? false;
  }

  Future<void> setPermissionsGranted(bool value) async {
    await _prefs?.setBool(kPermissionsGrantedKey, value);
  }

  // Generic bool accessors
  bool? getBool(String key) => _prefs?.getBool(key);

  Future<void> setBool(String key, bool value) async {
    await _prefs?.setBool(key, value);
  }

  // Generic int accessors
  int? getInt(String key) => _prefs?.getInt(key);

  Future<void> setInt(String key, int value) async {
    await _prefs?.setInt(key, value);
  }
}
