import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/contact.dart';
import 'auth_service.dart';
import 'contact_repository.dart';

class RestRepository implements ContactRepository {
  RestRepository({
    required this.authService,
    http.Client? client,
  }) : _client = client ?? http.Client();

  final AuthService authService;
  final http.Client _client;

  Future<http.Response> _send(Future<http.Response> Function() requestFn) async {
    if (!authService.isAuthenticated) {
      throw const ApiException(
        'Connectez-vous pour accéder à vos contacts',
        statusCode: 401,
      );
    }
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

  @override
  Future<List<Contact>> getAll({String query = ''}) async {
    final Map<String, String>? queryParams = query.trim().isEmpty
        ? null
        : <String, String>{'q': query.trim()};
    final http.Response response = await _send(
      () => _client.get(
        authService.buildUri('/contacts', queryParams),
        headers: authService.authHeaders(),
      ),
    );
    final List<dynamic> list =
        authService.decodeResponse(response) as List<dynamic>;
    return list
        .map((dynamic item) => Contact.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  @override
  Future<Contact> create(Contact contact) async {
    final http.Response response = await _send(
      () => _client.post(
        authService.buildUri('/contacts'),
        headers: authService.authHeaders(),
        body: jsonEncode(contact.toJson()),
      ),
    );
    return Contact.fromJson(
      authService.decodeResponse(response) as Map<String, dynamic>,
    );
  }

  @override
  Future<Contact> update(Contact contact) async {
    if (contact.id == null) {
      throw const ApiException('Le contact ne possède pas d’identifiant');
    }
    final http.Response response = await _send(
      () => _client.put(
        authService.buildUri('/contacts/${contact.id}'),
        headers: authService.authHeaders(),
        body: jsonEncode(contact.toJson()),
      ),
    );
    return Contact.fromJson(
      authService.decodeResponse(response) as Map<String, dynamic>,
    );
  }

  @override
  Future<void> delete(int id) async {
    final http.Response response = await _send(
      () => _client.delete(
        authService.buildUri('/contacts/$id'),
        headers: authService.authHeaders(),
      ),
    );
    authService.decodeResponse(response);
  }
}
