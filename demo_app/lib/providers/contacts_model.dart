import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/contact.dart';
import '../services/auth_service.dart';
import '../services/contact_repository.dart';

enum DataSourceMode { rest, sqlite }

/// How the contact list is sorted.
enum SortOrder { dateDesc, nameAsc, nameDesc, dateAsc }

class ContactsModel extends ChangeNotifier {
  ContactsModel({
    required this.authService,
    required this.restRepository,
    required this.sqliteRepository,
    DataSourceMode initialMode = DataSourceMode.rest,
    Locale initialLocale = const Locale('fr'),
  }) : _mode = initialMode,
       _locale = initialLocale;

  static const String _localePrefsKey = 'app_locale_code';
  static const String _modePrefsKey = 'app_data_source_mode';

  final AuthService authService;
  final ContactRepository restRepository;
  final ContactRepository sqliteRepository;

  final List<Contact> _contacts = <Contact>[];
  DataSourceMode _mode;
  Locale _locale;
  String _searchQuery = '';
  bool _favoritesOnly = false;
  bool _isLoading = false;
  bool _isOfflineFallback = false;
  String? _errorMessage;
  SortOrder _sortOrder = SortOrder.dateDesc;

  DataSourceMode get mode => _mode;
  Locale get locale => _locale;
  String get searchQuery => _searchQuery;
  bool get favoritesOnly => _favoritesOnly;
  bool get isLoading => _isLoading;
  bool get isOfflineFallback => _isOfflineFallback;
  String? get errorMessage => _errorMessage;
  bool get isAuthenticated => authService.isAuthenticated;
  AuthUser? get currentUser => authService.currentUser;
  int get totalCount => _contacts.length;
  SortOrder get sortOrder => _sortOrder;

  ContactRepository get activeRepository =>
      _mode == DataSourceMode.rest ? restRepository : sqliteRepository;

  List<Contact> get contacts {
    final String q = _searchQuery.trim().toLowerCase();
    final List<Contact> filtered = _contacts.where((Contact contact) {
      if (_favoritesOnly && !contact.isFavorite) {
        return false;
      }
      if (q.isEmpty) {
        return true;
      }
      return <String>[
        contact.name,
        contact.email,
        contact.phone,
        contact.company,
      ].any((String value) => value.toLowerCase().contains(q));
    }).toList();

    filtered.sort((Contact a, Contact b) {
      // Favorites always first
      if (a.isFavorite != b.isFavorite) {
        return a.isFavorite ? -1 : 1;
      }
      switch (_sortOrder) {
        case SortOrder.nameAsc:
          return a.name.toLowerCase().compareTo(b.name.toLowerCase());
        case SortOrder.nameDesc:
          return b.name.toLowerCase().compareTo(a.name.toLowerCase());
        case SortOrder.dateAsc:
          final DateTime aT = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final DateTime bT = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return aT.compareTo(bT);
        case SortOrder.dateDesc:
          final DateTime aTime = a.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          final DateTime bTime = b.updatedAt ?? DateTime.fromMillisecondsSinceEpoch(0);
          return bTime.compareTo(aTime);
      }
    });
    return filtered;
  }

  Contact? findById(int id) {
    for (final Contact contact in _contacts) {
      if (contact.id == id) {
        return contact;
      }
    }
    return null;
  }

  Future<void> restorePreferences() async {
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final String? savedLocale = prefs.getString(_localePrefsKey);
      if (savedLocale == 'fr' || savedLocale == 'ar') {
        _locale = Locale(savedLocale!);
      }
      final String? savedMode = prefs.getString(_modePrefsKey);
      if (savedMode == DataSourceMode.sqlite.name) {
        _mode = DataSourceMode.sqlite;
      } else if (savedMode == DataSourceMode.rest.name) {
        _mode = DataSourceMode.rest;
      }
      await authService.restoreSession();
      notifyListeners();
    } catch (_) {
      // Safe fallback when SharedPreferences is unavailable in tests.
    }
  }

  Future<void> setLocale(Locale locale) async {
    if (_locale == locale) {
      return;
    }
    _locale = locale;
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_localePrefsKey, locale.languageCode);
    } catch (_) {
      // Ignore persistence errors in tests.
    }
  }

  Future<void> toggleLocale() {
    return setLocale(
      _locale.languageCode == 'fr' ? const Locale('ar') : const Locale('fr'),
    );
  }

  Future<void> setMode(DataSourceMode mode, {bool reload = true}) async {
    _mode = mode;
    _errorMessage = null;
    notifyListeners();
    try {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      await prefs.setString(_modePrefsKey, mode.name);
    } catch (_) {
      // Ignore persistence errors in tests.
    }
    if (reload) {
      await loadContacts();
    }
  }

  void setSearchQuery(String query) {
    if (_searchQuery == query) {
      return;
    }
    _searchQuery = query;
    notifyListeners();
  }

  void setFavoritesOnly(bool value) {
    if (_favoritesOnly == value) {
      return;
    }
    _favoritesOnly = value;
    notifyListeners();
  }

  void setSortOrder(SortOrder order) {
    if (_sortOrder == order) return;
    _sortOrder = order;
    notifyListeners();
  }

  Future<AuthUser> login({
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final AuthUser user = await authService.login(
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    _mode = DataSourceMode.rest;
    _errorMessage = null;
    notifyListeners();
    await loadContacts();
    return user;
  }

  Future<AuthUser> signup({
    required String name,
    required String email,
    required String password,
    bool rememberMe = true,
  }) async {
    final AuthUser user = await authService.signup(
      name: name,
      email: email,
      password: password,
      rememberMe: rememberMe,
    );
    _mode = DataSourceMode.rest;
    _errorMessage = null;
    notifyListeners();
    await loadContacts();
    return user;
  }

  Future<void> logout() async {
    await authService.logout();
    if (_mode == DataSourceMode.rest) {
      _contacts.clear();
    }
    _errorMessage = null;
    notifyListeners();
  }

  Future<void> loadContacts() async {
    if (_mode == DataSourceMode.rest && !authService.isAuthenticated) {
      _contacts.clear();
      _isLoading = false;
      _isOfflineFallback = false;
      _errorMessage = 'AUTH_REQUIRED';
      notifyListeners();
      return;
    }

    _isLoading = true;
    _isOfflineFallback = false;
    _errorMessage = null;
    notifyListeners();

    try {
      final List<Contact> items = await activeRepository.getAll();
      _contacts
        ..clear()
        ..addAll(items);
      _isLoading = false;
      _isOfflineFallback = false;
      _errorMessage = null;
      notifyListeners();
    } on ApiException catch (error) {
      if (error.statusCode == 401) {
        await authService.logout();
        _contacts.clear();
        _isLoading = false;
        _isOfflineFallback = false;
        _errorMessage = 'AUTH_REQUIRED';
        notifyListeners();
        return;
      }
      if (_mode == DataSourceMode.rest && error.statusCode == null) {
        try {
          final List<Contact> localItems = await sqliteRepository.getAll();
          _contacts
            ..clear()
            ..addAll(localItems);
          _isLoading = false;
          _isOfflineFallback = true;
          _errorMessage = null;
          notifyListeners();
          return;
        } catch (_) {
          // Fall through to error state if local SQLite also fails.
        }
      }
      _isLoading = false;
      _isOfflineFallback = false;
      _errorMessage = error.message;
      notifyListeners();
    } catch (_) {
      _isLoading = false;
      _isOfflineFallback = false;
      _errorMessage = 'Impossible de charger les contacts';
      notifyListeners();
    }
  }

  /// Returns true if another contact already uses [email] (case-insensitive).
  bool hasDuplicateEmail(String email, {int? excludeId}) {
    final String normalized = email.trim().toLowerCase();
    if (normalized.isEmpty) {
      return false;
    }
    return _contacts.any(
      (Contact c) =>
          c.id != excludeId && c.email.trim().toLowerCase() == normalized,
    );
  }

  Future<void> _handleApiException(ApiException error) async {
    if (error.statusCode == 401) {
      await authService.logout();
      _contacts.clear();
      _errorMessage = 'AUTH_REQUIRED';
      notifyListeners();
    }
  }

  Future<Contact> addContact(Contact contact) async {
    try {
      final Contact created = await activeRepository.create(contact);
      _contacts.insert(0, created);
      _errorMessage = null;
      notifyListeners();
      return created;
    } on ApiException catch (error) {
      await _handleApiException(error);
      rethrow;
    }
  }

  Future<Contact> updateContact(Contact contact) async {
    try {
      final Contact updated = await activeRepository.update(contact);
      final int index = _contacts.indexWhere((Contact c) => c.id == updated.id);
      if (index != -1) {
        _contacts[index] = updated;
      }
      _errorMessage = null;
      notifyListeners();
      return updated;
    } on ApiException catch (error) {
      await _handleApiException(error);
      rethrow;
    }
  }

  Future<void> toggleFavorite(Contact contact) async {
    await updateContact(contact.copyWith(isFavorite: !contact.isFavorite));
  }

  Future<void> deleteContact(int id) async {
    try {
      await activeRepository.delete(id);
      _contacts.removeWhere((Contact c) => c.id == id);
      notifyListeners();
    } on ApiException catch (error) {
      await _handleApiException(error);
      rethrow;
    }
  }

  /// Synchronizes contacts between local SQLite and the FastAPI server.
  /// Returns the number of newly synced contacts.
  Future<int> syncWithServer() async {
    if (!authService.isAuthenticated) {
      _errorMessage = 'AUTH_REQUIRED';
      notifyListeners();
      throw const ApiException('AUTH_REQUIRED', statusCode: 401);
    }

    int syncedCount = 0;
    try {
      final List<Contact> remoteContacts = await restRepository.getAll();
      final List<Contact> localContacts = await sqliteRepository.getAll();

      final Set<String> remoteEmails = remoteContacts
          .map((Contact c) => c.email.trim().toLowerCase())
          .toSet();
      final Set<String> localEmails = localContacts
          .map((Contact c) => c.email.trim().toLowerCase())
          .toSet();

      for (final Contact local in localContacts) {
        if (!remoteEmails.contains(local.email.trim().toLowerCase())) {
          await restRepository.create(local.copyWith(id: null));
          syncedCount++;
        }
      }

      for (final Contact remote in remoteContacts) {
        if (!localEmails.contains(remote.email.trim().toLowerCase())) {
          await sqliteRepository.create(remote.copyWith(id: null));
          syncedCount++;
        }
      }

      _isOfflineFallback = false;
      await loadContacts();
      return syncedCount;
    } on ApiException catch (error) {
      await _handleApiException(error);
      rethrow;
    }
  }

  /// Import a list of contacts in batch (used by CSV import), skipping duplicates.
  Future<int> addContactsBatch(List<Contact> contacts) async {
    int imported = 0;
    for (final Contact c in contacts) {
      if (hasDuplicateEmail(c.email)) {
        continue;
      }
      final Contact created = await activeRepository.create(c);
      _contacts.insert(0, created);
      imported++;
    }
    _errorMessage = null;
    notifyListeners();
    return imported;
  }
}
