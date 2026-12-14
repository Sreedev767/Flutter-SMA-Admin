import 'package:equatable/equatable.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsState extends Equatable {
  final bool pauseNotifications;
  final bool biometricLogin;
  final bool soundEnabled;
  final bool locationAccess;
  final bool ussdEnabled;
  final String themeModeName;
  final String language;

  const SettingsState({
    required this.pauseNotifications,
    required this.biometricLogin,
    required this.soundEnabled,
    required this.locationAccess,
    required this.ussdEnabled,
    required this.themeModeName,
    required this.language,
  });

  factory SettingsState.initial() {
    return const SettingsState(
      pauseNotifications: false,
      biometricLogin: false,
      soundEnabled: true,
      locationAccess: false,
      ussdEnabled: false,
      themeModeName: 'Light',
      language: 'English',
    );
  }

  ThemeMode get themeMode {
    switch (themeModeName) {
      case 'Light':
        return ThemeMode.light;
      case 'Dark':
        return ThemeMode.dark;
      default:
        return ThemeMode.system;
    }
  }

  SettingsState copyWith({
    bool? pauseNotifications,
    bool? biometricLogin,
    bool? soundEnabled,
    bool? locationAccess,
    bool? ussdEnabled,
    String? themeModeName,
    String? language,
  }) {
    return SettingsState(
      pauseNotifications: pauseNotifications ?? this.pauseNotifications,
      biometricLogin: biometricLogin ?? this.biometricLogin,
      soundEnabled: soundEnabled ?? this.soundEnabled,
      locationAccess: locationAccess ?? this.locationAccess,
      ussdEnabled: ussdEnabled ?? this.ussdEnabled,
      themeModeName: themeModeName ?? this.themeModeName,
      language: language ?? this.language,
    );
  }

  @override
  List<Object?> get props => [
    pauseNotifications,
    biometricLogin,
    soundEnabled,
    locationAccess,
    ussdEnabled,
    themeModeName,
    language,
  ];
}

class SettingsNotifier extends StateNotifier<SettingsState> {
  static const _kPauseNotifications = 'settings_pause_notifications';
  static const _kSoundEnabled = 'settings_sound_enabled';
  static const _kLocationAccess = 'settings_location_access';
  static const _kUssdEnabled = 'settings_ussd_enabled';
  static const _kThemeModeName = 'settings_theme_mode_name';
  static const _kLanguage = 'settings_language';

  SettingsNotifier() : super(SettingsState.initial()) {
    _hydrate();
  }

  Future<void> _hydrate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!mounted) return;
    state = state.copyWith(
      pauseNotifications:
          prefs.getBool(_kPauseNotifications) ?? state.pauseNotifications,
      soundEnabled: prefs.getBool(_kSoundEnabled) ?? state.soundEnabled,
      locationAccess: prefs.getBool(_kLocationAccess) ?? state.locationAccess,
      ussdEnabled: prefs.getBool(_kUssdEnabled) ?? state.ussdEnabled,
      themeModeName: prefs.getString(_kThemeModeName) ?? state.themeModeName,
      language: prefs.getString(_kLanguage) ?? state.language,
    );
  }

  Future<void> togglePauseNotifications(bool value) async {
    state = state.copyWith(pauseNotifications: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kPauseNotifications, value);
  }

  void toggleBiometric(bool value) {
    state = state.copyWith(biometricLogin: value);
  }

  Future<void> toggleSound(bool value) async {
    state = state.copyWith(soundEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kSoundEnabled, value);
  }

  Future<void> toggleLocationAccess(bool value) async {
    state = state.copyWith(locationAccess: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kLocationAccess, value);
  }

  Future<void> toggleUssd(bool value) async {
    state = state.copyWith(ussdEnabled: value);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kUssdEnabled, value);
  }

  Future<void> setThemeMode(String themeName) async {
    state = state.copyWith(themeModeName: themeName);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kThemeModeName, themeName);
  }

  Future<void> setLanguage(String language) async {
    state = state.copyWith(language: language);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kLanguage, language);
  }
}

final settingsNotifierProvider =
    StateNotifierProvider<SettingsNotifier, SettingsState>((ref) {
      return SettingsNotifier();
    });
