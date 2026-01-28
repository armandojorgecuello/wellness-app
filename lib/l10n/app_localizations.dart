import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_es.dart';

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
    Locale('en'),
    Locale('es')
  ];

  /// The application name
  ///
  /// In en, this message translates to:
  /// **'Wellness'**
  String get appName;

  /// The application slogan
  ///
  /// In en, this message translates to:
  /// **'Balance in every step'**
  String get appSlogan;

  /// The application tagline
  ///
  /// In en, this message translates to:
  /// **'Your journey to wellness'**
  String get appTagline;

  /// No description provided for @welcome.
  ///
  /// In en, this message translates to:
  /// **'Welcome'**
  String get welcome;

  /// No description provided for @email.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get email;

  /// No description provided for @password.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get password;

  /// No description provided for @confirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Confirm Password'**
  String get confirmPassword;

  /// No description provided for @fullName.
  ///
  /// In en, this message translates to:
  /// **'Full Name'**
  String get fullName;

  /// No description provided for @name.
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name;

  /// No description provided for @login.
  ///
  /// In en, this message translates to:
  /// **'Login'**
  String get login;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign In'**
  String get signIn;

  /// No description provided for @register.
  ///
  /// In en, this message translates to:
  /// **'Register'**
  String get register;

  /// No description provided for @signUp.
  ///
  /// In en, this message translates to:
  /// **'Sign Up'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In en, this message translates to:
  /// **'Create Account'**
  String get createAccount;

  /// No description provided for @beginYourJourney.
  ///
  /// In en, this message translates to:
  /// **'Begin your journey to wellness'**
  String get beginYourJourney;

  /// No description provided for @forgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot Password?'**
  String get forgotPassword;

  /// No description provided for @resetPassword.
  ///
  /// In en, this message translates to:
  /// **'Reset Password'**
  String get resetPassword;

  /// No description provided for @resetPasswordMessage.
  ///
  /// In en, this message translates to:
  /// **'Enter your email and we\'ll send you a link to reset your password'**
  String get resetPasswordMessage;

  /// No description provided for @send.
  ///
  /// In en, this message translates to:
  /// **'Send'**
  String get send;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @dontHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Don\'t have an account? '**
  String get dontHaveAccount;

  /// No description provided for @alreadyHaveAccount.
  ///
  /// In en, this message translates to:
  /// **'Already have an account? '**
  String get alreadyHaveAccount;

  /// No description provided for @home.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get home;

  /// No description provided for @insights.
  ///
  /// In en, this message translates to:
  /// **'Insights'**
  String get insights;

  /// No description provided for @profile.
  ///
  /// In en, this message translates to:
  /// **'Profile'**
  String get profile;

  /// No description provided for @yourSummary.
  ///
  /// In en, this message translates to:
  /// **'Your Summary'**
  String get yourSummary;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @darkMode.
  ///
  /// In en, this message translates to:
  /// **'Dark Mode'**
  String get darkMode;

  /// No description provided for @darkModeDescription.
  ///
  /// In en, this message translates to:
  /// **'Activate dark theme for a better visual experience'**
  String get darkModeDescription;

  /// No description provided for @notifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get notifications;

  /// No description provided for @dailyTips.
  ///
  /// In en, this message translates to:
  /// **'Daily Tips'**
  String get dailyTips;

  /// No description provided for @dailyTipsDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive a wellness tip every day'**
  String get dailyTipsDescription;

  /// No description provided for @notificationTime.
  ///
  /// In en, this message translates to:
  /// **'Notification Time'**
  String get notificationTime;

  /// No description provided for @selectTimeForTips.
  ///
  /// In en, this message translates to:
  /// **'Select the time to receive tips'**
  String get selectTimeForTips;

  /// No description provided for @sendTestNotification.
  ///
  /// In en, this message translates to:
  /// **'Send Test Notification'**
  String get sendTestNotification;

  /// No description provided for @testNotificationSent.
  ///
  /// In en, this message translates to:
  /// **'Test notification sent'**
  String get testNotificationSent;

  /// No description provided for @account.
  ///
  /// In en, this message translates to:
  /// **'Account'**
  String get account;

  /// No description provided for @myData.
  ///
  /// In en, this message translates to:
  /// **'My Data'**
  String get myData;

  /// No description provided for @exportMyData.
  ///
  /// In en, this message translates to:
  /// **'Export My Data'**
  String get exportMyData;

  /// No description provided for @deleteMyAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete My Account and Data'**
  String get deleteMyAccount;

  /// No description provided for @signOut.
  ///
  /// In en, this message translates to:
  /// **'Sign Out'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In en, this message translates to:
  /// **'Delete Account'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete your account and all your data? This action is irreversible.'**
  String get deleteAccountConfirmation;

  /// No description provided for @confirmDeletion.
  ///
  /// In en, this message translates to:
  /// **'Confirm Deletion'**
  String get confirmDeletion;

  /// No description provided for @enterPasswordToConfirm.
  ///
  /// In en, this message translates to:
  /// **'Enter your password to confirm:'**
  String get enterPasswordToConfirm;

  /// No description provided for @deletePermanently.
  ///
  /// In en, this message translates to:
  /// **'Delete Permanently'**
  String get deletePermanently;

  /// No description provided for @accountDeletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Account deleted successfully'**
  String get accountDeletedSuccessfully;

  /// No description provided for @errorExportingData.
  ///
  /// In en, this message translates to:
  /// **'Error exporting data: {error}'**
  String errorExportingData(String error);

  /// No description provided for @errorDeletingAccount.
  ///
  /// In en, this message translates to:
  /// **'Error deleting account: {error}'**
  String errorDeletingAccount(String error);

  /// No description provided for @myWellnessData.
  ///
  /// In en, this message translates to:
  /// **'My Wellness App Data'**
  String get myWellnessData;

  /// No description provided for @errorLoadingData.
  ///
  /// In en, this message translates to:
  /// **'Error loading data'**
  String get errorLoadingData;

  /// No description provided for @routeNotFound.
  ///
  /// In en, this message translates to:
  /// **'Route not found: {route}'**
  String routeNotFound(String route);

  /// No description provided for @pleaseEnterEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter your email'**
  String get pleaseEnterEmail;

  /// No description provided for @pleaseEnterValidEmail.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid email'**
  String get pleaseEnterValidEmail;

  /// No description provided for @pleaseEnterPassword.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get pleaseEnterPassword;

  /// No description provided for @passwordMinLength.
  ///
  /// In en, this message translates to:
  /// **'Password must be at least 8 characters'**
  String get passwordMinLength;

  /// No description provided for @passwordMustContainUppercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one uppercase letter'**
  String get passwordMustContainUppercase;

  /// No description provided for @passwordMustContainLowercase.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one lowercase letter'**
  String get passwordMustContainLowercase;

  /// No description provided for @passwordMustContainNumber.
  ///
  /// In en, this message translates to:
  /// **'Password must contain at least one number'**
  String get passwordMustContainNumber;

  /// No description provided for @pleaseEnterName.
  ///
  /// In en, this message translates to:
  /// **'Please enter your name'**
  String get pleaseEnterName;

  /// No description provided for @nameMinLength.
  ///
  /// In en, this message translates to:
  /// **'Name must be at least 2 characters'**
  String get nameMinLength;

  /// No description provided for @nameMaxLength.
  ///
  /// In en, this message translates to:
  /// **'Name cannot exceed 50 characters'**
  String get nameMaxLength;

  /// No description provided for @nameOnlyLetters.
  ///
  /// In en, this message translates to:
  /// **'Name can only contain letters'**
  String get nameOnlyLetters;

  /// No description provided for @pleaseEnterPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter your phone'**
  String get pleaseEnterPhone;

  /// No description provided for @pleaseEnterValidPhone.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid phone'**
  String get pleaseEnterValidPhone;

  /// No description provided for @pleaseConfirmPassword.
  ///
  /// In en, this message translates to:
  /// **'Please confirm your password'**
  String get pleaseConfirmPassword;

  /// No description provided for @passwordsDoNotMatch.
  ///
  /// In en, this message translates to:
  /// **'Passwords do not match'**
  String get passwordsDoNotMatch;

  /// No description provided for @pleaseEnterValidAmount.
  ///
  /// In en, this message translates to:
  /// **'Please enter a valid amount'**
  String get pleaseEnterValidAmount;

  /// No description provided for @amountMustBePositive.
  ///
  /// In en, this message translates to:
  /// **'Amount must be greater than zero'**
  String get amountMustBePositive;

  /// No description provided for @amountTooLarge.
  ///
  /// In en, this message translates to:
  /// **'Amount is too large (maximum 1,000,000)'**
  String get amountTooLarge;

  /// No description provided for @pleaseEnter.
  ///
  /// In en, this message translates to:
  /// **'Please enter {field}'**
  String pleaseEnter(String field);

  /// No description provided for @mustBeAtLeast.
  ///
  /// In en, this message translates to:
  /// **'{field} must be at least {min} characters'**
  String mustBeAtLeast(String field, int min);

  /// No description provided for @cannotExceed.
  ///
  /// In en, this message translates to:
  /// **'{field} cannot exceed {max} characters'**
  String cannotExceed(String field, int max);

  /// No description provided for @emailHint.
  ///
  /// In en, this message translates to:
  /// **'your@email.com'**
  String get emailHint;

  /// No description provided for @error.
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// No description provided for @loading.
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @spanish.
  ///
  /// In en, this message translates to:
  /// **'Spanish'**
  String get spanish;

  /// No description provided for @english.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get english;

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @settingsDescription.
  ///
  /// In en, this message translates to:
  /// **'Manage your app preferences and account'**
  String get settingsDescription;

  /// No description provided for @hello.
  ///
  /// In en, this message translates to:
  /// **'Hello'**
  String get hello;

  /// No description provided for @howDoYouFeelToday.
  ///
  /// In en, this message translates to:
  /// **'How do you feel today?'**
  String get howDoYouFeelToday;

  /// No description provided for @user.
  ///
  /// In en, this message translates to:
  /// **'User'**
  String get user;

  /// No description provided for @memberSince.
  ///
  /// In en, this message translates to:
  /// **'Member since {date}'**
  String memberSince(String date);

  /// No description provided for @dailyCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Daily Check-in'**
  String get dailyCheckIn;

  /// No description provided for @checkIn.
  ///
  /// In en, this message translates to:
  /// **'Check-in'**
  String get checkIn;

  /// No description provided for @newCheckIn.
  ///
  /// In en, this message translates to:
  /// **'New Check-in'**
  String get newCheckIn;

  /// No description provided for @checkInSavedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'Check-in saved successfully'**
  String get checkInSavedSuccessfully;

  /// No description provided for @errorSavingCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Error saving check-in'**
  String get errorSavingCheckIn;

  /// No description provided for @emotionalState.
  ///
  /// In en, this message translates to:
  /// **'Emotional State'**
  String get emotionalState;

  /// No description provided for @health.
  ///
  /// In en, this message translates to:
  /// **'Health'**
  String get health;

  /// No description provided for @finance.
  ///
  /// In en, this message translates to:
  /// **'Finance'**
  String get finance;

  /// No description provided for @stress.
  ///
  /// In en, this message translates to:
  /// **'Stress'**
  String get stress;

  /// No description provided for @chatWithAI.
  ///
  /// In en, this message translates to:
  /// **'Chat with AI'**
  String get chatWithAI;

  /// No description provided for @clearChat.
  ///
  /// In en, this message translates to:
  /// **'Clear chat'**
  String get clearChat;

  /// No description provided for @add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add;

  /// No description provided for @addExpense.
  ///
  /// In en, this message translates to:
  /// **'Add Expense'**
  String get addExpense;

  /// No description provided for @howWasYourFinancialDay.
  ///
  /// In en, this message translates to:
  /// **'How was your financial day?'**
  String get howWasYourFinancialDay;

  /// No description provided for @didYouHaveFinancialWorriesToday.
  ///
  /// In en, this message translates to:
  /// **'Did you have financial worries today?'**
  String get didYouHaveFinancialWorriesToday;

  /// No description provided for @emailLabel.
  ///
  /// In en, this message translates to:
  /// **'Email'**
  String get emailLabel;

  /// No description provided for @registrationDate.
  ///
  /// In en, this message translates to:
  /// **'Registration Date'**
  String get registrationDate;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @appVersion.
  ///
  /// In en, this message translates to:
  /// **'Wellness App v1.0.0'**
  String get appVersion;

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @previous.
  ///
  /// In en, this message translates to:
  /// **'Previous'**
  String get previous;

  /// No description provided for @save.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// No description provided for @continueButton.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continueButton;

  /// No description provided for @back.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get back;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @amount.
  ///
  /// In en, this message translates to:
  /// **'Amount'**
  String get amount;

  /// No description provided for @category.
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category;

  /// No description provided for @food.
  ///
  /// In en, this message translates to:
  /// **'Food'**
  String get food;

  /// No description provided for @transport.
  ///
  /// In en, this message translates to:
  /// **'Transport'**
  String get transport;

  /// No description provided for @entertainment.
  ///
  /// In en, this message translates to:
  /// **'Entertainment'**
  String get entertainment;

  /// No description provided for @housing.
  ///
  /// In en, this message translates to:
  /// **'Housing'**
  String get housing;

  /// No description provided for @other.
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get other;

  /// No description provided for @generateNewInsights.
  ///
  /// In en, this message translates to:
  /// **'Generate new insights'**
  String get generateNewInsights;

  /// No description provided for @generalSummary.
  ///
  /// In en, this message translates to:
  /// **'General Summary'**
  String get generalSummary;

  /// No description provided for @averageMood.
  ///
  /// In en, this message translates to:
  /// **'Average Mood'**
  String get averageMood;

  /// No description provided for @sleepHours.
  ///
  /// In en, this message translates to:
  /// **'Sleep Hours'**
  String get sleepHours;

  /// No description provided for @stressLevel.
  ///
  /// In en, this message translates to:
  /// **'Stress Level'**
  String get stressLevel;

  /// No description provided for @expenses.
  ///
  /// In en, this message translates to:
  /// **'Expenses'**
  String get expenses;

  /// No description provided for @last30Days.
  ///
  /// In en, this message translates to:
  /// **'Last 30 days'**
  String get last30Days;

  /// No description provided for @average.
  ///
  /// In en, this message translates to:
  /// **'Average'**
  String get average;

  /// No description provided for @thisMonth.
  ///
  /// In en, this message translates to:
  /// **'This month'**
  String get thisMonth;

  /// No description provided for @recentInsights.
  ///
  /// In en, this message translates to:
  /// **'Recent Insights'**
  String get recentInsights;

  /// No description provided for @viewAll.
  ///
  /// In en, this message translates to:
  /// **'View all'**
  String get viewAll;

  /// No description provided for @noInsightsYet.
  ///
  /// In en, this message translates to:
  /// **'No insights yet'**
  String get noInsightsYet;

  /// No description provided for @noInsightsMessage.
  ///
  /// In en, this message translates to:
  /// **'Record data for a few days to receive personalized analysis'**
  String get noInsightsMessage;

  /// No description provided for @chatGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hello, I\'m your wellness assistant'**
  String get chatGreeting;

  /// No description provided for @chatDescription.
  ///
  /// In en, this message translates to:
  /// **'Ask me about your patterns, correlations or any aspect of your overall wellness'**
  String get chatDescription;

  /// No description provided for @correlations.
  ///
  /// In en, this message translates to:
  /// **'Correlations'**
  String get correlations;

  /// No description provided for @recommendations.
  ///
  /// In en, this message translates to:
  /// **'Recommendations'**
  String get recommendations;

  /// No description provided for @now.
  ///
  /// In en, this message translates to:
  /// **'Now'**
  String get now;

  /// No description provided for @generating.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generating;

  /// No description provided for @generateInsights.
  ///
  /// In en, this message translates to:
  /// **'Generate Insights'**
  String get generateInsights;

  /// No description provided for @work.
  ///
  /// In en, this message translates to:
  /// **'Work'**
  String get work;

  /// No description provided for @family.
  ///
  /// In en, this message translates to:
  /// **'Family'**
  String get family;

  /// No description provided for @money.
  ///
  /// In en, this message translates to:
  /// **'Money'**
  String get money;

  /// No description provided for @relationships.
  ///
  /// In en, this message translates to:
  /// **'Relationships'**
  String get relationships;

  /// No description provided for @time.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get time;

  /// No description provided for @future.
  ///
  /// In en, this message translates to:
  /// **'Future'**
  String get future;

  /// No description provided for @mainInsight.
  ///
  /// In en, this message translates to:
  /// **'Main Insight'**
  String get mainInsight;

  /// No description provided for @identifiedPatterns.
  ///
  /// In en, this message translates to:
  /// **'Identified Patterns'**
  String get identifiedPatterns;

  /// No description provided for @howDidYouHandleStressToday.
  ///
  /// In en, this message translates to:
  /// **'How did you handle stress today?'**
  String get howDidYouHandleStressToday;

  /// No description provided for @stressLevelTitle.
  ///
  /// In en, this message translates to:
  /// **'Stress Level'**
  String get stressLevelTitle;

  /// No description provided for @stressLevelLabel.
  ///
  /// In en, this message translates to:
  /// **'Stress Level: {level}/10'**
  String stressLevelLabel(int level);

  /// No description provided for @stressFactors.
  ///
  /// In en, this message translates to:
  /// **'Stress factors:'**
  String get stressFactors;

  /// No description provided for @minutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String minutesAgo(int minutes);

  /// No description provided for @hoursAgo.
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String hoursAgo(int hours);

  /// No description provided for @moodLevel.
  ///
  /// In en, this message translates to:
  /// **'Mood level: {level}/10'**
  String moodLevel(int level);

  /// No description provided for @predominantEmotions.
  ///
  /// In en, this message translates to:
  /// **'Predominant emotions:'**
  String get predominantEmotions;

  /// No description provided for @joy.
  ///
  /// In en, this message translates to:
  /// **'😊 Joy'**
  String get joy;

  /// No description provided for @sadness.
  ///
  /// In en, this message translates to:
  /// **'😢 Sadness'**
  String get sadness;

  /// No description provided for @anxiety.
  ///
  /// In en, this message translates to:
  /// **'😰 Anxiety'**
  String get anxiety;

  /// No description provided for @anger.
  ///
  /// In en, this message translates to:
  /// **'😡 Anger'**
  String get anger;

  /// No description provided for @calm.
  ///
  /// In en, this message translates to:
  /// **'😌 Calm'**
  String get calm;

  /// No description provided for @tired.
  ///
  /// In en, this message translates to:
  /// **'😴 Tired'**
  String get tired;

  /// No description provided for @gratitude.
  ///
  /// In en, this message translates to:
  /// **'🤗 Gratitude'**
  String get gratitude;

  /// No description provided for @frustration.
  ///
  /// In en, this message translates to:
  /// **'😔 Frustration'**
  String get frustration;

  /// No description provided for @additionalNotes.
  ///
  /// In en, this message translates to:
  /// **'Additional notes (optional)'**
  String get additionalNotes;

  /// No description provided for @additionalNotesHint.
  ///
  /// In en, this message translates to:
  /// **'What significant events happened today?'**
  String get additionalNotesHint;

  /// No description provided for @howDidYouTakeCareOfYourBodyToday.
  ///
  /// In en, this message translates to:
  /// **'How did you take care of your body today?'**
  String get howDidYouTakeCareOfYourBodyToday;

  /// No description provided for @sleepHoursLabel.
  ///
  /// In en, this message translates to:
  /// **'Sleep hours: {hours}h'**
  String sleepHoursLabel(String hours);

  /// No description provided for @exerciseMinutes.
  ///
  /// In en, this message translates to:
  /// **'Exercise minutes: {minutes} min'**
  String exerciseMinutes(int minutes);

  /// No description provided for @nutrition.
  ///
  /// In en, this message translates to:
  /// **'Nutrition:'**
  String get nutrition;

  /// No description provided for @healthy.
  ///
  /// In en, this message translates to:
  /// **'🥗 Healthy'**
  String get healthy;

  /// No description provided for @processed.
  ///
  /// In en, this message translates to:
  /// **'🍔 Processed'**
  String get processed;

  /// No description provided for @sweets.
  ///
  /// In en, this message translates to:
  /// **'🍰 Sweets'**
  String get sweets;

  /// No description provided for @dailyRecommendation.
  ///
  /// In en, this message translates to:
  /// **'Daily Recommendation'**
  String get dailyRecommendation;

  /// No description provided for @recordYourCurrentState.
  ///
  /// In en, this message translates to:
  /// **'Record your current state to receive personalized recommendations'**
  String get recordYourCurrentState;

  /// No description provided for @doCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Do Check-in'**
  String get doCheckIn;

  /// No description provided for @writeYourMessage.
  ///
  /// In en, this message translates to:
  /// **'Write your message...'**
  String get writeYourMessage;

  /// No description provided for @todaysExpenses.
  ///
  /// In en, this message translates to:
  /// **'Today\'s expenses:'**
  String get todaysExpenses;

  /// No description provided for @noExpensesRecordedToday.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t recorded any expenses today'**
  String get noExpensesRecordedToday;

  /// No description provided for @impact.
  ///
  /// In en, this message translates to:
  /// **'Impact: {impact}'**
  String impact(String impact);

  /// No description provided for @errorRegistering.
  ///
  /// In en, this message translates to:
  /// **'Error registering'**
  String get errorRegistering;

  /// No description provided for @high.
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get high;

  /// No description provided for @medium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get medium;

  /// No description provided for @low.
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get low;

  /// No description provided for @goals.
  ///
  /// In en, this message translates to:
  /// **'Goals'**
  String get goals;

  /// No description provided for @habits.
  ///
  /// In en, this message translates to:
  /// **'Habits'**
  String get habits;

  /// No description provided for @badges.
  ///
  /// In en, this message translates to:
  /// **'Badges'**
  String get badges;

  /// No description provided for @myGoals.
  ///
  /// In en, this message translates to:
  /// **'My Goals'**
  String get myGoals;

  /// No description provided for @myHabits.
  ///
  /// In en, this message translates to:
  /// **'My Habits'**
  String get myHabits;

  /// No description provided for @myBadges.
  ///
  /// In en, this message translates to:
  /// **'My Badges'**
  String get myBadges;

  /// No description provided for @createGoal.
  ///
  /// In en, this message translates to:
  /// **'Create Goal'**
  String get createGoal;

  /// No description provided for @createHabit.
  ///
  /// In en, this message translates to:
  /// **'Create Habit'**
  String get createHabit;

  /// No description provided for @goalTitle.
  ///
  /// In en, this message translates to:
  /// **'Goal title'**
  String get goalTitle;

  /// No description provided for @habitName.
  ///
  /// In en, this message translates to:
  /// **'Habit name'**
  String get habitName;

  /// No description provided for @description.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get description;

  /// No description provided for @targetValue.
  ///
  /// In en, this message translates to:
  /// **'Target value'**
  String get targetValue;

  /// No description provided for @unit.
  ///
  /// In en, this message translates to:
  /// **'Unit'**
  String get unit;

  /// No description provided for @frequency.
  ///
  /// In en, this message translates to:
  /// **'Frequency'**
  String get frequency;

  /// No description provided for @daily.
  ///
  /// In en, this message translates to:
  /// **'Daily'**
  String get daily;

  /// No description provided for @weekly.
  ///
  /// In en, this message translates to:
  /// **'Weekly'**
  String get weekly;

  /// No description provided for @monthly.
  ///
  /// In en, this message translates to:
  /// **'Monthly'**
  String get monthly;

  /// No description provided for @type.
  ///
  /// In en, this message translates to:
  /// **'Type'**
  String get type;

  /// No description provided for @sleep.
  ///
  /// In en, this message translates to:
  /// **'Sleep'**
  String get sleep;

  /// No description provided for @exercise.
  ///
  /// In en, this message translates to:
  /// **'Exercise'**
  String get exercise;

  /// No description provided for @mood.
  ///
  /// In en, this message translates to:
  /// **'Mood'**
  String get mood;

  /// No description provided for @custom.
  ///
  /// In en, this message translates to:
  /// **'Custom'**
  String get custom;

  /// No description provided for @meditation.
  ///
  /// In en, this message translates to:
  /// **'Meditation'**
  String get meditation;

  /// No description provided for @reading.
  ///
  /// In en, this message translates to:
  /// **'Reading'**
  String get reading;

  /// No description provided for @water.
  ///
  /// In en, this message translates to:
  /// **'Water'**
  String get water;

  /// No description provided for @streak.
  ///
  /// In en, this message translates to:
  /// **'Streak'**
  String get streak;

  /// No description provided for @currentStreak.
  ///
  /// In en, this message translates to:
  /// **'Current streak'**
  String get currentStreak;

  /// No description provided for @longestStreak.
  ///
  /// In en, this message translates to:
  /// **'Longest streak'**
  String get longestStreak;

  /// No description provided for @days.
  ///
  /// In en, this message translates to:
  /// **'days'**
  String get days;

  /// No description provided for @complete.
  ///
  /// In en, this message translates to:
  /// **'Complete'**
  String get complete;

  /// No description provided for @completed.
  ///
  /// In en, this message translates to:
  /// **'Completed'**
  String get completed;

  /// No description provided for @active.
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// No description provided for @paused.
  ///
  /// In en, this message translates to:
  /// **'Paused'**
  String get paused;

  /// No description provided for @archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get archived;

  /// No description provided for @noGoals.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have goals yet'**
  String get noGoals;

  /// No description provided for @noGoalsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first goal to start your wellness journey'**
  String get noGoalsMessage;

  /// No description provided for @noHabits.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have habits yet'**
  String get noHabits;

  /// No description provided for @noHabitsMessage.
  ///
  /// In en, this message translates to:
  /// **'Create your first habit to build healthy routines'**
  String get noHabitsMessage;

  /// No description provided for @noBadges.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t earned badges yet'**
  String get noBadges;

  /// No description provided for @noBadgesMessage.
  ///
  /// In en, this message translates to:
  /// **'Complete goals and maintain streaks to earn badges'**
  String get noBadgesMessage;

  /// No description provided for @addGoal.
  ///
  /// In en, this message translates to:
  /// **'Add Goal'**
  String get addGoal;

  /// No description provided for @addHabit.
  ///
  /// In en, this message translates to:
  /// **'Add Habit'**
  String get addHabit;

  /// No description provided for @editGoal.
  ///
  /// In en, this message translates to:
  /// **'Edit Goal'**
  String get editGoal;

  /// No description provided for @editHabit.
  ///
  /// In en, this message translates to:
  /// **'Edit Habit'**
  String get editHabit;

  /// No description provided for @deleteGoal.
  ///
  /// In en, this message translates to:
  /// **'Delete Goal'**
  String get deleteGoal;

  /// No description provided for @deleteHabit.
  ///
  /// In en, this message translates to:
  /// **'Delete Habit'**
  String get deleteHabit;

  /// No description provided for @deleteGoalConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this goal?'**
  String get deleteGoalConfirmation;

  /// No description provided for @deleteHabitConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this habit?'**
  String get deleteHabitConfirmation;

  /// No description provided for @reminder.
  ///
  /// In en, this message translates to:
  /// **'Reminder'**
  String get reminder;

  /// No description provided for @setReminder.
  ///
  /// In en, this message translates to:
  /// **'Set reminder'**
  String get setReminder;

  /// No description provided for @reminderTime.
  ///
  /// In en, this message translates to:
  /// **'Reminder time'**
  String get reminderTime;

  /// No description provided for @goalCompleted.
  ///
  /// In en, this message translates to:
  /// **'Goal completed!'**
  String get goalCompleted;

  /// No description provided for @habitCompleted.
  ///
  /// In en, this message translates to:
  /// **'Habit completed!'**
  String get habitCompleted;

  /// No description provided for @streakMilestone.
  ///
  /// In en, this message translates to:
  /// **'{days} day streak!'**
  String streakMilestone(int days);

  /// No description provided for @newBadgeEarned.
  ///
  /// In en, this message translates to:
  /// **'New badge unlocked!'**
  String get newBadgeEarned;

  /// No description provided for @hours.
  ///
  /// In en, this message translates to:
  /// **'hours'**
  String get hours;

  /// No description provided for @times.
  ///
  /// In en, this message translates to:
  /// **'times'**
  String get times;

  /// No description provided for @perWeek.
  ///
  /// In en, this message translates to:
  /// **'per week'**
  String get perWeek;

  /// No description provided for @perMonth.
  ///
  /// In en, this message translates to:
  /// **'per month'**
  String get perMonth;

  /// No description provided for @routines.
  ///
  /// In en, this message translates to:
  /// **'Routines'**
  String get routines;

  /// No description provided for @routinesAndExercises.
  ///
  /// In en, this message translates to:
  /// **'Routines and Exercises'**
  String get routinesAndExercises;

  /// No description provided for @breathing.
  ///
  /// In en, this message translates to:
  /// **'Breathing'**
  String get breathing;

  /// No description provided for @exerciseRoutines.
  ///
  /// In en, this message translates to:
  /// **'Exercise Routines'**
  String get exerciseRoutines;

  /// No description provided for @stressManagement.
  ///
  /// In en, this message translates to:
  /// **'Stress Management'**
  String get stressManagement;

  /// No description provided for @noRoutinesYet.
  ///
  /// In en, this message translates to:
  /// **'No routines available yet'**
  String get noRoutinesYet;

  /// No description provided for @benefits.
  ///
  /// In en, this message translates to:
  /// **'Benefits'**
  String get benefits;

  /// No description provided for @exercises.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercises;

  /// No description provided for @difficulty.
  ///
  /// In en, this message translates to:
  /// **'Difficulty'**
  String get difficulty;

  /// No description provided for @minutes.
  ///
  /// In en, this message translates to:
  /// **'minutes'**
  String get minutes;

  /// No description provided for @startRoutine.
  ///
  /// In en, this message translates to:
  /// **'Start Routine'**
  String get startRoutine;

  /// No description provided for @routineCompleted.
  ///
  /// In en, this message translates to:
  /// **'Routine Completed!'**
  String get routineCompleted;

  /// No description provided for @routineCompletedSuccessfully.
  ///
  /// In en, this message translates to:
  /// **'You have successfully completed the routine'**
  String get routineCompletedSuccessfully;

  /// No description provided for @errorSavingRoutine.
  ///
  /// In en, this message translates to:
  /// **'Error saving routine'**
  String get errorSavingRoutine;

  /// No description provided for @exitRoutine.
  ///
  /// In en, this message translates to:
  /// **'Exit Routine'**
  String get exitRoutine;

  /// No description provided for @exitRoutineConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to exit? Your progress will not be saved.'**
  String get exitRoutineConfirmation;

  /// No description provided for @exit.
  ///
  /// In en, this message translates to:
  /// **'Exit'**
  String get exit;

  /// No description provided for @breathingAndMeditation.
  ///
  /// In en, this message translates to:
  /// **'Breathing and Meditation'**
  String get breathingAndMeditation;

  /// No description provided for @suggestedRoutines.
  ///
  /// In en, this message translates to:
  /// **'Suggested Routines'**
  String get suggestedRoutines;

  /// No description provided for @basedOnYourCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Based on your check-in today'**
  String get basedOnYourCheckIn;

  /// No description provided for @completeRoutineFromCheckIn.
  ///
  /// In en, this message translates to:
  /// **'Complete Routine from Check-in'**
  String get completeRoutineFromCheckIn;

  /// No description provided for @viewRoutines.
  ///
  /// In en, this message translates to:
  /// **'View Routines'**
  String get viewRoutines;

  /// No description provided for @viewAllRoutines.
  ///
  /// In en, this message translates to:
  /// **'View All Routines'**
  String get viewAllRoutines;

  /// No description provided for @exercisesDescription.
  ///
  /// In en, this message translates to:
  /// **'Guided breathing, meditation exercises and more'**
  String get exercisesDescription;

  /// No description provided for @exerciseDisclaimer.
  ///
  /// In en, this message translates to:
  /// **'Legal Notice'**
  String get exerciseDisclaimer;

  /// No description provided for @exerciseDisclaimerText.
  ///
  /// In en, this message translates to:
  /// **'The exercises and techniques presented in this application are in the public domain and have been obtained from sources available on the internet. This application only provides access to this information and is not responsible for the use made of these exercises. Always consult with a healthcare professional before starting any exercise routine or breathing technique, especially if you have pre-existing medical conditions.'**
  String get exerciseDisclaimerText;

  /// No description provided for @enableVoiceInstructions.
  ///
  /// In en, this message translates to:
  /// **'Enable voice instructions'**
  String get enableVoiceInstructions;

  /// No description provided for @disableVoiceInstructions.
  ///
  /// In en, this message translates to:
  /// **'Disable voice instructions'**
  String get disableVoiceInstructions;

  /// No description provided for @community.
  ///
  /// In en, this message translates to:
  /// **'Community'**
  String get community;

  /// No description provided for @feed.
  ///
  /// In en, this message translates to:
  /// **'Feed'**
  String get feed;

  /// No description provided for @groups.
  ///
  /// In en, this message translates to:
  /// **'Groups'**
  String get groups;

  /// No description provided for @challenges.
  ///
  /// In en, this message translates to:
  /// **'Challenges'**
  String get challenges;

  /// No description provided for @delete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// No description provided for @justNow.
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get justNow;

  /// No description provided for @daysAgo.
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String daysAgo(int days);

  /// No description provided for @members.
  ///
  /// In en, this message translates to:
  /// **'members'**
  String get members;

  /// No description provided for @join.
  ///
  /// In en, this message translates to:
  /// **'Join'**
  String get join;

  /// No description provided for @leave.
  ///
  /// In en, this message translates to:
  /// **'Leave'**
  String get leave;

  /// No description provided for @fitness.
  ///
  /// In en, this message translates to:
  /// **'Fitness'**
  String get fitness;

  /// No description provided for @mindfulness.
  ///
  /// In en, this message translates to:
  /// **'Mindfulness'**
  String get mindfulness;

  /// No description provided for @general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get general;

  /// No description provided for @daysRemaining.
  ///
  /// In en, this message translates to:
  /// **'{days} days left'**
  String daysRemaining(int days);

  /// No description provided for @target.
  ///
  /// In en, this message translates to:
  /// **'Target'**
  String get target;

  /// No description provided for @yourProgress.
  ///
  /// In en, this message translates to:
  /// **'Your Progress'**
  String get yourProgress;

  /// No description provided for @joinChallenge.
  ///
  /// In en, this message translates to:
  /// **'Join Challenge'**
  String get joinChallenge;

  /// No description provided for @leaderboard.
  ///
  /// In en, this message translates to:
  /// **'Leaderboard'**
  String get leaderboard;

  /// No description provided for @participants.
  ///
  /// In en, this message translates to:
  /// **'participants'**
  String get participants;

  /// No description provided for @shareAchievement.
  ///
  /// In en, this message translates to:
  /// **'Share Achievement'**
  String get shareAchievement;

  /// No description provided for @createPost.
  ///
  /// In en, this message translates to:
  /// **'Create Post'**
  String get createPost;

  /// No description provided for @createGroup.
  ///
  /// In en, this message translates to:
  /// **'Create Group'**
  String get createGroup;

  /// No description provided for @joinGroup.
  ///
  /// In en, this message translates to:
  /// **'Join Group'**
  String get joinGroup;

  /// No description provided for @leaveGroup.
  ///
  /// In en, this message translates to:
  /// **'Leave Group'**
  String get leaveGroup;

  /// No description provided for @myGroups.
  ///
  /// In en, this message translates to:
  /// **'My Groups'**
  String get myGroups;

  /// No description provided for @suggestedGroups.
  ///
  /// In en, this message translates to:
  /// **'Suggested Groups'**
  String get suggestedGroups;

  /// No description provided for @noPostsYet.
  ///
  /// In en, this message translates to:
  /// **'No posts yet'**
  String get noPostsYet;

  /// No description provided for @beFirstToPost.
  ///
  /// In en, this message translates to:
  /// **'Be the first to post!'**
  String get beFirstToPost;

  /// No description provided for @beFirstToShare.
  ///
  /// In en, this message translates to:
  /// **'Be the first to share an achievement!'**
  String get beFirstToShare;

  /// No description provided for @shareWithGroup.
  ///
  /// In en, this message translates to:
  /// **'Share with {groupName}'**
  String shareWithGroup(String groupName);

  /// No description provided for @whatsOnYourMind.
  ///
  /// In en, this message translates to:
  /// **'What\'s on your mind?'**
  String get whatsOnYourMind;

  /// No description provided for @shareYourProgress.
  ///
  /// In en, this message translates to:
  /// **'Share your progress, achievements or thoughts...'**
  String get shareYourProgress;

  /// No description provided for @contentTooShort.
  ///
  /// In en, this message translates to:
  /// **'Content must be at least 3 characters'**
  String get contentTooShort;

  /// No description provided for @imagesComingSoon.
  ///
  /// In en, this message translates to:
  /// **'Image upload coming soon'**
  String get imagesComingSoon;

  /// No description provided for @postCreated.
  ///
  /// In en, this message translates to:
  /// **'Post created!'**
  String get postCreated;

  /// No description provided for @errorCreatingPost.
  ///
  /// In en, this message translates to:
  /// **'Error creating post'**
  String get errorCreatingPost;

  /// No description provided for @deletePostConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this post?'**
  String get deletePostConfirmation;

  /// No description provided for @deletePost.
  ///
  /// In en, this message translates to:
  /// **'Delete Post'**
  String get deletePost;

  /// No description provided for @chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get chat;

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @noGroupsYet.
  ///
  /// In en, this message translates to:
  /// **'You haven\'t joined any groups'**
  String get noGroupsYet;

  /// No description provided for @findGroups.
  ///
  /// In en, this message translates to:
  /// **'Find groups that match your goals'**
  String get findGroups;

  /// No description provided for @noChallengesActive.
  ///
  /// In en, this message translates to:
  /// **'No active challenges'**
  String get noChallengesActive;

  /// No description provided for @checkBackSoon.
  ///
  /// In en, this message translates to:
  /// **'Check back soon for new challenges!'**
  String get checkBackSoon;

  /// No description provided for @like.
  ///
  /// In en, this message translates to:
  /// **'Like'**
  String get like;

  /// No description provided for @comment.
  ///
  /// In en, this message translates to:
  /// **'Comment'**
  String get comment;

  /// No description provided for @comments.
  ///
  /// In en, this message translates to:
  /// **'Comments'**
  String get comments;

  /// No description provided for @writeComment.
  ///
  /// In en, this message translates to:
  /// **'Write a comment...'**
  String get writeComment;

  /// No description provided for @postShared.
  ///
  /// In en, this message translates to:
  /// **'Achievement shared!'**
  String get postShared;

  /// No description provided for @groupJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined the group!'**
  String get groupJoined;

  /// No description provided for @groupLeft.
  ///
  /// In en, this message translates to:
  /// **'You left the group'**
  String get groupLeft;

  /// No description provided for @challengeJoined.
  ///
  /// In en, this message translates to:
  /// **'You joined the challenge!'**
  String get challengeJoined;

  /// No description provided for @searchGroups.
  ///
  /// In en, this message translates to:
  /// **'Search groups...'**
  String get searchGroups;

  /// No description provided for @rank.
  ///
  /// In en, this message translates to:
  /// **'Rank'**
  String get rank;

  /// No description provided for @progress.
  ///
  /// In en, this message translates to:
  /// **'Progress'**
  String get progress;

  /// No description provided for @weeklyChallenge.
  ///
  /// In en, this message translates to:
  /// **'Weekly Challenge'**
  String get weeklyChallenge;

  /// No description provided for @activeChallenges.
  ///
  /// In en, this message translates to:
  /// **'Active Challenges'**
  String get activeChallenges;

  /// No description provided for @groupChat.
  ///
  /// In en, this message translates to:
  /// **'Group Chat'**
  String get groupChat;

  /// No description provided for @sendMessage.
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get sendMessage;

  /// No description provided for @typeMessage.
  ///
  /// In en, this message translates to:
  /// **'Type a message...'**
  String get typeMessage;

  /// No description provided for @groupName.
  ///
  /// In en, this message translates to:
  /// **'Group Name'**
  String get groupName;

  /// No description provided for @publicGroup.
  ///
  /// In en, this message translates to:
  /// **'Public Group'**
  String get publicGroup;

  /// No description provided for @publicGroupDescription.
  ///
  /// In en, this message translates to:
  /// **'Public groups can be found by other users'**
  String get publicGroupDescription;

  /// No description provided for @createChallenge.
  ///
  /// In en, this message translates to:
  /// **'Create Challenge'**
  String get createChallenge;

  /// No description provided for @challengeCreated.
  ///
  /// In en, this message translates to:
  /// **'Challenge created!'**
  String get challengeCreated;

  /// No description provided for @errorCreatingChallenge.
  ///
  /// In en, this message translates to:
  /// **'Error creating challenge'**
  String get errorCreatingChallenge;

  /// No description provided for @errorCreatingGroup.
  ///
  /// In en, this message translates to:
  /// **'Error creating group'**
  String get errorCreatingGroup;

  /// No description provided for @groupCreated.
  ///
  /// In en, this message translates to:
  /// **'Group created!'**
  String get groupCreated;

  /// No description provided for @steps.
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get steps;

  /// No description provided for @savings.
  ///
  /// In en, this message translates to:
  /// **'Savings'**
  String get savings;

  /// No description provided for @hydration.
  ///
  /// In en, this message translates to:
  /// **'Hydration'**
  String get hydration;

  /// No description provided for @welcomeToGroup.
  ///
  /// In en, this message translates to:
  /// **'Welcome to the group!'**
  String get welcomeToGroup;

  /// No description provided for @emergencyMode.
  ///
  /// In en, this message translates to:
  /// **'Crisis/Emergency Mode'**
  String get emergencyMode;

  /// No description provided for @emergencyButton.
  ///
  /// In en, this message translates to:
  /// **'Emergency Button'**
  String get emergencyButton;

  /// No description provided for @emergencyButtonDescription.
  ///
  /// In en, this message translates to:
  /// **'Press to call emergency services and notify your emergency contact'**
  String get emergencyButtonDescription;

  /// No description provided for @callEmergency.
  ///
  /// In en, this message translates to:
  /// **'Call Emergency'**
  String get callEmergency;

  /// No description provided for @emergencyActionTriggered.
  ///
  /// In en, this message translates to:
  /// **'Emergency call initiated and SMS sent to your emergency contact'**
  String get emergencyActionTriggered;

  /// No description provided for @emergencyActionError.
  ///
  /// In en, this message translates to:
  /// **'Error triggering emergency action. Please try again.'**
  String get emergencyActionError;

  /// No description provided for @emergencyResources.
  ///
  /// In en, this message translates to:
  /// **'Emergency Resources'**
  String get emergencyResources;

  /// No description provided for @nationalSuicidePrevention.
  ///
  /// In en, this message translates to:
  /// **'National Suicide Prevention Lifeline'**
  String get nationalSuicidePrevention;

  /// No description provided for @nationalSuicidePreventionDescription.
  ///
  /// In en, this message translates to:
  /// **'24/7 mental health crisis helpline'**
  String get nationalSuicidePreventionDescription;

  /// No description provided for @crisisTextLine.
  ///
  /// In en, this message translates to:
  /// **'Crisis Text Line'**
  String get crisisTextLine;

  /// No description provided for @crisisTextLineDescription.
  ///
  /// In en, this message translates to:
  /// **'Text HOME to 741741 for text support'**
  String get crisisTextLineDescription;

  /// No description provided for @mentalHealthHotline.
  ///
  /// In en, this message translates to:
  /// **'Mental Health Hotline'**
  String get mentalHealthHotline;

  /// No description provided for @mentalHealthHotlineDescription.
  ///
  /// In en, this message translates to:
  /// **'Mental health and substance abuse helpline'**
  String get mentalHealthHotlineDescription;

  /// No description provided for @personalizedActionPlan.
  ///
  /// In en, this message translates to:
  /// **'Personalized Action Plan'**
  String get personalizedActionPlan;

  /// No description provided for @refresh.
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get refresh;

  /// No description provided for @noActionPlanAvailable.
  ///
  /// In en, this message translates to:
  /// **'No action plan available'**
  String get noActionPlanAvailable;

  /// No description provided for @errorGeneratingActionPlan.
  ///
  /// In en, this message translates to:
  /// **'Error generating action plan'**
  String get errorGeneratingActionPlan;

  /// No description provided for @emergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'Emergency Contacts'**
  String get emergencyContacts;

  /// No description provided for @addContact.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get addContact;

  /// No description provided for @noEmergencyContacts.
  ///
  /// In en, this message translates to:
  /// **'You don\'t have any emergency contacts configured'**
  String get noEmergencyContacts;

  /// No description provided for @addFirstContact.
  ///
  /// In en, this message translates to:
  /// **'Add First Contact'**
  String get addFirstContact;

  /// No description provided for @addEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Add Emergency Contact'**
  String get addEmergencyContact;

  /// No description provided for @editEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Edit Emergency Contact'**
  String get editEmergencyContact;

  /// No description provided for @deleteEmergencyContact.
  ///
  /// In en, this message translates to:
  /// **'Delete Emergency Contact'**
  String get deleteEmergencyContact;

  /// No description provided for @deleteEmergencyContactConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete this emergency contact?'**
  String get deleteEmergencyContactConfirmation;

  /// No description provided for @contactNameHint.
  ///
  /// In en, this message translates to:
  /// **'Contact name'**
  String get contactNameHint;

  /// No description provided for @phoneNumber.
  ///
  /// In en, this message translates to:
  /// **'Phone Number'**
  String get phoneNumber;

  /// No description provided for @relationship.
  ///
  /// In en, this message translates to:
  /// **'Relationship'**
  String get relationship;

  /// No description provided for @relationshipHint.
  ///
  /// In en, this message translates to:
  /// **'E.g: Family, Friend, Therapist'**
  String get relationshipHint;

  /// No description provided for @setAsPrimary.
  ///
  /// In en, this message translates to:
  /// **'Set as primary'**
  String get setAsPrimary;

  /// No description provided for @primary.
  ///
  /// In en, this message translates to:
  /// **'Primary'**
  String get primary;

  /// No description provided for @edit.
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// No description provided for @errorCallingContact.
  ///
  /// In en, this message translates to:
  /// **'Error calling contact'**
  String get errorCallingContact;

  /// No description provided for @customEmergencyNumber.
  ///
  /// In en, this message translates to:
  /// **'Custom Emergency Number'**
  String get customEmergencyNumber;

  /// No description provided for @customEmergencyNumberDescription.
  ///
  /// In en, this message translates to:
  /// **'You can configure a custom emergency number that will be displayed on the main button.'**
  String get customEmergencyNumberDescription;

  /// No description provided for @addCustomNumber.
  ///
  /// In en, this message translates to:
  /// **'Add Custom Number'**
  String get addCustomNumber;

  /// No description provided for @configuredNumber.
  ///
  /// In en, this message translates to:
  /// **'Configured number:'**
  String get configuredNumber;

  /// No description provided for @enterCustomEmergencyNumber.
  ///
  /// In en, this message translates to:
  /// **'Enter the emergency number you want to use. This number will be displayed on the main emergency button.'**
  String get enterCustomEmergencyNumber;

  /// No description provided for @customNumberLabel.
  ///
  /// In en, this message translates to:
  /// **'Emergency number'**
  String get customNumberLabel;

  /// No description provided for @customNumberHint.
  ///
  /// In en, this message translates to:
  /// **'911, 112, etc.'**
  String get customNumberHint;

  /// No description provided for @removeCustomNumber.
  ///
  /// In en, this message translates to:
  /// **'Remove Custom Number'**
  String get removeCustomNumber;

  /// No description provided for @removeCustomNumberConfirmation.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to remove your custom emergency number? The default number for your country will be used.'**
  String get removeCustomNumberConfirmation;

  /// No description provided for @personalizedNumber.
  ///
  /// In en, this message translates to:
  /// **'Personalized number'**
  String get personalizedNumber;

  /// No description provided for @smartReminders.
  ///
  /// In en, this message translates to:
  /// **'Smart Reminders'**
  String get smartReminders;

  /// No description provided for @smartRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Contextual reminders based on your patterns and wellness state'**
  String get smartRemindersDescription;

  /// No description provided for @enableSmartReminders.
  ///
  /// In en, this message translates to:
  /// **'Enable Smart Reminders'**
  String get enableSmartReminders;

  /// No description provided for @contextualReminders.
  ///
  /// In en, this message translates to:
  /// **'Contextual Reminders'**
  String get contextualReminders;

  /// No description provided for @contextualRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders after stressful days or when we detect patterns'**
  String get contextualRemindersDescription;

  /// No description provided for @hydrationReminders.
  ///
  /// In en, this message translates to:
  /// **'Hydration Reminders'**
  String get hydrationReminders;

  /// No description provided for @hydrationRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Receive reminders every 2 hours to stay hydrated'**
  String get hydrationRemindersDescription;

  /// No description provided for @restReminders.
  ///
  /// In en, this message translates to:
  /// **'Rest Reminders'**
  String get restReminders;

  /// No description provided for @restRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders to relax and prepare for rest'**
  String get restRemindersDescription;

  /// No description provided for @patternBasedReminders.
  ///
  /// In en, this message translates to:
  /// **'Pattern-Based Reminders'**
  String get patternBasedReminders;

  /// No description provided for @patternBasedRemindersDescription.
  ///
  /// In en, this message translates to:
  /// **'Reminders based on patterns detected in your data'**
  String get patternBasedRemindersDescription;

  /// No description provided for @remindersEnabled.
  ///
  /// In en, this message translates to:
  /// **'Reminders enabled'**
  String get remindersEnabled;

  /// No description provided for @remindersDisabled.
  ///
  /// In en, this message translates to:
  /// **'Reminders disabled'**
  String get remindersDisabled;

  /// No description provided for @riskAlerts.
  ///
  /// In en, this message translates to:
  /// **'Risk Alerts'**
  String get riskAlerts;

  /// No description provided for @riskAlertsDescription.
  ///
  /// In en, this message translates to:
  /// **'Automatically send alerts to your emergency contact when risk factors are detected (extreme stress, very low mood, etc.)'**
  String get riskAlertsDescription;

  /// No description provided for @enableRiskAlerts.
  ///
  /// In en, this message translates to:
  /// **'Enable Risk Alerts'**
  String get enableRiskAlerts;

  /// No description provided for @riskAlertSent.
  ///
  /// In en, this message translates to:
  /// **'Risk alert sent to your emergency contact'**
  String get riskAlertSent;

  /// No description provided for @noEmergencyContactConfigured.
  ///
  /// In en, this message translates to:
  /// **'No emergency contact configured. Set one up in the emergency page to receive alerts.'**
  String get noEmergencyContactConfigured;

  /// No description provided for @backgroundNotifications.
  ///
  /// In en, this message translates to:
  /// **'Background Notifications'**
  String get backgroundNotifications;

  /// No description provided for @backgroundNotificationsDescription.
  ///
  /// In en, this message translates to:
  /// **'Configure permissions for notifications to work when the app is closed'**
  String get backgroundNotificationsDescription;

  /// No description provided for @allPermissionsGranted.
  ///
  /// In en, this message translates to:
  /// **'All permissions granted'**
  String get allPermissionsGranted;

  /// No description provided for @notificationsWillWorkInBackground.
  ///
  /// In en, this message translates to:
  /// **'Notifications will work even when the app is closed'**
  String get notificationsWillWorkInBackground;

  /// No description provided for @exactAlarmPermission.
  ///
  /// In en, this message translates to:
  /// **'Exact Alarm Permission'**
  String get exactAlarmPermission;

  /// No description provided for @exactAlarmPermissionDescription.
  ///
  /// In en, this message translates to:
  /// **'Required for notifications at exact times'**
  String get exactAlarmPermissionDescription;

  /// No description provided for @permissionRequested.
  ///
  /// In en, this message translates to:
  /// **'Permission requested. Please grant it in settings if prompted.'**
  String get permissionRequested;

  /// No description provided for @enable.
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// No description provided for @batteryOptimization.
  ///
  /// In en, this message translates to:
  /// **'Battery Optimization'**
  String get batteryOptimization;

  /// No description provided for @batteryOptimizationDescription.
  ///
  /// In en, this message translates to:
  /// **'Disable battery optimization so notifications are not blocked'**
  String get batteryOptimizationDescription;

  /// No description provided for @configure.
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get configure;

  /// No description provided for @welcomeToWellness.
  ///
  /// In en, this message translates to:
  /// **'Welcome to Wellness App'**
  String get welcomeToWellness;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Your journey to integral wellness'**
  String get welcomeSubtitle;

  /// No description provided for @emotionalWellness.
  ///
  /// In en, this message translates to:
  /// **'Emotional Wellness'**
  String get emotionalWellness;

  /// No description provided for @emotionalWellnessDescription.
  ///
  /// In en, this message translates to:
  /// **'Record your daily emotions and track your mood to better understand your emotional patterns.'**
  String get emotionalWellnessDescription;

  /// No description provided for @physicalWellness.
  ///
  /// In en, this message translates to:
  /// **'Physical Wellness'**
  String get physicalWellness;

  /// No description provided for @physicalWellnessDescription.
  ///
  /// In en, this message translates to:
  /// **'Monitor your sleep, exercise, and nutrition to maintain a healthy and balanced lifestyle.'**
  String get physicalWellnessDescription;

  /// No description provided for @financialWellness.
  ///
  /// In en, this message translates to:
  /// **'Financial Wellness'**
  String get financialWellness;

  /// No description provided for @financialWellnessDescription.
  ///
  /// In en, this message translates to:
  /// **'Keep track of your expenses and financial concerns for greater control and economic peace of mind.'**
  String get financialWellnessDescription;

  /// No description provided for @stressManagementDescription.
  ///
  /// In en, this message translates to:
  /// **'Identify your stress factors and learn techniques to manage them effectively.'**
  String get stressManagementDescription;

  /// No description provided for @getStarted.
  ///
  /// In en, this message translates to:
  /// **'Get Started'**
  String get getStarted;

  /// No description provided for @skip.
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// No description provided for @today.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get yesterday;

  /// No description provided for @noNotifications.
  ///
  /// In en, this message translates to:
  /// **'No notifications'**
  String get noNotifications;

  /// No description provided for @markAllAsRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all as read'**
  String get markAllAsRead;

  /// No description provided for @allNotificationsMarkedAsRead.
  ///
  /// In en, this message translates to:
  /// **'All notifications marked as read'**
  String get allNotificationsMarkedAsRead;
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
      <String>['en', 'es'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
  }

  throw FlutterError(
      'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
      'an issue with the localizations generation tool. Please file an issue '
      'on GitHub with a reproducible sample app and the gen-l10n configuration '
      'that was used.');
}
