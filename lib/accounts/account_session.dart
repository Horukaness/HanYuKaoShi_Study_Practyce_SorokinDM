import 'package:crypto/crypto.dart';

import 'dart:convert';

import 'api_client.dart';

class AccountProfile {
  const AccountProfile({
    required this.id,
    required this.email,
    required this.displayName,
    required this.role,
  });

  final String id;
  final String email;
  final String displayName;
  final String role;

  factory AccountProfile.fromJson(Map<String, dynamic> json) {
    final id = json['id'] as String;
    if (!RegExp(
      r'^[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{4}-[0-9a-fA-F]{12}$',
    ).hasMatch(id)) {
      throw const FormatException('Неверный идентификатор пользователя');
    }
    return AccountProfile(
      id: id.toLowerCase(),
      email: json['email'] as String,
      displayName: json['displayName'] as String,
      role: json['role'] as String,
    );
  }

  Map<String, dynamic> toJson() => {
    'id': id,
    'email': email,
    'displayName': displayName,
    'role': role,
  };
}

class SessionTokens {
  const SessionTokens({
    required this.accessToken,
    required this.refreshToken,
    required this.accessExpiresAt,
    required this.refreshExpiresAt,
  });

  final String accessToken;
  final String refreshToken;
  final DateTime accessExpiresAt;
  final DateTime refreshExpiresAt;

  factory SessionTokens.fromJson(Map<String, dynamic> json) {
    final access = json['accessToken'] as String;
    final refresh = json['refreshToken'] as String;
    if (!RegExp(r'^[A-Za-z0-9_-]{43}$').hasMatch(access) ||
        !RegExp(r'^[A-Za-z0-9_-]{64}$').hasMatch(refresh)) {
      throw const FormatException('Неверный формат сеанса');
    }
    return SessionTokens(
      accessToken: access,
      refreshToken: refresh,
      accessExpiresAt: DateTime.parse(json['accessExpiresAt'] as String)
          .toUtc(),
      refreshExpiresAt: DateTime.parse(json['refreshExpiresAt'] as String)
          .toUtc(),
    );
  }

  Map<String, dynamic> toJson() => {
    'accessToken': accessToken,
    'refreshToken': refreshToken,
    'accessExpiresAt': accessExpiresAt.toIso8601String(),
    'refreshExpiresAt': refreshExpiresAt.toIso8601String(),
  };
}

class AccountSession {
  const AccountSession({
    required this.server,
    required this.profile,
    required this.tokens,
  });

  final Uri server;
  final AccountProfile profile;
  final SessionTokens? tokens;

  String get storageKey =>
      'hanyu_${sha256.convert(utf8.encode(server.toString()))}_${profile.id}';

  factory AccountSession.fromJson(Map<String, dynamic> json) => AccountSession(
    server: parseServerAddress(json['server'] as String),
    profile: AccountProfile.fromJson(json['profile'] as Map<String, dynamic>),
    tokens: json['tokens'] == null
        ? null
        : SessionTokens.fromJson(json['tokens'] as Map<String, dynamic>),
  );

  Map<String, dynamic> toJson() => {
    'server': server.toString(),
    'profile': profile.toJson(),
    'tokens': tokens?.toJson(),
  };
}
