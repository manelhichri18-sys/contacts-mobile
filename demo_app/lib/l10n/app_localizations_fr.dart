// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Mon répertoire';

  @override
  String get welcomeBack => 'Bon retour !';

  @override
  String get loginSubtitle => 'Connectez-vous pour synchroniser vos contacts';

  @override
  String get createAccountTitle => 'Créer un compte';

  @override
  String get signupSubtitle => 'Inscrivez-vous pour commencer';

  @override
  String get fullNameLabel => 'Nom complet';

  @override
  String get emailLabel => 'Email';

  @override
  String get passwordLabel => 'Mot de passe';

  @override
  String get confirmPasswordLabel => 'Confirmer le mot de passe';

  @override
  String get rememberMe => 'Se souvenir de moi';

  @override
  String get loginButton => 'Se connecter';

  @override
  String get signupButton => 'Créer un compte';

  @override
  String get noAccountPrompt => 'Pas encore de compte ?';

  @override
  String get hasAccountPrompt => 'Vous avez déjà un compte ?';

  @override
  String get fillAllFieldsError => 'Veuillez remplir tous les champs';

  @override
  String get invalidEmailError => 'Adresse email invalide';

  @override
  String get shortPasswordError =>
      'Le mot de passe doit contenir au moins 6 caractères';

  @override
  String get passwordMismatchError => 'Les mots de passe ne correspondent pas';

  @override
  String get loginSuccessTitle => 'Connexion réussie';

  @override
  String get signupSuccessTitle => 'Compte créé';

  @override
  String welcomeUser(String name) {
    return 'Bienvenue $name';
  }

  @override
  String get okButton => 'OK';

  @override
  String get homeHeadline => 'Tous vos contacts, réunis au même endroit';

  @override
  String contactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count contacts',
      one: '1 contact',
      zero: '0 contact',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'Rechercher un contact...';

  @override
  String get favoritesOnly => 'Favoris';

  @override
  String get allContactsFilter => 'Tous';

  @override
  String get addContact => 'Ajouter un contact';

  @override
  String get editContact => 'Modifier le contact';

  @override
  String get contactDetails => 'Détails du contact';

  @override
  String get phoneLabel => 'Téléphone (facultatif)';

  @override
  String get companyLabel => 'Organisation / Laboratoire (facultatif)';

  @override
  String get notesLabel => 'Notes (facultatif)';

  @override
  String get favoriteLabel => 'Marquer comme favori';

  @override
  String get requiredFieldError => 'Champ obligatoire';

  @override
  String get cancelButton => 'Annuler';

  @override
  String get createButton => 'Créer';

  @override
  String get saveButton => 'Enregistrer';

  @override
  String get editButton => 'Modifier';

  @override
  String get deleteButton => 'Supprimer';

  @override
  String get deleteContactTitle => 'Supprimer le contact ?';

  @override
  String deleteContactConfirm(String name) {
    return 'Voulez-vous supprimer $name ?';
  }

  @override
  String get emptyContactsTitle => 'Aucun contact pour le moment';

  @override
  String get emptyContactsSubtitle =>
      'Ajoutez vos collaborateurs et partenaires de recherche.';

  @override
  String get createFirstContact => 'Créer un premier contact';

  @override
  String get noSearchResultsTitle => 'Aucun résultat';

  @override
  String get noSearchResultsSubtitle =>
      'Essayez un autre nom, email ou organisation.';

  @override
  String get refreshTooltip => 'Actualiser';

  @override
  String get logoutTooltip => 'Se déconnecter';

  @override
  String get languageTooltip => 'Changer de langue (FR / AR)';

  @override
  String get modeRestLabel => 'Synchronisé (Cloud)';

  @override
  String get modeSqliteLabel => 'Hors ligne (Local)';

  @override
  String get switchToSqlite => 'Passer en mode hors ligne';

  @override
  String get switchToRest => 'Passer en mode en ligne';

  @override
  String get authRequiredMessage =>
      'Connectez-vous pour synchroniser vos contacts';

  @override
  String get contactActionsTooltip => 'Actions sur le contact';

  @override
  String get favoriteTooltip => 'Favori';

  @override
  String get noPhone => 'Aucun téléphone';

  @override
  String get noCompany => 'Aucune organisation';

  @override
  String get noNotes => 'Aucune note';

  @override
  String get updatedLabel => 'Mis à jour';

  @override
  String get phoneSection => 'Téléphone';

  @override
  String get emailSection => 'Email';

  @override
  String get companySection => 'Organisation';

  @override
  String get notesSection => 'Notes';

  @override
  String get callButton => 'Appeler';

  @override
  String get smsButton => 'SMS';

  @override
  String launchUrlError(String uri) {
    return 'Impossible d\'ouvrir $uri';
  }

  @override
  String get sortTooltip => 'Trier les contacts';

  @override
  String get sortByDateDesc => 'Plus récents';

  @override
  String get sortByDateAsc => 'Plus anciens';

  @override
  String get sortByNameAsc => 'Nom (A-Z)';

  @override
  String get sortByNameDesc => 'Nom (Z-A)';

  @override
  String get csvTooltip => 'Import / Export CSV';

  @override
  String get exportCsv => 'Exporter en CSV';

  @override
  String get importCsv => 'Importer un CSV';

  @override
  String exportCsvSuccess(String path) {
    return 'Contacts exportés : $path';
  }

  @override
  String get exportCsvEmpty => 'Aucun contact à exporter';

  @override
  String importCsvSuccess(int count) {
    return '$count contact(s) importé(s)';
  }

  @override
  String get importCsvEmpty =>
      'Aucun nouveau contact valide trouvé dans le fichier';

  @override
  String csvError(String error) {
    return 'Erreur CSV : $error';
  }

  @override
  String get syncButton => 'Synchroniser';

  @override
  String get syncSuccess => 'Synchronisation réussie';

  @override
  String get offlineCachedBanner => 'Mode hors ligne : copie locale affichée';

  @override
  String get duplicateContactError => 'Un contact avec cet email existe déjà';

  @override
  String callContactLabel(String name) {
    return 'Appeler $name';
  }

  @override
  String smsContactLabel(String name) {
    return 'Envoyer un SMS à $name';
  }

  @override
  String get favoriteAddLabel => 'Ajouter aux favoris';

  @override
  String get favoriteRemoveLabel => 'Retirer des favoris';

  @override
  String avatarLabel(String name) {
    return 'Avatar de $name';
  }
}
