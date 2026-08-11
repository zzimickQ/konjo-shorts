// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Amharic (`am`).
class AppLocalizationsAm extends AppLocalizations {
  AppLocalizationsAm([String locale = 'am']) : super(locale);

  @override
  String get appTitle => 'ቆንጆ ሾርትስ';

  @override
  String get loginTitle => 'ግባ';

  @override
  String get loginSubtitle => 'እንኳን ደህና ተመለስክ';

  @override
  String get signUpTitle => 'መለያ ፍጠር';

  @override
  String get signUpSubtitle => 'ቆንጆ ሾርትስን ይቀላቀሉ';

  @override
  String get emailLabel => 'ኢሜይል';

  @override
  String get emailHint => 'you@example.com';

  @override
  String get passwordLabel => 'የይለፍ ቃል';

  @override
  String get passwordHint => 'ቢያንስ 8 ቁምፊዎች';

  @override
  String get nameLabel => 'ስም';

  @override
  String get nameHint => 'የሚታይ ስምህ';

  @override
  String get signIn => 'ግባ';

  @override
  String get signUp => 'ተመዝገብ';

  @override
  String get signInWithEmail => 'በኢሜይል ግባ';

  @override
  String get goToSignUp => 'መለያ የለህም? ተመዝገብ';

  @override
  String get goToSignIn => 'መለያ አለህ? ግባ';

  @override
  String get signingIn => 'በመግባት ላይ...';

  @override
  String get signingUp => 'መለያ በመፍጠር ላይ...';

  @override
  String get homeTitle => 'መነሻ';

  @override
  String homeWelcome(String name) {
    return 'እንኳን ደህና መጣህ፣ $name';
  }

  @override
  String get signOut => 'ውጣ';

  @override
  String get signingOut => 'በመውጣት ላይ...';

  @override
  String get errorInvalidCredentials => 'የተሳሳተ ኢሜይል ወይም የይለፍ ቃል።';

  @override
  String get errorEmailInUse => 'በዚህ ኢሜይል መለያ አስቀድሞ አለ።';

  @override
  String get errorWeakPassword => 'የይለፍ ቃል ቢያንስ 8 ቁምፊዎች መሆን አለበት።';

  @override
  String get errorNetwork => 'አገልጋዩ ላይ መድረስ አልተቻለም። ግንኙነትህን አረጋግጥ።';

  @override
  String get errorUnexpected => 'የሆነ ችግር ተፈጠረ። እባክህ እንደገና ሞክር።';

  @override
  String get emailRequired => 'እባክህ ኢሜይልህን አስገባ።';

  @override
  String get passwordRequired => 'እባክህ የይለፍ ቃልህን አስገባ።';

  @override
  String get nameRequired => 'እባክህ ስምህን አስገባ።';

  @override
  String get catalogFeatured => 'ተመራጭ';

  @override
  String get catalogAllShorts => 'ሁሉም ሾርትሶች';

  @override
  String get catalogError => 'ዝርዝሩን መጫን አልተቻለም።';

  @override
  String get retry => 'እንደገና ሞክር';

  @override
  String genreYear(String genre, int year) {
    return '$genre • $year';
  }

  @override
  String get episodesLabel => 'ክፍሎች';

  @override
  String episodesCount(int count) {
    return '$count ክፍሎች';
  }

  @override
  String get watchNow => 'አሁን ተመልከት';

  @override
  String episodeNumber(int number) {
    return 'ክፍል $number';
  }

  @override
  String get freeEpisode => 'ነፃ';

  @override
  String get lockedEpisode => 'የተቆለፈ';

  @override
  String get playerTitle => 'በመጫወት ላይ';

  @override
  String get playerLoadError => 'ቪዲዮውን መጫወት አልተቻለም።';

  @override
  String paywallTitle(String title) {
    return '$title ክፈት';
  }

  @override
  String get paywallTagline => 'ሙሉ ተከታታይ ተደራሽነት';

  @override
  String get paywallDescription =>
      'የመጀመሪያው ክፍል ነፃ ነው። የዚህን ሾርት ሁሉንም ክፍሎች ለዘላለም ክፈት።';

  @override
  String paywallButton(String price) {
    return 'ሁሉንም ክፍሎች በ$price ክፈት';
  }

  @override
  String get paywallError => 'ግዢው ማለቅ አልተቻለም።';

  @override
  String get paywallUnlocked => 'በተከታታዩ ቀሪ ክፍሎች ተዝናና';

  @override
  String get purchasedBadge => 'የተገዛ';

  @override
  String get profileTitle => 'መገለጫ';

  @override
  String get profileDisplayName => 'የሚታይ ስም';

  @override
  String get profileDisplayNameSubtitle => 'የሚታይ ስምህን አሻሽል';

  @override
  String get profileDisplayNameHint => 'በቆንጆ ሾርትስ ላይ የምትታይበት መንገድ ይህ ነው።';

  @override
  String get profileUpdateButton => 'መገለጫ አሻሽል';

  @override
  String get profileUpdated => 'መገለጫ ተሻሽሏል';

  @override
  String get profileUpdateError => 'መገለጫህን ማሻሻል አልተቻለም።';

  @override
  String get profileChangePasswordTitle => 'የይለፍ ቃል ቀይር';

  @override
  String get profileChangePasswordSubtitle => 'መለያህን ደህንነቱ የተጠበቀ አድርግ';

  @override
  String get profileChangePasswordHint => 'በሌሎች መሳሪያዎች ላይ ትወጣለህ።';

  @override
  String get profileCurrentPassword => 'የአሁኑ የይለፍ ቃል';

  @override
  String get profileNewPassword => 'አዲስ የይለፍ ቃል';

  @override
  String get profileConfirmPassword => 'አዲሱን የይለፍ ቃል አረጋግጥ';

  @override
  String get profileChangePasswordButton => 'የይለፍ ቃል ቀይር';

  @override
  String get profilePasswordChanged => 'የይለፍ ቃል ተቀይሯል';

  @override
  String get profilePasswordError => 'የይለፍ ቃልህን መቀየር አልተቻለም።';

  @override
  String get profilePasswordMismatch => 'የይለፍ ቃሎቹ አይመሳሰሉም';

  @override
  String get profileWrongPassword => 'የአሁኑ የይለፍ ቃል ትክክል አይደለም።';

  @override
  String get profileSignOut => 'ውጣ';

  @override
  String get profileSigningOut => 'በመውጣት ላይ...';

  @override
  String get settingsLanguage => 'ቋንቋ';

  @override
  String get settingsLanguageSubtitle => 'የምትመርጠውን ቋንቋ ምረጥ';

  @override
  String get languageEnglish => 'እንግሊዝኛ';

  @override
  String get languageAmharic => 'አማርኛ';

  @override
  String get playerPlaybackSpeed => 'የመልቀቂያ ፍጥነት';

  @override
  String get tabExplore => 'ያስሱ';

  @override
  String get tabForYou => 'ለእርስዎ';

  @override
  String get tabMyList => 'ዝርዝሬ';

  @override
  String get comingSoon => 'በቅርቡ';
}
