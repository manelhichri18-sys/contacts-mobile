// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Arabic (`ar`).
class AppLocalizationsAr extends AppLocalizations {
  AppLocalizationsAr([String locale = 'ar']) : super(locale);

  @override
  String get appTitle => 'دليل جهات الاتصال';

  @override
  String get welcomeBack => 'مرحباً بعودتك!';

  @override
  String get loginSubtitle => 'سجّل الدخول لمزامنة جهات اتصالك';

  @override
  String get createAccountTitle => 'إنشاء حساب';

  @override
  String get signupSubtitle => 'سجّل للبدء';

  @override
  String get fullNameLabel => 'الاسم الكامل';

  @override
  String get emailLabel => 'البريد الإلكتروني';

  @override
  String get passwordLabel => 'كلمة المرور';

  @override
  String get confirmPasswordLabel => 'تأكيد كلمة المرور';

  @override
  String get rememberMe => 'تذكرني';

  @override
  String get loginButton => 'تسجيل الدخول';

  @override
  String get signupButton => 'إنشاء حساب';

  @override
  String get noAccountPrompt => 'ليس لديك حساب بعد؟';

  @override
  String get hasAccountPrompt => 'لديك حساب بالفعل؟';

  @override
  String get fillAllFieldsError => 'يرجى ملء جميع الحقول';

  @override
  String get invalidEmailError => 'عنوان البريد الإلكتروني غير صالح';

  @override
  String get shortPasswordError =>
      'يجب أن تحتوي كلمة المرور على 6 أحرف على الأقل';

  @override
  String get passwordMismatchError => 'كلمتا المرور غير متطابقتين';

  @override
  String get loginSuccessTitle => 'تم تسجيل الدخول بنجاح';

  @override
  String get signupSuccessTitle => 'تم إنشاء الحساب';

  @override
  String welcomeUser(String name) {
    return 'مرحباً $name';
  }

  @override
  String get okButton => 'حسناً';

  @override
  String get homeHeadline => 'جميع جهات اتصالك في مكان واحد';

  @override
  String contactsCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count جهة اتصال',
      many: '$count جهة اتصال',
      few: '$count جهات اتصال',
      two: 'جهتا اتصال',
      one: 'جهة اتصال واحدة',
      zero: '0 جهة اتصال',
    );
    return '$_temp0';
  }

  @override
  String get searchHint => 'ابحث عن جهة اتصال...';

  @override
  String get favoritesOnly => 'المفضلة';

  @override
  String get allContactsFilter => 'الكل';

  @override
  String get addContact => 'إضافة جهة اتصال';

  @override
  String get editContact => 'تعديل جهة الاتصال';

  @override
  String get contactDetails => 'تفاصيل جهة الاتصال';

  @override
  String get phoneLabel => 'الهاتف (اختياري)';

  @override
  String get companyLabel => 'المؤسسة / المختبر (اختياري)';

  @override
  String get notesLabel => 'ملاحظات (اختياري)';

  @override
  String get favoriteLabel => 'إضافة إلى المفضلة';

  @override
  String get requiredFieldError => 'حقل إجباري';

  @override
  String get cancelButton => 'إلغاء';

  @override
  String get createButton => 'إنشاء';

  @override
  String get saveButton => 'حفظ';

  @override
  String get editButton => 'تعديل';

  @override
  String get deleteButton => 'حذف';

  @override
  String get deleteContactTitle => 'حذف جهة الاتصال؟';

  @override
  String deleteContactConfirm(String name) {
    return 'هل تريد حذف $name؟';
  }

  @override
  String get emptyContactsTitle => 'لا توجد جهات اتصال حالياً';

  @override
  String get emptyContactsSubtitle => 'أضف زملاءك وشركاءك في البحث.';

  @override
  String get createFirstContact => 'إضافة أول جهة اتصال';

  @override
  String get noSearchResultsTitle => 'لا توجد نتائج';

  @override
  String get noSearchResultsSubtitle =>
      'جرّب اسماً أو بريداً إلكترونياً أو مؤسسة أخرى.';

  @override
  String get refreshTooltip => 'تحديث';

  @override
  String get logoutTooltip => 'تسجيل الخروج';

  @override
  String get languageTooltip => 'تغيير اللغة (FR / AR)';

  @override
  String get modeRestLabel => 'متزامن (سحابي)';

  @override
  String get modeSqliteLabel => 'محلي (بدون اتصال)';

  @override
  String get switchToSqlite => 'التبديل إلى وضع عدم الاتصال';

  @override
  String get switchToRest => 'التبديل إلى الوضع المتصل';

  @override
  String get authRequiredMessage => 'سجّل الدخول لمزامنة جهات اتصالك';

  @override
  String get contactActionsTooltip => 'إجراءات جهة الاتصال';

  @override
  String get favoriteTooltip => 'مفضلة';

  @override
  String get noPhone => 'لا يوجد هاتف';

  @override
  String get noCompany => 'لا توجد مؤسسة';

  @override
  String get noNotes => 'لا توجد ملاحظات';

  @override
  String get updatedLabel => 'آخر تحديث';

  @override
  String get phoneSection => 'الهاتف';

  @override
  String get emailSection => 'البريد الإلكتروني';

  @override
  String get companySection => 'المؤسسة';

  @override
  String get notesSection => 'ملاحظات';

  @override
  String get callButton => 'اتصال';

  @override
  String get smsButton => 'رسالة قصيرة';

  @override
  String launchUrlError(String uri) {
    return 'تعذر فتح $uri';
  }

  @override
  String get sortTooltip => 'ترتيب جهات الاتصال';

  @override
  String get sortByDateDesc => 'الأحدث أولاً';

  @override
  String get sortByDateAsc => 'الأقدم أولاً';

  @override
  String get sortByNameAsc => 'الاسم (أ-ي)';

  @override
  String get sortByNameDesc => 'الاسم (ي-أ)';

  @override
  String get csvTooltip => 'استيراد / تصدير CSV';

  @override
  String get exportCsv => 'تصدير إلى CSV';

  @override
  String get importCsv => 'استيراد من CSV';

  @override
  String exportCsvSuccess(String path) {
    return 'تم تصدير جهات الاتصال: $path';
  }

  @override
  String get exportCsvEmpty => 'لا توجد جهات اتصال للتصدير';

  @override
  String importCsvSuccess(int count) {
    return 'تم استيراد $count جهة اتصال';
  }

  @override
  String get importCsvEmpty =>
      'لم يتم العثور على جهات اتصال جديدة صالحة في الملف';

  @override
  String csvError(String error) {
    return 'خطأ CSV: $error';
  }

  @override
  String get syncButton => 'مزامنة';

  @override
  String get syncSuccess => 'تمت المزامنة بنجاح';

  @override
  String get offlineCachedBanner => 'وضع عدم الاتصال: يتم عرض النسخة المحلية';

  @override
  String get duplicateContactError =>
      'توجد جهة اتصال بهذا البريد الإلكتروني بالفعل';

  @override
  String callContactLabel(String name) {
    return 'الاتصال بـ $name';
  }

  @override
  String smsContactLabel(String name) {
    return 'إرسال رسالة قصيرة إلى $name';
  }

  @override
  String get favoriteAddLabel => 'إضافة إلى المفضلة';

  @override
  String get favoriteRemoveLabel => 'إزالة من المفضلة';

  @override
  String avatarLabel(String name) {
    return 'صورة $name';
  }
}
