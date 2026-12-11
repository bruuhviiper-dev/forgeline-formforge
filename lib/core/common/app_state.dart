import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppState extends ChangeNotifier {
  static const _keyOnboarding = 'onboarding_done';
  static const _keyTheme      = 'theme_mode';
  static const _keyFillCount  = 'fill_count_today';
  static const _keyFillDate   = 'fill_date';
  static const _keyIsPro      = 'is_pro';

  bool      _onboardingDone = false;
  ThemeMode _themeMode      = ThemeMode.system;
  bool      _isPro          = false;
  int       _fillsToday     = 0;

  static const int freeFillsPerDay = 3;

  bool      get onboardingDone => _onboardingDone;
  ThemeMode get themeMode      => _themeMode;
  bool      get isPro          => _isPro;
  int       get fillsToday     => _fillsToday;
  bool      get canFill        => _isPro || _fillsToday < freeFillsPerDay;
  int       get fillsLeft      => _isPro ? 999 : (freeFillsPerDay - _fillsToday).clamp(0, freeFillsPerDay);

  Future<void> init() async {
    final p = await SharedPreferences.getInstance();
    _onboardingDone = p.getBool(_keyOnboarding) ?? false;
    _isPro          = p.getBool(_keyIsPro) ?? false;
    _themeMode      = ThemeMode.values[p.getInt(_keyTheme) ?? 0];
    _resetDailyCountIfNeeded(p);
    notifyListeners();
  }

  void _resetDailyCountIfNeeded(SharedPreferences p) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    final saved = p.getString(_keyFillDate) ?? '';
    if (saved != today) {
      _fillsToday = 0;
      p.setString(_keyFillDate, today);
      p.setInt(_keyFillCount, 0);
    } else {
      _fillsToday = p.getInt(_keyFillCount) ?? 0;
    }
  }

  Future<void> recordFill() async {
    _fillsToday++;
    final p = await SharedPreferences.getInstance();
    p.setInt(_keyFillCount, _fillsToday);
    notifyListeners();
  }

  Future<void> setOnboardingDone() async {
    _onboardingDone = true;
    final p = await SharedPreferences.getInstance();
    p.setBool(_keyOnboarding, true);
    notifyListeners();
  }

  Future<void> setThemeMode(ThemeMode mode) async {
    _themeMode = mode;
    final p = await SharedPreferences.getInstance();
    p.setInt(_keyTheme, mode.index);
    notifyListeners();
  }

  Future<void> grantPro({bool value = true}) async {
    _isPro = value;
    final p = await SharedPreferences.getInstance();
    p.setBool(_keyIsPro, value);
    notifyListeners();
  }
}
