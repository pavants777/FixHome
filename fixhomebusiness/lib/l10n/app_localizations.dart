import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates = <LocalizationsDelegate<dynamic>>[
    delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
  ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en')
  ];

  /// The title of the application, shown in the app bar
  ///
  /// In en, this message translates to:
  /// **'FH Busines'**
  String get appTitle;

  /// Text for navigating to the login page
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// Heading displayed at the top of the login page
  ///
  /// In en, this message translates to:
  /// **'Welcome Back'**
  String get welcomeBack;

  /// Label for the email or phone number input field
  ///
  /// In en, this message translates to:
  /// **'Email / Phone Number'**
  String get emailOrPhone;

  /// Validation message when email or phone number field is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your email or phone number'**
  String get enterEmailOrPhoneError;

  /// Label for the password input field
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// Validation message when password field is empty
  ///
  /// In en, this message translates to:
  /// **'Enter password'**
  String get enterPasswordError;

  /// Text displayed before the signup link
  ///
  /// In en, this message translates to:
  /// **'Don’t have an account?'**
  String get dontHaveAccount;

  /// Text for navigating to the registration page
  ///
  /// In en, this message translates to:
  /// **'Sign up'**
  String get signUp;

  /// Heading for the list of popular services
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get history;

  /// Title for the settings page app bar
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// Heading displayed at the top of the registration page
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// Label for the full name input field
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// Validation message when full name field is empty
  ///
  /// In en, this message translates to:
  /// **'Enter name'**
  String get enterNameError;

  /// Validation message when phone number field is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone number'**
  String get enterPhoneError;

  /// Label for the email input field
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// Validation message when email field is empty
  ///
  /// In en, this message translates to:
  /// **'Enter email'**
  String get enterEmailError;

  /// Label for user's phone number in profile page
  ///
  /// In en, this message translates to:
  /// **'Phone'**
  String get phone;

  /// Text on the register button
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// Text displayed before the login link
  ///
  /// In en, this message translates to:
  /// **'Already have an account?'**
  String get alreadyHaveAccount;

  /// Default name to show if user name is empty
  ///
  /// In en, this message translates to:
  /// **'Guest'**
  String get guestName;

  /// Title for notifications setting in settings page
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// Title for privacy and security settings
  ///
  /// In en, this message translates to:
  /// **'Privacy & Security'**
  String get privacySecurity;

  /// Title for language selection setting
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// Current language display in settings page
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// Title for theme setting
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// Title for about page in settings
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// Title for the profile page app bar
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profileTitle;

  /// Label for user's verification status in profile page
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get verified;

  /// Text to display for positive/true verification status
  ///
  /// In en, this message translates to:
  /// **'Yes'**
  String get yes;

  /// Text to display for negative/false verification status
  ///
  /// In en, this message translates to:
  /// **'No'**
  String get no;

  /// Label for user's unique ID in profile page
  ///
  /// In en, this message translates to:
  /// **'User ID'**
  String get userId;

  /// Text for the logout button in profile page
  ///
  /// In en, this message translates to:
  /// **'Logout'**
  String get logout;

  /// Initial to display if user name is empty
  ///
  /// In en, this message translates to:
  /// **'U'**
  String get guestInitial;

  /// Label for the business/shop name field in forms and profile
  ///
  /// In en, this message translates to:
  /// **'Shop Name'**
  String get shopName;

  /// Label for the full business address field
  ///
  /// In en, this message translates to:
  /// **'Address'**
  String get address;

  /// Label for the postal/area code field of the business
  ///
  /// In en, this message translates to:
  /// **'Pincode'**
  String get pincode;

  /// Label for the type of service provided by the business (e.g., electrician, plumber)
  ///
  /// In en, this message translates to:
  /// **'Service Type'**
  String get serviceType;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['en'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {


  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en': return AppLocalizationsEn();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.'
  );
}
