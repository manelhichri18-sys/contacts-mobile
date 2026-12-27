import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'l10n/app_localizations.dart';
import 'providers/contacts_model.dart';
import 'screens/add_contact_screen.dart';
import 'screens/home_screen.dart';
import 'screens/login_screen.dart';
import 'services/auth_service.dart';
import 'services/rest_repository.dart';
import 'services/sqlite_repository.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final AuthService authService = AuthService();
  final ContactsModel contactsModel = ContactsModel(
    authService: authService,
    restRepository: RestRepository(authService: authService),
    sqliteRepository: SqliteRepository(),
  );
  await contactsModel.restorePreferences();
  runApp(ContactsApp(contactsModel: contactsModel));
}

class ContactsApp extends StatelessWidget {
  const ContactsApp({super.key, required this.contactsModel});

  final ContactsModel contactsModel;

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<ContactsModel>.value(
      value: contactsModel,
      child: Consumer<ContactsModel>(
        builder: (BuildContext context, ContactsModel model, Widget? child) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            onGenerateTitle: (BuildContext context) =>
                AppLocalizations.of(context)?.appTitle ?? 'Mon répertoire',
            locale: model.locale,
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            scrollBehavior: MaterialScrollBehavior().copyWith(
              dragDevices: <PointerDeviceKind>{
                ...MaterialScrollBehavior().dragDevices,
                PointerDeviceKind.mouse,
              },
            ),
            theme: AppTheme.lightTheme,
            home: model.isAuthenticated || model.mode == DataSourceMode.sqlite
                ? const HomeScreen()
                : const LoginScreen(),
            routes: <String, WidgetBuilder>{
              '/login': (BuildContext context) => const LoginScreen(),
              '/home': (BuildContext context) => const HomeScreen(),
              '/add': (BuildContext context) => const AddContactScreen(),
            },
          );
        },
      ),
    );
  }
}
