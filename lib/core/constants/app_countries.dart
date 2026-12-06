/// Lightweight immutable country record for nationality/country selectors.
class AppCountry {
  const AppCountry({
    required this.code,
    required this.flag,
    required this.dialCode,
    required this.nameAr,
    required this.nameEn,
  });

  final String code;
  final String flag;
  final String dialCode;
  final String nameAr;
  final String nameEn;

  String localizedName(String languageCode) =>
      languageCode == 'ar' ? nameAr : nameEn;

  String displayLabel(String languageCode) =>
      '$flag ${localizedName(languageCode)}';
}

/// Finds an [AppCountry] by ISO code, English name, or Arabic name.
AppCountry? findCountryByValue(String? raw) {
  final value = raw?.trim();
  if (value == null || value.isEmpty) return null;
  final lower = value.toLowerCase();
  for (final country in appCountries) {
    if (country.code.toLowerCase() == lower ||
        country.nameEn.toLowerCase() == lower ||
        country.nameAr == value) {
      return country;
    }
  }
  return null;
}

/// Curated list of Arab & international countries (Egypt first for Remas Land).
const List<AppCountry> appCountries = <AppCountry>[
  // Arab Countries
  AppCountry(
    code: 'EG',
    flag: '🇪🇬',
    dialCode: '+20',
    nameAr: 'مصر',
    nameEn: 'Egypt',
  ),
  AppCountry(
    code: 'SA',
    flag: '🇸🇦',
    dialCode: '+966',
    nameAr: 'السعودية',
    nameEn: 'Saudi Arabia',
  ),
  AppCountry(
    code: 'AE',
    flag: '🇦🇪',
    dialCode: '+971',
    nameAr: 'الإمارات',
    nameEn: 'United Arab Emirates',
  ),
  AppCountry(
    code: 'KW',
    flag: '🇰🇼',
    dialCode: '+965',
    nameAr: 'الكويت',
    nameEn: 'Kuwait',
  ),
  AppCountry(
    code: 'QA',
    flag: '🇶🇦',
    dialCode: '+974',
    nameAr: 'قطر',
    nameEn: 'Qatar',
  ),
  AppCountry(
    code: 'BH',
    flag: '🇧🇭',
    dialCode: '+973',
    nameAr: 'البحرين',
    nameEn: 'Bahrain',
  ),
  AppCountry(
    code: 'OM',
    flag: '🇴🇲',
    dialCode: '+968',
    nameAr: 'عُمان',
    nameEn: 'Oman',
  ),
  AppCountry(
    code: 'JO',
    flag: '🇯🇴',
    dialCode: '+962',
    nameAr: 'الأردن',
    nameEn: 'Jordan',
  ),
  AppCountry(
    code: 'PS',
    flag: '🇵🇸',
    dialCode: '+970',
    nameAr: 'فلسطين',
    nameEn: 'Palestine',
  ),
  AppCountry(
    code: 'LB',
    flag: '🇱🇧',
    dialCode: '+961',
    nameAr: 'لبنان',
    nameEn: 'Lebanon',
  ),
  AppCountry(
    code: 'SY',
    flag: '🇸🇾',
    dialCode: '+963',
    nameAr: 'سوريا',
    nameEn: 'Syria',
  ),
  AppCountry(
    code: 'IQ',
    flag: '🇮🇶',
    dialCode: '+964',
    nameAr: 'العراق',
    nameEn: 'Iraq',
  ),
  AppCountry(
    code: 'YE',
    flag: '🇾🇪',
    dialCode: '+967',
    nameAr: 'اليمن',
    nameEn: 'Yemen',
  ),
  AppCountry(
    code: 'SD',
    flag: '🇸🇩',
    dialCode: '+249',
    nameAr: 'السودان',
    nameEn: 'Sudan',
  ),
  AppCountry(
    code: 'LY',
    flag: '🇱🇾',
    dialCode: '+218',
    nameAr: 'ليبيا',
    nameEn: 'Libya',
  ),
  AppCountry(
    code: 'TN',
    flag: '🇹🇳',
    dialCode: '+216',
    nameAr: 'تونس',
    nameEn: 'Tunisia',
  ),
  AppCountry(
    code: 'DZ',
    flag: '🇩🇿',
    dialCode: '+213',
    nameAr: 'الجزائر',
    nameEn: 'Algeria',
  ),
  AppCountry(
    code: 'MA',
    flag: '🇲🇦',
    dialCode: '+212',
    nameAr: 'المغرب',
    nameEn: 'Morocco',
  ),
  AppCountry(
    code: 'MR',
    flag: '🇲🇷',
    dialCode: '+222',
    nameAr: 'موريتانيا',
    nameEn: 'Mauritania',
  ),
  AppCountry(
    code: 'SO',
    flag: '🇸🇴',
    dialCode: '+252',
    nameAr: 'الصومال',
    nameEn: 'Somalia',
  ),
  AppCountry(
    code: 'DJ',
    flag: '🇩🇯',
    dialCode: '+253',
    nameAr: 'جيبوتي',
    nameEn: 'Djibouti',
  ),
  AppCountry(
    code: 'KM',
    flag: '🇰🇲',
    dialCode: '+269',
    nameAr: 'جزر القمر',
    nameEn: 'Comoros',
  ),
  // International Countries
  AppCountry(
    code: 'TR',
    flag: '🇹🇷',
    dialCode: '+90',
    nameAr: 'تركيا',
    nameEn: 'Turkey',
  ),
  AppCountry(
    code: 'US',
    flag: '🇺🇸',
    dialCode: '+1',
    nameAr: 'الولايات المتحدة',
    nameEn: 'United States',
  ),
  AppCountry(
    code: 'GB',
    flag: '🇬🇧',
    dialCode: '+44',
    nameAr: 'المملكة المتحدة',
    nameEn: 'United Kingdom',
  ),
  AppCountry(
    code: 'CA',
    flag: '🇨🇦',
    dialCode: '+1',
    nameAr: 'كندا',
    nameEn: 'Canada',
  ),
  AppCountry(
    code: 'AU',
    flag: '🇦🇺',
    dialCode: '+61',
    nameAr: 'أستراليا',
    nameEn: 'Australia',
  ),
  AppCountry(
    code: 'DE',
    flag: '🇩🇪',
    dialCode: '+49',
    nameAr: 'ألمانيا',
    nameEn: 'Germany',
  ),
  AppCountry(
    code: 'FR',
    flag: '🇫🇷',
    dialCode: '+33',
    nameAr: 'فرنسا',
    nameEn: 'France',
  ),
  AppCountry(
    code: 'IT',
    flag: '🇮🇹',
    dialCode: '+39',
    nameAr: 'إيطاليا',
    nameEn: 'Italy',
  ),
  AppCountry(
    code: 'ES',
    flag: '🇪🇸',
    dialCode: '+34',
    nameAr: 'إسبانيا',
    nameEn: 'Spain',
  ),
  AppCountry(
    code: 'NL',
    flag: '🇳🇱',
    dialCode: '+31',
    nameAr: 'هولندا',
    nameEn: 'Netherlands',
  ),
  AppCountry(
    code: 'CH',
    flag: '🇨🇭',
    dialCode: '+41',
    nameAr: 'سويسرا',
    nameEn: 'Switzerland',
  ),
  AppCountry(
    code: 'SE',
    flag: '🇸🇪',
    dialCode: '+46',
    nameAr: 'السويد',
    nameEn: 'Sweden',
  ),
  AppCountry(
    code: 'GR',
    flag: '🇬🇷',
    dialCode: '+30',
    nameAr: 'اليونان',
    nameEn: 'Greece',
  ),
  AppCountry(
    code: 'CY',
    flag: '🇨🇾',
    dialCode: '+357',
    nameAr: 'قبرص',
    nameEn: 'Cyprus',
  ),
  AppCountry(
    code: 'RU',
    flag: '🇷🇺',
    dialCode: '+7',
    nameAr: 'روسيا',
    nameEn: 'Russia',
  ),
  AppCountry(
    code: 'IN',
    flag: '🇮🇳',
    dialCode: '+91',
    nameAr: 'الهند',
    nameEn: 'India',
  ),
  AppCountry(
    code: 'PK',
    flag: '🇵🇰',
    dialCode: '+92',
    nameAr: 'باكستان',
    nameEn: 'Pakistan',
  ),
  AppCountry(
    code: 'PH',
    flag: '🇵🇭',
    dialCode: '+63',
    nameAr: 'الفلبين',
    nameEn: 'Philippines',
  ),
  AppCountry(
    code: 'ID',
    flag: '🇮🇩',
    dialCode: '+62',
    nameAr: 'إندونيسيا',
    nameEn: 'Indonesia',
  ),
  AppCountry(
    code: 'MY',
    flag: '🇲🇾',
    dialCode: '+60',
    nameAr: 'ماليزيا',
    nameEn: 'Malaysia',
  ),
  AppCountry(
    code: 'CN',
    flag: '🇨🇳',
    dialCode: '+86',
    nameAr: 'الصين',
    nameEn: 'China',
  ),
  AppCountry(
    code: 'JP',
    flag: '🇯🇵',
    dialCode: '+81',
    nameAr: 'اليابان',
    nameEn: 'Japan',
  ),
  AppCountry(
    code: 'KR',
    flag: '🇰🇷',
    dialCode: '+82',
    nameAr: 'كوريا الجنوبية',
    nameEn: 'South Korea',
  ),
  AppCountry(
    code: 'BR',
    flag: '🇧🇷',
    dialCode: '+55',
    nameAr: 'البرازيل',
    nameEn: 'Brazil',
  ),
  AppCountry(
    code: 'NG',
    flag: '🇳🇬',
    dialCode: '+234',
    nameAr: 'نيجيريا',
    nameEn: 'Nigeria',
  ),
  AppCountry(
    code: 'ZA',
    flag: '🇿🇦',
    dialCode: '+27',
    nameAr: 'جنوب أفريقيا',
    nameEn: 'South Africa',
  ),
];
