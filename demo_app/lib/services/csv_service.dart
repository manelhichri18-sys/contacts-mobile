import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/contact.dart';

class CsvService {
  /// Exports [contacts] to a CSV file and returns the saved file path.
  /// On mobile it saves to the app's documents directory.
  /// On desktop it shows a save dialog.
  static Future<String?> exportContacts(List<Contact> contacts) async {
    final List<List<dynamic>> rows = <List<dynamic>>[
      <dynamic>['id', 'name', 'email', 'phone', 'company', 'notes', 'is_favorite'],
      ...contacts.map((Contact c) => <dynamic>[
        c.id ?? '',
        c.name,
        c.email,
        c.phone,
        c.company,
        c.notes,
        c.isFavorite ? '1' : '0',
      ]),
    ];

    final String csvContent = const ListToCsvConverter().convert(rows);

    // Let user pick save location (desktop/web) or save to docs dir (mobile)
    if (!kIsWeb && (Platform.isWindows || Platform.isMacOS || Platform.isLinux)) {
      final String? outputPath = await FilePicker.platform.saveFile(
        dialogTitle: 'Exporter les contacts',
        fileName: 'contacts_export.csv',
        type: FileType.custom,
        allowedExtensions: <String>['csv'],
      );
      if (outputPath == null) return null;
      await File(outputPath).writeAsString(csvContent, encoding: utf8);
      return outputPath;
    } else {
      final Directory dir = await getApplicationDocumentsDirectory();
      final File file = File('${dir.path}/contacts_export.csv');
      await file.writeAsString(csvContent, encoding: utf8);
      return file.path;
    }
  }

  /// Opens a file picker, reads a CSV file, and returns a list of [Contact]s.
  static Future<List<Contact>?> importContacts() async {
    final FilePickerResult? result = await FilePicker.platform.pickFiles(
      dialogTitle: 'Importer des contacts (CSV)',
      type: FileType.custom,
      allowedExtensions: <String>['csv'],
      withData: true,
    );
    if (result == null || result.files.single.bytes == null) return null;

    final String content = utf8.decode(result.files.single.bytes!);
    final List<List<dynamic>> rows = const CsvToListConverter(eol: '\n').convert(content);

    if (rows.isEmpty) return <Contact>[];

    // Skip header row if present
    final List<List<dynamic>> dataRows =
        rows.first.isNotEmpty && rows.first[0].toString().toLowerCase() == 'id'
            ? rows.skip(1).toList()
            : rows;

    return dataRows.map((List<dynamic> row) {
      return Contact(
        name: row.length > 1 ? row[1].toString() : '',
        email: row.length > 2 ? row[2].toString() : '',
        phone: row.length > 3 ? row[3].toString() : '',
        company: row.length > 4 ? row[4].toString() : '',
        notes: row.length > 5 ? row[5].toString() : '',
        isFavorite: row.length > 6 && row[6].toString() == '1',
      );
    }).where((Contact c) => c.name.isNotEmpty && c.email.isNotEmpty).toList();
  }
}
