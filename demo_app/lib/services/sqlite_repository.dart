import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/contact.dart';
import 'contact_repository.dart';

class SqliteRepository implements ContactRepository {
  SqliteRepository({
    Future<Database> Function()? openDatabaseFn,
    this.databaseName = 'contacts_local.db',
    // ignore: prefer_initializing_formals
  }) : _openDatabaseFn = openDatabaseFn;

  static const String tableContacts = 'contacts';

  final Future<Database> Function()? _openDatabaseFn;
  final String databaseName;
  Database? _database;

  Future<Database> get _db async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    if (_openDatabaseFn != null) {
      _database = await _openDatabaseFn();
      return _database!;
    }
    final String dbDir = await getDatabasesPath();
    final String path = p.join(dbDir, databaseName);
    _database = await openDatabase(
      path,
      version: 1,
      onCreate: (Database db, int version) async {
        await createSchema(db);
      },
    );
    return _database!;
  }

  static Future<void> createSchema(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS $tableContacts (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        email TEXT NOT NULL,
        phone TEXT NOT NULL DEFAULT '',
        company TEXT NOT NULL DEFAULT '',
        notes TEXT NOT NULL DEFAULT '',
        is_favorite INTEGER NOT NULL DEFAULT 0,
        updated_at TEXT NOT NULL
      )
    ''');
  }

  @override
  Future<List<Contact>> getAll({String query = ''}) async {
    final Database db = await _db;
    final String trimmed = query.trim().toLowerCase();
    final List<Map<String, Object?>> rows;
    if (trimmed.isEmpty) {
      rows = await db.query(
        tableContacts,
        orderBy: 'is_favorite DESC, updated_at DESC, id DESC',
      );
    } else {
      final String pattern = '%$trimmed%';
      rows = await db.query(
        tableContacts,
        where:
            'LOWER(name) LIKE ? OR LOWER(email) LIKE ? OR LOWER(phone) LIKE ? OR LOWER(company) LIKE ?',
        whereArgs: <Object?>[pattern, pattern, pattern, pattern],
        orderBy: 'is_favorite DESC, updated_at DESC, id DESC',
      );
    }
    return rows.map(Contact.fromMap).toList();
  }

  @override
  Future<Contact> create(Contact contact) async {
    final Database db = await _db;
    final Contact toSave = contact.copyWith(
      updatedAt: DateTime.now().toUtc(),
    );
    final Map<String, Object?> values = toSave.toMap()..remove('id');
    final int id = await db.insert(tableContacts, values);
    return toSave.copyWith(id: id);
  }

  @override
  Future<Contact> update(Contact contact) async {
    if (contact.id == null) {
      throw StateError('Contact id is required for update');
    }
    final Database db = await _db;
    final Contact toSave = contact.copyWith(
      updatedAt: DateTime.now().toUtc(),
    );
    await db.update(
      tableContacts,
      toSave.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: <Object?>[contact.id],
    );
    return toSave;
  }

  @override
  Future<void> delete(int id) async {
    final Database db = await _db;
    await db.delete(
      tableContacts,
      where: 'id = ?',
      whereArgs: <Object?>[id],
    );
  }

  Future<void> close() async {
    if (_database != null && _database!.isOpen) {
      await _database!.close();
      _database = null;
    }
  }
}
