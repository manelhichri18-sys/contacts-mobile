import 'dart:convert';
import 'dart:ui';

import 'package:demo_app/models/contact.dart';
import 'package:demo_app/providers/contacts_model.dart';
import 'package:demo_app/services/auth_service.dart';
import 'package:demo_app/services/contact_repository.dart';
import 'package:demo_app/services/rest_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class InMemoryContactRepository implements ContactRepository {
  InMemoryContactRepository([List<Contact>? seed])
    : _items = List<Contact>.from(seed ?? <Contact>[]);

  final List<Contact> _items;
  int _nextId = 100;

  @override
  Future<List<Contact>> getAll({String query = ''}) async {
    return List<Contact>.from(_items);
  }

  @override
  Future<Contact> create(Contact contact) async {
    final Contact saved = contact.copyWith(
      id: _nextId++,
      updatedAt: DateTime.now().toUtc(),
    );
    _items.add(saved);
    return saved;
  }

  @override
  Future<Contact> update(Contact contact) async {
    final int idx = _items.indexWhere((Contact c) => c.id == contact.id);
    if (idx != -1) {
      _items[idx] = contact;
    }
    return contact;
  }

  @override
  Future<void> delete(int id) async {
    _items.removeWhere((Contact c) => c.id == id);
  }
}

void main() {
  group('Contact model', () {
    test('serializes to/from JSON and SQLite Map accurately', () {
      final DateTime now = DateTime.utc(2026, 11, 29, 10, 30);
      final Contact original = Contact(
        id: 7,
        name: 'Nadia Benali',
        email: 'nadia@lab.org',
        phone: '+33612345678',
        company: 'CNRS',
        notes: 'Chercheuse',
        isFavorite: true,
        updatedAt: now,
      );

      expect(original.initials, 'NB');
      expect(Contact.fromJson(original.toJson()), original);
      expect(Contact.fromMap(original.toMap()), original);
    });

    test('computes initials for single or empty name', () {
      expect(
        const Contact(name: 'Karim', email: 'k@x.com').initials,
        'K',
      );
      expect(
        const Contact(name: '   ', email: 'k@x.com').initials,
        '?',
      );
    });
  });

  group('ContactsModel + Repositories', () {
    test('switches between REST and SQLite modes, filters, and updates', () async {
      final MockClient mockHttp = MockClient((http.Request req) async {
        if (req.method == 'GET' && req.url.path == '/contacts') {
          expect(req.headers['Authorization'], 'Bearer jwt-123');
          return http.Response(
            jsonEncode(<Map<String, Object?>>[
              <String, Object?>{
                'id': 1,
                'name': 'Alice Martin',
                'email': 'alice@lab.fr',
                'phone': '0600000001',
                'company': 'INRIA',
                'notes': '',
                'is_favorite': false,
                'updated_at': '2026-11-29T00:00:00Z',
              },
            ]),
            200,
          );
        }
        return http.Response('{"detail":"Not found"}', 404);
      });

      final AuthService auth = AuthService(
        client: mockHttp,
        baseUrl: 'http://127.0.0.1:8000',
        token: 'jwt-123',
        currentUser: const AuthUser(
          id: 1,
          name: 'User',
          email: 'user@lab.fr',
        ),
      );
      final InMemoryContactRepository sqliteRepo = InMemoryContactRepository(
        <Contact>[
          const Contact(
            id: 2,
            name: 'Youssef Local',
            email: 'youssef@local.dz',
            isFavorite: true,
          ),
        ],
      );

      final ContactsModel model = ContactsModel(
        authService: auth,
        restRepository: RestRepository(authService: auth, client: mockHttp),
        sqliteRepository: sqliteRepo,
      );

      await model.loadContacts();
      expect(model.totalCount, 1);
      expect(model.contacts.first.name, 'Alice Martin');

      await model.setMode(DataSourceMode.sqlite);
      expect(model.totalCount, 1);
      expect(model.contacts.first.name, 'Youssef Local');

      await model.addContact(
        const Contact(name: 'Salma', email: 'salma@local.dz'),
      );
      expect(model.totalCount, 2);

      model.setFavoritesOnly(true);
      expect(model.contacts.length, 1);
      expect(model.contacts.first.name, 'Youssef Local');

      model.setFavoritesOnly(false);
      model.setSearchQuery('salma');
      expect(model.contacts.length, 1);
      expect(model.contacts.first.name, 'Salma');

      await model.toggleLocale();
      expect(model.locale, const Locale('ar'));
    });

    test('sorts by name and date, detects duplicates, and skips duplicate batch', () async {
      final InMemoryContactRepository sqliteRepo = InMemoryContactRepository(<Contact>[
        Contact(
          id: 1,
          name: 'Zayd',
          email: 'zayd@lab.org',
          updatedAt: DateTime.utc(2026, 11, 20),
        ),
        Contact(
          id: 2,
          name: 'Amine',
          email: 'amine@lab.org',
          updatedAt: DateTime.utc(2026, 11, 25),
        ),
      ]);
      final MockClient mockHttp = MockClient(
        (http.Request req) async => http.Response('[]', 200),
      );
      final AuthService auth = AuthService(client: mockHttp);
      final ContactsModel model = ContactsModel(
        authService: auth,
        restRepository: RestRepository(authService: auth, client: mockHttp),
        sqliteRepository: sqliteRepo,
        initialMode: DataSourceMode.sqlite,
      );

      await model.loadContacts();

      model.setSortOrder(SortOrder.nameAsc);
      expect(model.contacts.map((Contact c) => c.name).toList(), <String>['Amine', 'Zayd']);

      model.setSortOrder(SortOrder.nameDesc);
      expect(model.contacts.map((Contact c) => c.name).toList(), <String>['Zayd', 'Amine']);

      model.setSortOrder(SortOrder.dateAsc);
      expect(model.contacts.map((Contact c) => c.name).toList(), <String>['Zayd', 'Amine']);

      expect(model.hasDuplicateEmail('AMINE@lab.org'), isTrue);
      expect(model.hasDuplicateEmail('amine@lab.org', excludeId: 2), isFalse);

      final int imported = await model.addContactsBatch(<Contact>[
        const Contact(name: 'Amine Dup', email: 'amine@lab.org'),
        const Contact(name: 'Nora', email: 'nora@lab.org'),
      ]);
      expect(imported, 1);
      expect(model.totalCount, 3);
    });

    test('handles 401 by logging out and handles network offline fallback + sync', () async {
      bool serverReachable = false;
      bool return401 = false;
      final List<Map<String, Object?>> remoteStore = <Map<String, Object?>>[
        <String, Object?>{
          'id': 10,
          'name': 'Remote User',
          'email': 'remote@api.dz',
          'phone': '',
          'company': '',
          'notes': '',
          'is_favorite': false,
          'updated_at': '2026-11-29T00:00:00Z',
        },
      ];

      final MockClient mockHttp = MockClient((http.Request req) async {
        if (return401) {
          return http.Response('{"detail":"Token expiré"}', 401);
        }
        if (!serverReachable) {
          throw Exception('Network unreachable');
        }
        if (req.method == 'GET' && req.url.path == '/contacts') {
          return http.Response(jsonEncode(remoteStore), 200);
        }
        if (req.method == 'POST' && req.url.path == '/contacts') {
          final Map<String, dynamic> body =
              jsonDecode(req.body) as Map<String, dynamic>;
          final Map<String, Object?> created = <String, Object?>{
            'id': 11,
            'name': body['name'],
            'email': body['email'],
            'phone': body['phone'] ?? '',
            'company': body['company'] ?? '',
            'notes': body['notes'] ?? '',
            'is_favorite': body['is_favorite'] ?? false,
            'updated_at': '2026-11-29T01:00:00Z',
          };
          remoteStore.add(created);
          return http.Response(jsonEncode(created), 201);
        }
        return http.Response('{"detail":"Not found"}', 404);
      });

      final AuthService auth = AuthService(
        client: mockHttp,
        token: 'jwt-valid',
        currentUser: const AuthUser(id: 1, name: 'U', email: 'u@x.com'),
      );
      final InMemoryContactRepository sqliteRepo = InMemoryContactRepository(<Contact>[
        const Contact(id: 1, name: 'Local Offline', email: 'local@offline.dz'),
      ]);
      final ContactsModel model = ContactsModel(
        authService: auth,
        restRepository: RestRepository(authService: auth, client: mockHttp),
        sqliteRepository: sqliteRepo,
      );

      // Network unreachable -> falls back to SQLite local copy
      await model.loadContacts();
      expect(model.isOfflineFallback, isTrue);
      expect(model.totalCount, 1);
      expect(model.contacts.first.name, 'Local Offline');

      // Network returns -> syncWithServer reconciles both ways
      serverReachable = true;
      final int synced = await model.syncWithServer();
      expect(synced, 2);
      expect(model.isOfflineFallback, isFalse);
      expect(model.totalCount, 2);

      // 401 -> logs out cleanly and sets AUTH_REQUIRED
      return401 = true;
      await model.loadContacts();
      expect(model.isAuthenticated, isFalse);
      expect(model.errorMessage, 'AUTH_REQUIRED');
    });
  });
}
