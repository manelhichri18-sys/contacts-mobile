import 'dart:convert';

import 'package:flutter/foundation.dart'
    show TargetPlatform, defaultTargetPlatform, kIsWeb;
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthUser {
  const AuthUser({
    required this.id,
    required this.name,
    required this.email,
  });

  final int id;
  final String name;
  final String email;

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: json['id'] as int,
      name: json['name'] as String? ?? '',
      email: json['email'] as String? ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'name': name,
      'email': email,
    };
  }
}

class ApiException implements Exception {
  const ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}

class AuthService {
  AuthService({
    http.Client? client,
    String? baseUrl,
    String? token,
    AuthUser? currentUser,
  }) : _client = client ?? http.Client(),
       baseUrl = baseUrl ?? defaultBaseUrl(),
       // ignore: prefer_initializing_formals
       _token = token,
       // ignore: prefer_initializing_formals
       _currentUser = currentUser;

  static const String _tokenPrefsKey = 'jwt_auth_token';
  static const String _userPrefsKey = 'jwt_auth_user';

  final http.Client _client;
  final String baseUrl;
  String? _token;
  AuthUser? _currentUser;

  static String defaultBaseUrl() {
    const String envUrl = String.fromEnvironment('API_BASE_URL');
    if (envUrl.isNotEmpty) {
      return envUrl;
    }
    if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
      return 'http://10.0.2.2:8000';
    }
    return 'http://127.0.0.1:8000';
  }

  String? get token => _token;
  AuthUser? get currentUser => _currentUser;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty;

  Map<String, String> authHeaders() {
    return <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (_token != null) 'Authorization': 'Bearer $_token',
    };
  }

  Uri buildUri(String path, [Map<String, String>? queryParameters]) {
    final Uri parsed = Uri.parse('$baseUrl$path');
    if (queryParameters == null || queryParameters.isEmpty) {
      return parsed;
    }
    return parsed.replace(queryParameters: queryParameters);
  }

  Future<void> restoreSession() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final String? savedToken = prefs.getString(_tokenPrefsKey);
    final String? savedUserJson = prefs.getString(_userPrefsKey);
    if (savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
      if (savedUserJson != null) {
        _currentUser = AuthUser.fromJson(
          jsonDecode(savedUserJson) as Map<String, dynamic>,
        );
      }
    }
  }

  Future<void> _persistSession({bool remember = true}) async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (remember && _token != null && _currentUser != null) {
        await prefs.setString(_tokenPrefsKey, _token!);
        await prefs.setString(_userPrefsKey, jsonEncode(_currentUser!.toJson()));
      } else {
        await prefs.remove(_tokenPrefsKey);
        await prefs.remove(_userPrefsKey);
      }
    } catch (_) {
      // Ignore persistence errors in tests or restricted environments.
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() requestFn) async {
    try {
      return await requestFn();
    } on ApiException {
      rethrow;
    } catch (_) {
      throw const ApiException(
        'Connexion impossible. Vérifiez votre réseau et réessayez.',
      );
    }
  }

  dynamic decodeResponse(http.Response response) {
    final String body = utf8.decode(response.bodyBytes);
    final dynamic decoded = body.isEmpty ? null : jsonDecode(body);

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    String message = 'Une erreur est survenue. Veuillez réessayer.';
    if (decoded is Map<String, dynamic>) {
      final dynamic detail = decoded['detail'];
      if (detail is String && detail.isNotEmpty) {
        message = detail;
      } else if (detail is List && detail.isNotEmpty) {
        message = 'Données invalides';
      }
    }
    throw ApiException(message, statusCode: response.statusCode);
  }

  Future<AuthUser> signup({
    required String name,
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final http.Response response = await _send(
      () => _client.post(
        buildUri('/auth/signup'),
        headers: authHeaders(),
        body: jsonEncode(<String, String>{
          'name': name,
          'email': email,
          'password': password,
        }),
      ),
    );
    final Map<String, dynamic> data =
        decodeResponse(response) as Map<String, dynamic>;
    _token = data['token'] as String;
    _currentUser = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _persistSession(remember: rememberMe);
    return _currentUser!;
  }

  Future<AuthUser> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final http.Response response = await _send(
      () => _client.post(
        buildUri('/auth/login'),
        headers: authHeaders(),
        body: jsonEncode(<String, String>{
          'email': email,
          'password': password,
        }),
      ),
    );
    final Map<String, dynamic> data =
        decodeResponse(response) as Map<String, dynamic>;
    _token = data['token'] as String;
    _currentUser = AuthUser.fromJson(data['user'] as Map<String, dynamic>);
    await _persistSession(remember: rememberMe);
    return _currentUser!;
  }

  Future<void> logout() async {
    try {
      if (isAuthenticated) {
        await _client.post(
          buildUri('/auth/logout'),
          headers: authHeaders(),
        );
      }
    } catch (_) {
      // Clear local JWT state even if server is unreachable.
    } finally {
      _token = null;
      _currentUser = null;
      await _persistSession(remember: false);
    }
  }
}
