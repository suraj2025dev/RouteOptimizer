import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

/// The signed-in driver's profile as the server describes it.
class Profile {
  const Profile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.countryCode,
    required this.themeMode,
    required this.emailConfirmed,
  });

  final String id;
  final String email;
  final String displayName;
  final String countryCode;
  final String themeMode;
  final bool emailConfirmed;

  factory Profile.fromJson(Map<String, dynamic> j) => Profile(
        id: j['id'] as String,
        email: j['email'] as String,
        displayName: (j['displayName'] ?? '') as String,
        countryCode: (j['countryCode'] ?? 'NP') as String,
        themeMode: (j['themeMode'] ?? 'auto') as String,
        emailConfirmed: (j['emailConfirmed'] ?? false) as bool,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'displayName': displayName,
        'countryCode': countryCode,
        'themeMode': themeMode,
        'emailConfirmed': emailConfirmed,
      };
}

/// Keeps the refresh token and profile in the phone's secure storage (Android Keystore). The short-lived access
/// token stays in memory only.
class TokenStore {
  TokenStore([FlutterSecureStorage? storage]) : _storage = storage ?? const FlutterSecureStorage();

  final FlutterSecureStorage _storage;
  String? accessToken;
  String? refreshToken;
  Profile? profile;

  /// Who was signed in last. Kept after [clear], because the phone's database may still hold that driver's changes
  /// that were never uploaded, and only that driver may have them back.
  String? lastDriverId;

  Future<void> load() async {
    lastDriverId = await _storage.read(key: 'last_driver');
    refreshToken = await _storage.read(key: 'refresh_token');
    final p = await _storage.read(key: 'profile');
    profile = p == null ? null : Profile.fromJson(jsonDecode(p) as Map<String, dynamic>);
  }

  /// Saves the answer of register, login or refresh.
  Future<void> saveSession(Map<String, dynamic> auth) async {
    accessToken = auth['accessToken'] as String;
    refreshToken = auth['refreshToken'] as String;
    profile = Profile.fromJson(auth['profile'] as Map<String, dynamic>);
    await _storage.write(key: 'refresh_token', value: refreshToken);
    await _storage.write(key: 'profile', value: jsonEncode(profile!.toJson()));
  }

  Future<void> saveProfile(Profile p) async {
    profile = p;
    await _storage.write(key: 'profile', value: jsonEncode(p.toJson()));
  }

  Future<void> clear() async {
    lastDriverId = profile?.id ?? lastDriverId;
    accessToken = null;
    refreshToken = null;
    profile = null;
    await _storage.write(key: 'last_driver', value: lastDriverId);
    await _storage.delete(key: 'refresh_token');
    await _storage.delete(key: 'profile');
  }
}
