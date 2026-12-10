import 'package:flutter/widgets.dart';

class AppStrings {
  const AppStrings(this.locale);

  final Locale locale;

  bool get isArabic => locale.languageCode == 'ar';

  static AppStrings of(BuildContext context) {
    return AppStrings(Localizations.localeOf(context));
  }

  String text(String english) {
    if (!isArabic) return english;
    return _arabicTranslations[english] ?? english;
  }

  String category(String english) {
    if (!isArabic) return english;
    return _arabicCategories[english] ?? english;
  }

  String searchingFor(String query) {
    return isArabic ? 'جارٍ البحث عن: $query' : 'Searching for: $query';
  }

  String searchResultsFor(String query) {
    return isArabic ? 'نتائج البحث عن "$query"' : 'Search Results for "$query"';
  }
}

const Map<String, String> _arabicTranslations = {
  'Search': 'بحث',
  'Shelf': 'رف الكتب',
  'Home': 'الرئيسية',
  'Wishlist': 'قائمة الأمنيات',
  'Profile': 'الملف الشخصي',
  'Name': 'الاسم',
  'Settings': 'الإعدادات',
  'Preferences': 'التفضيلات',
  'Language': 'اللغة',
  'Dark mode': 'الوضع الداكن',
  'Account & Security': 'الحساب والأمان',
  'Change phone number': 'تغيير رقم الهاتف',
  'Change password': 'تغيير كلمة المرور',
  'Log out': 'تسجيل الخروج',
  'English': 'الإنجليزية',
  'Arabic': 'العربية',
  'My Books': 'كتبي',
  'Orders': 'الطلبات',
  'Recent': 'عمليات البحث الأخيرة',
  'No recent searches': 'لا توجد عمليات بحث سابقة',
  'Search Results': 'نتائج البحث',
  'No books found.': 'لم يتم العثور على كتب.',
  'Tags': 'التصنيفات',
  'No books in your wishlist yet.': 'لا توجد كتب في قائمة أمنياتك بعد.',
  'This feature will be available when account services are connected.':
      'ستتوفر هذه الميزة عند ربط خدمات الحساب.',
  'Logging out will be available when account services are connected.':
      'سيتوفر تسجيل الخروج عند ربط خدمات الحساب.',
  'Account services are not connected.': 'خدمات الحساب غير متصلة.',
  'OK': 'حسنًا',
  'Cancel': 'إلغاء',
};

const Map<String, String> _arabicCategories = {
  'Fiction': 'أدب روائي',
  'Fantasy': 'خيال',
  'Romance': 'رومانسي',
  'Mystery': 'غموض',
  'Science Fiction': 'خيال علمي',
  'History': 'تاريخ',
  'Biography': 'سيرة ذاتية',
  'Children': 'أطفال',
};
