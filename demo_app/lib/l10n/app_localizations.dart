import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('fr'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Mon répertoire'**
  String get appTitle;

  /// No description provided for @welcomeBack.
  ///
  /// In fr, this message translates to:
  /// **'Bon retour !'**
  String get welcomeBack;

  /// No description provided for @loginSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour synchroniser vos contacts'**
  String get loginSubtitle;

  /// No description provided for @createAccountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get createAccountTitle;

  /// No description provided for @signupSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Inscrivez-vous pour commencer'**
  String get signupSubtitle;

  /// No description provided for @fullNameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Nom complet'**
  String get fullNameLabel;

  /// No description provided for @emailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @passwordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mot de passe'**
  String get passwordLabel;

  /// No description provided for @confirmPasswordLabel.
  ///
  /// In fr, this message translates to:
  /// **'Confirmer le mot de passe'**
  String get confirmPasswordLabel;

  /// No description provided for @rememberMe.
  ///
  /// In fr, this message translates to:
  /// **'Se souvenir de moi'**
  String get rememberMe;

  /// No description provided for @loginButton.
  ///
  /// In fr, this message translates to:
  /// **'Se connecter'**
  String get loginButton;

  /// No description provided for @signupButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer un compte'**
  String get signupButton;

  /// No description provided for @noAccountPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore de compte ?'**
  String get noAccountPrompt;

  /// No description provided for @hasAccountPrompt.
  ///
  /// In fr, this message translates to:
  /// **'Vous avez déjà un compte ?'**
  String get hasAccountPrompt;

  /// No description provided for @fillAllFieldsError.
  ///
  /// In fr, this message translates to:
  /// **'Veuillez remplir tous les champs'**
  String get fillAllFieldsError;

  /// No description provided for @invalidEmailError.
  ///
  /// In fr, this message translates to:
  /// **'Adresse email invalide'**
  String get invalidEmailError;

  /// No description provided for @shortPasswordError.
  ///
  /// In fr, this message translates to:
  /// **'Le mot de passe doit contenir au moins 6 caractères'**
  String get shortPasswordError;

  /// No description provided for @passwordMismatchError.
  ///
  /// In fr, this message translates to:
  /// **'Les mots de passe ne correspondent pas'**
  String get passwordMismatchError;

  /// No description provided for @loginSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Connexion réussie'**
  String get loginSuccessTitle;

  /// No description provided for @signupSuccessTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte créé'**
  String get signupSuccessTitle;

  /// No description provided for @welcomeUser.
  ///
  /// In fr, this message translates to:
  /// **'Bienvenue {name}'**
  String welcomeUser(String name);

  /// No description provided for @okButton.
  ///
  /// In fr, this message translates to:
  /// **'OK'**
  String get okButton;

  /// No description provided for @homeHeadline.
  ///
  /// In fr, this message translates to:
  /// **'Tous vos contacts, réunis au même endroit'**
  String get homeHeadline;

  /// No description provided for @contactsCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 contact} =1{1 contact} other{{count} contacts}}'**
  String contactsCount(int count);

  /// No description provided for @searchHint.
  ///
  /// In fr, this message translates to:
  /// **'Rechercher un contact...'**
  String get searchHint;

  /// No description provided for @favoritesOnly.
  ///
  /// In fr, this message translates to:
  /// **'Favoris'**
  String get favoritesOnly;

  /// No description provided for @allContactsFilter.
  ///
  /// In fr, this message translates to:
  /// **'Tous'**
  String get allContactsFilter;

  /// No description provided for @addContact.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter un contact'**
  String get addContact;

  /// No description provided for @editContact.
  ///
  /// In fr, this message translates to:
  /// **'Modifier le contact'**
  String get editContact;

  /// No description provided for @contactDetails.
  ///
  /// In fr, this message translates to:
  /// **'Détails du contact'**
  String get contactDetails;

  /// No description provided for @phoneLabel.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone (facultatif)'**
  String get phoneLabel;

  /// No description provided for @companyLabel.
  ///
  /// In fr, this message translates to:
  /// **'Organisation / Laboratoire (facultatif)'**
  String get companyLabel;

  /// No description provided for @notesLabel.
  ///
  /// In fr, this message translates to:
  /// **'Notes (facultatif)'**
  String get notesLabel;

  /// No description provided for @favoriteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Marquer comme favori'**
  String get favoriteLabel;

  /// No description provided for @requiredFieldError.
  ///
  /// In fr, this message translates to:
  /// **'Champ obligatoire'**
  String get requiredFieldError;

  /// No description provided for @cancelButton.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get cancelButton;

  /// No description provided for @createButton.
  ///
  /// In fr, this message translates to:
  /// **'Créer'**
  String get createButton;

  /// No description provided for @saveButton.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get saveButton;

  /// No description provided for @editButton.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get editButton;

  /// No description provided for @deleteButton.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get deleteButton;

  /// No description provided for @deleteContactTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer le contact ?'**
  String get deleteContactTitle;

  /// No description provided for @deleteContactConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Voulez-vous supprimer {name} ?'**
  String deleteContactConfirm(String name);

  /// No description provided for @emptyContactsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact pour le moment'**
  String get emptyContactsTitle;

  /// No description provided for @emptyContactsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Ajoutez vos collaborateurs et partenaires de recherche.'**
  String get emptyContactsSubtitle;

  /// No description provided for @createFirstContact.
  ///
  /// In fr, this message translates to:
  /// **'Créer un premier contact'**
  String get createFirstContact;

  /// No description provided for @noSearchResultsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Aucun résultat'**
  String get noSearchResultsTitle;

  /// No description provided for @noSearchResultsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Essayez un autre nom, email ou organisation.'**
  String get noSearchResultsSubtitle;

  /// No description provided for @refreshTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Actualiser'**
  String get refreshTooltip;

  /// No description provided for @logoutTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get logoutTooltip;

  /// No description provided for @languageTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Changer de langue (FR / AR)'**
  String get languageTooltip;

  /// No description provided for @modeRestLabel.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisé (Cloud)'**
  String get modeRestLabel;

  /// No description provided for @modeSqliteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Hors ligne (Local)'**
  String get modeSqliteLabel;

  /// No description provided for @switchToSqlite.
  ///
  /// In fr, this message translates to:
  /// **'Passer en mode hors ligne'**
  String get switchToSqlite;

  /// No description provided for @switchToRest.
  ///
  /// In fr, this message translates to:
  /// **'Passer en mode en ligne'**
  String get switchToRest;

  /// No description provided for @authRequiredMessage.
  ///
  /// In fr, this message translates to:
  /// **'Connectez-vous pour synchroniser vos contacts'**
  String get authRequiredMessage;

  /// No description provided for @contactActionsTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Actions sur le contact'**
  String get contactActionsTooltip;

  /// No description provided for @favoriteTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Favori'**
  String get favoriteTooltip;

  /// No description provided for @noPhone.
  ///
  /// In fr, this message translates to:
  /// **'Aucun téléphone'**
  String get noPhone;

  /// No description provided for @noCompany.
  ///
  /// In fr, this message translates to:
  /// **'Aucune organisation'**
  String get noCompany;

  /// No description provided for @noNotes.
  ///
  /// In fr, this message translates to:
  /// **'Aucune note'**
  String get noNotes;

  /// No description provided for @updatedLabel.
  ///
  /// In fr, this message translates to:
  /// **'Mis à jour'**
  String get updatedLabel;

  /// No description provided for @phoneSection.
  ///
  /// In fr, this message translates to:
  /// **'Téléphone'**
  String get phoneSection;

  /// No description provided for @emailSection.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get emailSection;

  /// No description provided for @companySection.
  ///
  /// In fr, this message translates to:
  /// **'Organisation'**
  String get companySection;

  /// No description provided for @notesSection.
  ///
  /// In fr, this message translates to:
  /// **'Notes'**
  String get notesSection;

  /// No description provided for @callButton.
  ///
  /// In fr, this message translates to:
  /// **'Appeler'**
  String get callButton;

  /// No description provided for @smsButton.
  ///
  /// In fr, this message translates to:
  /// **'SMS'**
  String get smsButton;

  /// No description provided for @launchUrlError.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d\'ouvrir {uri}'**
  String launchUrlError(String uri);

  /// No description provided for @sortTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Trier les contacts'**
  String get sortTooltip;

  /// No description provided for @sortByDateDesc.
  ///
  /// In fr, this message translates to:
  /// **'Plus récents'**
  String get sortByDateDesc;

  /// No description provided for @sortByDateAsc.
  ///
  /// In fr, this message translates to:
  /// **'Plus anciens'**
  String get sortByDateAsc;

  /// No description provided for @sortByNameAsc.
  ///
  /// In fr, this message translates to:
  /// **'Nom (A-Z)'**
  String get sortByNameAsc;

  /// No description provided for @sortByNameDesc.
  ///
  /// In fr, this message translates to:
  /// **'Nom (Z-A)'**
  String get sortByNameDesc;

  /// No description provided for @csvTooltip.
  ///
  /// In fr, this message translates to:
  /// **'Import / Export CSV'**
  String get csvTooltip;

  /// No description provided for @exportCsv.
  ///
  /// In fr, this message translates to:
  /// **'Exporter en CSV'**
  String get exportCsv;

  /// No description provided for @importCsv.
  ///
  /// In fr, this message translates to:
  /// **'Importer un CSV'**
  String get importCsv;

  /// No description provided for @exportCsvSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Contacts exportés : {path}'**
  String exportCsvSuccess(String path);

  /// No description provided for @exportCsvEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun contact à exporter'**
  String get exportCsvEmpty;

  /// No description provided for @importCsvSuccess.
  ///
  /// In fr, this message translates to:
  /// **'{count} contact(s) importé(s)'**
  String importCsvSuccess(int count);

  /// No description provided for @importCsvEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Aucun nouveau contact valide trouvé dans le fichier'**
  String get importCsvEmpty;

  /// No description provided for @csvError.
  ///
  /// In fr, this message translates to:
  /// **'Erreur CSV : {error}'**
  String csvError(String error);

  /// No description provided for @syncButton.
  ///
  /// In fr, this message translates to:
  /// **'Synchroniser'**
  String get syncButton;

  /// No description provided for @syncSuccess.
  ///
  /// In fr, this message translates to:
  /// **'Synchronisation réussie'**
  String get syncSuccess;

  /// No description provided for @offlineCachedBanner.
  ///
  /// In fr, this message translates to:
  /// **'Mode hors ligne : copie locale affichée'**
  String get offlineCachedBanner;

  /// No description provided for @duplicateContactError.
  ///
  /// In fr, this message translates to:
  /// **'Un contact avec cet email existe déjà'**
  String get duplicateContactError;

  /// No description provided for @callContactLabel.
  ///
  /// In fr, this message translates to:
  /// **'Appeler {name}'**
  String callContactLabel(String name);

  /// No description provided for @smsContactLabel.
  ///
  /// In fr, this message translates to:
  /// **'Envoyer un SMS à {name}'**
  String smsContactLabel(String name);

  /// No description provided for @favoriteAddLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter aux favoris'**
  String get favoriteAddLabel;

  /// No description provided for @favoriteRemoveLabel.
  ///
  /// In fr, this message translates to:
  /// **'Retirer des favoris'**
  String get favoriteRemoveLabel;

  /// No description provided for @avatarLabel.
  ///
  /// In fr, this message translates to:
  /// **'Avatar de {name}'**
  String avatarLabel(String name);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['ar', 'fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
