import 'dart:convert';

import 'package:demo_app/l10n/app_localizations.dart';
import 'package:demo_app/models/contact.dart';
import 'package:demo_app/providers/contacts_model.dart';
import 'package:demo_app/screens/home_screen.dart';
import 'package:demo_app/screens/login_screen.dart';
import 'package:demo_app/services/auth_service.dart';
import 'package:demo_app/services/contact_repository.dart';
import 'package:demo_app/services/rest_repository.dart';
import 'package:demo_app/theme/app_theme.dart';
import 'package:demo_app/widgets/contact_card.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:provider/provider.dart';

class _FakeLocalRepository implements ContactRepository {
  final List<Contact> _items = <Contact>[
    Contact(
      id: 1,
      name: 'Dr. Nadia',
      email: 'nadia@lab.org',
      phone: '+33600000000',
      company: 'CNRS',
      updatedAt: DateTime.utc(2026, 11, 29),
    ),
  ];
  int _nextId = 2;

  @override
  Future<List<Contact>> getAll({String query = ''}) async =>
      List<Contact>.from(_items);

  @override
  Future<Contact> create(Contact contact) async {
    final Contact created = contact.copyWith(
      id: _nextId++,
      updatedAt: DateTime.now().toUtc(),
    );
    _items.add(created);
    return created;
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

Widget _buildLocalizedApp({
  required ContactsModel model,
  required Widget home,
}) {
  return ChangeNotifierProvider<ContactsModel>.value(
    value: model,
    child: Consumer<ContactsModel>(
      builder: (BuildContext context, ContactsModel m, Widget? _) {
        return MaterialApp(
          locale: m.locale,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          theme: AppTheme.lightTheme,
          home: home,
          routes: <String, WidgetBuilder>{
            '/login': (BuildContext context) => const LoginScreen(),
            '/home': (BuildContext context) => const HomeScreen(),
          },
        );
      },
    ),
  );
}

ContactsModel _createModel({
  String? token,
  DataSourceMode mode = DataSourceMode.sqlite,
}) {
  final MockClient client = MockClient(
    (http.Request req) async => http.Response(jsonEncode(<Object>[]), 200),
  );
  final AuthService auth = AuthService(
    client: client,
    baseUrl: 'http://127.0.0.1:8000',
    token: token,
  );
  return ContactsModel(
    authService: auth,
    restRepository: RestRepository(authService: auth, client: client),
    sqliteRepository: _FakeLocalRepository(),
    initialMode: mode,
  );
}

void main() {
  testWidgets('LoginScreen supports FR-AR language switching and validation', (
    WidgetTester tester,
  ) async {
    final ContactsModel model = _createModel(mode: DataSourceMode.rest);
    await tester.pumpWidget(
      _buildLocalizedApp(model: model, home: const LoginScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Bon retour !'), findsOneWidget);
    expect(find.text('Continuer hors ligne'), findsOneWidget);

    await tester.tap(find.text('Se connecter'));
    await tester.pump();
    expect(find.text('Veuillez remplir tous les champs'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.language));
    await tester.pumpAndSettle();
    expect(find.text('مرحباً بعودتك!'), findsOneWidget);
  });

  testWidgets('ContactCard displays info, call/sms actions, and handles favorite tap', (
    WidgetTester tester,
  ) async {
    bool toggled = false;
    final ContactsModel model = _createModel();
    await tester.pumpWidget(
      _buildLocalizedApp(
        model: model,
        home: Scaffold(
          body: ContactCard(
            contact: const Contact(
              id: 1,
              name: 'Amine Kaci',
              email: 'amine@univ.dz',
              phone: '+213555000111',
              company: 'USTHB',
              isFavorite: false,
            ),
            onTap: () {},
            onToggleFavorite: () => toggled = true,
            onEdit: () {},
            onDelete: () {},
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('AK'), findsOneWidget);
    expect(find.text('Amine Kaci'), findsOneWidget);
    expect(find.text('USTHB'), findsOneWidget);
    expect(find.byIcon(Icons.call_outlined), findsOneWidget);
    expect(find.byIcon(Icons.sms_outlined), findsOneWidget);

    await tester.tap(find.byIcon(Icons.star_border));
    expect(toggled, isTrue);
  });

  testWidgets('HomeScreen lists, adds, opens detail, and deletes contacts', (
    WidgetTester tester,
  ) async {
    final ContactsModel model = _createModel(mode: DataSourceMode.sqlite);
    await tester.pumpWidget(
      _buildLocalizedApp(model: model, home: const HomeScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Dr. Nadia'), findsOneWidget);
    expect(find.text('1 contact'), findsOneWidget);

    // Search miss & reset
    await tester.enterText(find.byType(TextField), 'introuvable');
    await tester.pump();
    expect(find.text('Aucun résultat'), findsOneWidget);

    await tester.enterText(find.byType(TextField), '');
    await tester.pump();

    // Open AddContactScreen and verify validation
    await tester.tap(find.text('Ajouter un contact'));
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Créer'));
    await tester.tap(find.text('Créer'));
    await tester.pump();
    expect(find.text('Champ obligatoire'), findsNWidgets(2));

    await tester.ensureVisible(find.widgetWithText(TextFormField, 'Nom complet'));
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom complet'),
      'Prof. Karim',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'karim@univ.edu',
    );
    await tester.ensureVisible(find.text('Créer'));
    await tester.tap(find.text('Créer'));
    await tester.pumpAndSettle();

    expect(find.text('Prof. Karim'), findsOneWidget);
    expect(find.text('2 contacts'), findsOneWidget);

    // Open ContactDetailScreen and delete Prof. Karim
    await tester.tap(find.text('Prof. Karim'));
    await tester.pumpAndSettle();
    expect(find.text('Détails du contact'), findsOneWidget);

    await tester.tap(find.text('Supprimer'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Supprimer').last);
    await tester.pumpAndSettle();

    expect(find.text('Prof. Karim'), findsNothing);
    expect(find.text('1 contact'), findsOneWidget);
  });

  testWidgets('HomeScreen exposes sort, CSV menu, and AddContactScreen flags duplicates', (
    WidgetTester tester,
  ) async {
    final ContactsModel model = _createModel(mode: DataSourceMode.sqlite);
    await tester.pumpWidget(
      _buildLocalizedApp(model: model, home: const HomeScreen()),
    );
    await tester.pumpAndSettle();

    // Open sort menu
    await tester.tap(find.byIcon(Icons.sort));
    await tester.pumpAndSettle();
    expect(find.text('Nom (A-Z)'), findsOneWidget);
    await tester.tap(find.text('Nom (A-Z)'));
    await tester.pumpAndSettle();
    expect(model.sortOrder, SortOrder.nameAsc);

    // Open CSV menu
    await tester.tap(find.byIcon(Icons.more_vert).first);
    await tester.pumpAndSettle();
    expect(find.text('Exporter en CSV'), findsOneWidget);
    expect(find.text('Importer un CSV'), findsOneWidget);
    await tester.tapAt(const Offset(10, 10));
    await tester.pumpAndSettle();

    // Try adding duplicate email ('nadia@lab.org')
    await tester.tap(find.text('Ajouter un contact'));
    await tester.pumpAndSettle();
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Nom complet'),
      'Nadia Duplicate',
    );
    await tester.enterText(
      find.widgetWithText(TextFormField, 'Email'),
      'NADIA@lab.org',
    );
    await tester.ensureVisible(find.text('Créer'));
    await tester.tap(find.text('Créer'));
    await tester.pump();
    expect(find.text('Un contact avec cet email existe déjà'), findsOneWidget);
  });
}
