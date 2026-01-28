// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appName => 'Wellness';

  @override
  String get appSlogan => 'Balance in every step';

  @override
  String get appTagline => 'Your journey to wellness';

  @override
  String get welcome => 'Welcome';

  @override
  String get email => 'Email';

  @override
  String get password => 'Password';

  @override
  String get confirmPassword => 'Confirm Password';

  @override
  String get fullName => 'Full Name';

  @override
  String get name => 'Name';

  @override
  String get login => 'Login';

  @override
  String get signIn => 'Sign In';

  @override
  String get register => 'Register';

  @override
  String get signUp => 'Sign Up';

  @override
  String get createAccount => 'Create Account';

  @override
  String get beginYourJourney => 'Begin your journey to wellness';

  @override
  String get forgotPassword => 'Forgot Password?';

  @override
  String get resetPassword => 'Reset Password';

  @override
  String get resetPasswordMessage =>
      'Enter your email and we\'ll send you a link to reset your password';

  @override
  String get send => 'Send';

  @override
  String get cancel => 'Cancel';

  @override
  String get dontHaveAccount => 'Don\'t have an account? ';

  @override
  String get alreadyHaveAccount => 'Already have an account? ';

  @override
  String get home => 'Home';

  @override
  String get insights => 'Insights';

  @override
  String get profile => 'Profile';

  @override
  String get yourSummary => 'Your Summary';

  @override
  String get appearance => 'Appearance';

  @override
  String get darkMode => 'Dark Mode';

  @override
  String get darkModeDescription =>
      'Activate dark theme for a better visual experience';

  @override
  String get notifications => 'Notifications';

  @override
  String get dailyTips => 'Daily Tips';

  @override
  String get dailyTipsDescription => 'Receive a wellness tip every day';

  @override
  String get notificationTime => 'Notification Time';

  @override
  String get selectTimeForTips => 'Select the time to receive tips';

  @override
  String get sendTestNotification => 'Send Test Notification';

  @override
  String get testNotificationSent => 'Test notification sent';

  @override
  String get account => 'Account';

  @override
  String get myData => 'My Data';

  @override
  String get exportMyData => 'Export My Data';

  @override
  String get deleteMyAccount => 'Delete My Account and Data';

  @override
  String get signOut => 'Sign Out';

  @override
  String get deleteAccount => 'Delete Account';

  @override
  String get deleteAccountConfirmation =>
      'Are you sure you want to delete your account and all your data? This action is irreversible.';

  @override
  String get confirmDeletion => 'Confirm Deletion';

  @override
  String get enterPasswordToConfirm => 'Enter your password to confirm:';

  @override
  String get deletePermanently => 'Delete Permanently';

  @override
  String get accountDeletedSuccessfully => 'Account deleted successfully';

  @override
  String errorExportingData(String error) {
    return 'Error exporting data: $error';
  }

  @override
  String errorDeletingAccount(String error) {
    return 'Error deleting account: $error';
  }

  @override
  String get myWellnessData => 'My Wellness App Data';

  @override
  String get errorLoadingData => 'Error loading data';

  @override
  String routeNotFound(String route) {
    return 'Route not found: $route';
  }

  @override
  String get pleaseEnterEmail => 'Please enter your email';

  @override
  String get pleaseEnterValidEmail => 'Please enter a valid email';

  @override
  String get pleaseEnterPassword => 'Please enter your password';

  @override
  String get passwordMinLength => 'Password must be at least 8 characters';

  @override
  String get passwordMustContainUppercase =>
      'Password must contain at least one uppercase letter';

  @override
  String get passwordMustContainLowercase =>
      'Password must contain at least one lowercase letter';

  @override
  String get passwordMustContainNumber =>
      'Password must contain at least one number';

  @override
  String get pleaseEnterName => 'Please enter your name';

  @override
  String get nameMinLength => 'Name must be at least 2 characters';

  @override
  String get nameMaxLength => 'Name cannot exceed 50 characters';

  @override
  String get nameOnlyLetters => 'Name can only contain letters';

  @override
  String get pleaseEnterPhone => 'Please enter your phone';

  @override
  String get pleaseEnterValidPhone => 'Please enter a valid phone';

  @override
  String get pleaseConfirmPassword => 'Please confirm your password';

  @override
  String get passwordsDoNotMatch => 'Passwords do not match';

  @override
  String get pleaseEnterValidAmount => 'Please enter a valid amount';

  @override
  String get amountMustBePositive => 'Amount must be greater than zero';

  @override
  String get amountTooLarge => 'Amount is too large (maximum 1,000,000)';

  @override
  String pleaseEnter(String field) {
    return 'Please enter $field';
  }

  @override
  String mustBeAtLeast(String field, int min) {
    return '$field must be at least $min characters';
  }

  @override
  String cannotExceed(String field, int max) {
    return '$field cannot exceed $max characters';
  }

  @override
  String get emailHint => 'your@email.com';

  @override
  String get error => 'Error';

  @override
  String get loading => 'Loading...';

  @override
  String get language => 'Language';

  @override
  String get spanish => 'Spanish';

  @override
  String get english => 'English';

  @override
  String get settings => 'Settings';

  @override
  String get settingsDescription => 'Manage your app preferences and account';

  @override
  String get hello => 'Hello';

  @override
  String get howDoYouFeelToday => 'How do you feel today?';

  @override
  String get user => 'User';

  @override
  String memberSince(String date) {
    return 'Member since $date';
  }

  @override
  String get dailyCheckIn => 'Daily Check-in';

  @override
  String get checkIn => 'Check-in';

  @override
  String get newCheckIn => 'New Check-in';

  @override
  String get checkInSavedSuccessfully => 'Check-in saved successfully';

  @override
  String get errorSavingCheckIn => 'Error saving check-in';

  @override
  String get emotionalState => 'Emotional State';

  @override
  String get health => 'Health';

  @override
  String get finance => 'Finance';

  @override
  String get stress => 'Stress';

  @override
  String get chatWithAI => 'Chat with AI';

  @override
  String get clearChat => 'Clear chat';

  @override
  String get add => 'Add';

  @override
  String get addExpense => 'Add Expense';

  @override
  String get howWasYourFinancialDay => 'How was your financial day?';

  @override
  String get didYouHaveFinancialWorriesToday =>
      'Did you have financial worries today?';

  @override
  String get emailLabel => 'Email';

  @override
  String get registrationDate => 'Registration Date';

  @override
  String get about => 'About';

  @override
  String get appVersion => 'Wellness App v1.0.0';

  @override
  String get next => 'Next';

  @override
  String get previous => 'Previous';

  @override
  String get save => 'Save';

  @override
  String get continueButton => 'Continue';

  @override
  String get back => 'Back';

  @override
  String get finish => 'Finish';

  @override
  String get amount => 'Amount';

  @override
  String get category => 'Category';

  @override
  String get food => 'Food';

  @override
  String get transport => 'Transport';

  @override
  String get entertainment => 'Entertainment';

  @override
  String get housing => 'Housing';

  @override
  String get other => 'Other';

  @override
  String get generateNewInsights => 'Generate new insights';

  @override
  String get generalSummary => 'General Summary';

  @override
  String get averageMood => 'Average Mood';

  @override
  String get sleepHours => 'Sleep Hours';

  @override
  String get stressLevel => 'Stress Level';

  @override
  String get expenses => 'Expenses';

  @override
  String get last30Days => 'Last 30 days';

  @override
  String get average => 'Average';

  @override
  String get thisMonth => 'This month';

  @override
  String get recentInsights => 'Recent Insights';

  @override
  String get viewAll => 'View all';

  @override
  String get noInsightsYet => 'No insights yet';

  @override
  String get noInsightsMessage =>
      'Record data for a few days to receive personalized analysis';

  @override
  String get chatGreeting => 'Hello, I\'m your wellness assistant';

  @override
  String get chatDescription =>
      'Ask me about your patterns, correlations or any aspect of your overall wellness';

  @override
  String get correlations => 'Correlations';

  @override
  String get recommendations => 'Recommendations';

  @override
  String get now => 'Now';

  @override
  String get generating => 'Generating...';

  @override
  String get generateInsights => 'Generate Insights';

  @override
  String get work => 'Work';

  @override
  String get family => 'Family';

  @override
  String get money => 'Money';

  @override
  String get relationships => 'Relationships';

  @override
  String get time => 'Time';

  @override
  String get future => 'Future';

  @override
  String get mainInsight => 'Main Insight';

  @override
  String get identifiedPatterns => 'Identified Patterns';

  @override
  String get howDidYouHandleStressToday => 'How did you handle stress today?';

  @override
  String get stressLevelTitle => 'Stress Level';

  @override
  String stressLevelLabel(int level) {
    return 'Stress Level: $level/10';
  }

  @override
  String get stressFactors => 'Stress factors:';

  @override
  String minutesAgo(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String hoursAgo(int hours) {
    return '${hours}h ago';
  }

  @override
  String moodLevel(int level) {
    return 'Mood level: $level/10';
  }

  @override
  String get predominantEmotions => 'Predominant emotions:';

  @override
  String get joy => '😊 Joy';

  @override
  String get sadness => '😢 Sadness';

  @override
  String get anxiety => '😰 Anxiety';

  @override
  String get anger => '😡 Anger';

  @override
  String get calm => '😌 Calm';

  @override
  String get tired => '😴 Tired';

  @override
  String get gratitude => '🤗 Gratitude';

  @override
  String get frustration => '😔 Frustration';

  @override
  String get additionalNotes => 'Additional notes (optional)';

  @override
  String get additionalNotesHint => 'What significant events happened today?';

  @override
  String get howDidYouTakeCareOfYourBodyToday =>
      'How did you take care of your body today?';

  @override
  String sleepHoursLabel(String hours) {
    return 'Sleep hours: ${hours}h';
  }

  @override
  String exerciseMinutes(int minutes) {
    return 'Exercise minutes: $minutes min';
  }

  @override
  String get nutrition => 'Nutrition:';

  @override
  String get healthy => '🥗 Healthy';

  @override
  String get processed => '🍔 Processed';

  @override
  String get sweets => '🍰 Sweets';

  @override
  String get dailyRecommendation => 'Daily Recommendation';

  @override
  String get recordYourCurrentState =>
      'Record your current state to receive personalized recommendations';

  @override
  String get doCheckIn => 'Do Check-in';

  @override
  String get writeYourMessage => 'Write your message...';

  @override
  String get todaysExpenses => 'Today\'s expenses:';

  @override
  String get noExpensesRecordedToday =>
      'You haven\'t recorded any expenses today';

  @override
  String impact(String impact) {
    return 'Impact: $impact';
  }

  @override
  String get errorRegistering => 'Error registering';

  @override
  String get high => 'High';

  @override
  String get medium => 'Medium';

  @override
  String get low => 'Low';

  @override
  String get goals => 'Goals';

  @override
  String get habits => 'Habits';

  @override
  String get badges => 'Badges';

  @override
  String get myGoals => 'My Goals';

  @override
  String get myHabits => 'My Habits';

  @override
  String get myBadges => 'My Badges';

  @override
  String get createGoal => 'Create Goal';

  @override
  String get createHabit => 'Create Habit';

  @override
  String get goalTitle => 'Goal title';

  @override
  String get habitName => 'Habit name';

  @override
  String get description => 'Description';

  @override
  String get targetValue => 'Target value';

  @override
  String get unit => 'Unit';

  @override
  String get frequency => 'Frequency';

  @override
  String get daily => 'Daily';

  @override
  String get weekly => 'Weekly';

  @override
  String get monthly => 'Monthly';

  @override
  String get type => 'Type';

  @override
  String get sleep => 'Sleep';

  @override
  String get exercise => 'Exercise';

  @override
  String get mood => 'Mood';

  @override
  String get custom => 'Custom';

  @override
  String get meditation => 'Meditation';

  @override
  String get reading => 'Reading';

  @override
  String get water => 'Water';

  @override
  String get streak => 'Streak';

  @override
  String get currentStreak => 'Current streak';

  @override
  String get longestStreak => 'Longest streak';

  @override
  String get days => 'days';

  @override
  String get complete => 'Complete';

  @override
  String get completed => 'Completed';

  @override
  String get active => 'Active';

  @override
  String get paused => 'Paused';

  @override
  String get archived => 'Archived';

  @override
  String get noGoals => 'You don\'t have goals yet';

  @override
  String get noGoalsMessage =>
      'Create your first goal to start your wellness journey';

  @override
  String get noHabits => 'You don\'t have habits yet';

  @override
  String get noHabitsMessage =>
      'Create your first habit to build healthy routines';

  @override
  String get noBadges => 'You haven\'t earned badges yet';

  @override
  String get noBadgesMessage =>
      'Complete goals and maintain streaks to earn badges';

  @override
  String get addGoal => 'Add Goal';

  @override
  String get addHabit => 'Add Habit';

  @override
  String get editGoal => 'Edit Goal';

  @override
  String get editHabit => 'Edit Habit';

  @override
  String get deleteGoal => 'Delete Goal';

  @override
  String get deleteHabit => 'Delete Habit';

  @override
  String get deleteGoalConfirmation =>
      'Are you sure you want to delete this goal?';

  @override
  String get deleteHabitConfirmation =>
      'Are you sure you want to delete this habit?';

  @override
  String get reminder => 'Reminder';

  @override
  String get setReminder => 'Set reminder';

  @override
  String get reminderTime => 'Reminder time';

  @override
  String get goalCompleted => 'Goal completed!';

  @override
  String get habitCompleted => 'Habit completed!';

  @override
  String streakMilestone(int days) {
    return '$days day streak!';
  }

  @override
  String get newBadgeEarned => 'New badge unlocked!';

  @override
  String get hours => 'hours';

  @override
  String get times => 'times';

  @override
  String get perWeek => 'per week';

  @override
  String get perMonth => 'per month';

  @override
  String get routines => 'Routines';

  @override
  String get routinesAndExercises => 'Routines and Exercises';

  @override
  String get breathing => 'Breathing';

  @override
  String get exerciseRoutines => 'Exercise Routines';

  @override
  String get stressManagement => 'Stress Management';

  @override
  String get noRoutinesYet => 'No routines available yet';

  @override
  String get benefits => 'Benefits';

  @override
  String get exercises => 'Exercises';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get minutes => 'minutes';

  @override
  String get startRoutine => 'Start Routine';

  @override
  String get routineCompleted => 'Routine Completed!';

  @override
  String get routineCompletedSuccessfully =>
      'You have successfully completed the routine';

  @override
  String get errorSavingRoutine => 'Error saving routine';

  @override
  String get exitRoutine => 'Exit Routine';

  @override
  String get exitRoutineConfirmation =>
      'Are you sure you want to exit? Your progress will not be saved.';

  @override
  String get exit => 'Exit';

  @override
  String get breathingAndMeditation => 'Breathing and Meditation';

  @override
  String get suggestedRoutines => 'Suggested Routines';

  @override
  String get basedOnYourCheckIn => 'Based on your check-in today';

  @override
  String get completeRoutineFromCheckIn => 'Complete Routine from Check-in';

  @override
  String get viewRoutines => 'View Routines';

  @override
  String get viewAllRoutines => 'View All Routines';

  @override
  String get exercisesDescription =>
      'Guided breathing, meditation exercises and more';

  @override
  String get exerciseDisclaimer => 'Legal Notice';

  @override
  String get exerciseDisclaimerText =>
      'The exercises and techniques presented in this application are in the public domain and have been obtained from sources available on the internet. This application only provides access to this information and is not responsible for the use made of these exercises. Always consult with a healthcare professional before starting any exercise routine or breathing technique, especially if you have pre-existing medical conditions.';

  @override
  String get enableVoiceInstructions => 'Enable voice instructions';

  @override
  String get disableVoiceInstructions => 'Disable voice instructions';

  @override
  String get community => 'Community';

  @override
  String get feed => 'Feed';

  @override
  String get groups => 'Groups';

  @override
  String get challenges => 'Challenges';

  @override
  String get delete => 'Delete';

  @override
  String get justNow => 'Just now';

  @override
  String daysAgo(int days) {
    return '${days}d ago';
  }

  @override
  String get members => 'members';

  @override
  String get join => 'Join';

  @override
  String get leave => 'Leave';

  @override
  String get fitness => 'Fitness';

  @override
  String get mindfulness => 'Mindfulness';

  @override
  String get general => 'General';

  @override
  String daysRemaining(int days) {
    return '$days days left';
  }

  @override
  String get target => 'Target';

  @override
  String get yourProgress => 'Your Progress';

  @override
  String get joinChallenge => 'Join Challenge';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get participants => 'participants';

  @override
  String get shareAchievement => 'Share Achievement';

  @override
  String get createPost => 'Create Post';

  @override
  String get createGroup => 'Create Group';

  @override
  String get joinGroup => 'Join Group';

  @override
  String get leaveGroup => 'Leave Group';

  @override
  String get myGroups => 'My Groups';

  @override
  String get suggestedGroups => 'Suggested Groups';

  @override
  String get noPostsYet => 'No posts yet';

  @override
  String get beFirstToPost => 'Be the first to post!';

  @override
  String get beFirstToShare => 'Be the first to share an achievement!';

  @override
  String shareWithGroup(String groupName) {
    return 'Share with $groupName';
  }

  @override
  String get whatsOnYourMind => 'What\'s on your mind?';

  @override
  String get shareYourProgress =>
      'Share your progress, achievements or thoughts...';

  @override
  String get contentTooShort => 'Content must be at least 3 characters';

  @override
  String get imagesComingSoon => 'Image upload coming soon';

  @override
  String get postCreated => 'Post created!';

  @override
  String get errorCreatingPost => 'Error creating post';

  @override
  String get deletePostConfirmation =>
      'Are you sure you want to delete this post?';

  @override
  String get deletePost => 'Delete Post';

  @override
  String get chat => 'Chat';

  @override
  String get retry => 'Retry';

  @override
  String get noGroupsYet => 'You haven\'t joined any groups';

  @override
  String get findGroups => 'Find groups that match your goals';

  @override
  String get noChallengesActive => 'No active challenges';

  @override
  String get checkBackSoon => 'Check back soon for new challenges!';

  @override
  String get like => 'Like';

  @override
  String get comment => 'Comment';

  @override
  String get comments => 'Comments';

  @override
  String get writeComment => 'Write a comment...';

  @override
  String get postShared => 'Achievement shared!';

  @override
  String get groupJoined => 'You joined the group!';

  @override
  String get groupLeft => 'You left the group';

  @override
  String get challengeJoined => 'You joined the challenge!';

  @override
  String get searchGroups => 'Search groups...';

  @override
  String get rank => 'Rank';

  @override
  String get progress => 'Progress';

  @override
  String get weeklyChallenge => 'Weekly Challenge';

  @override
  String get activeChallenges => 'Active Challenges';

  @override
  String get groupChat => 'Group Chat';

  @override
  String get sendMessage => 'Send message';

  @override
  String get typeMessage => 'Type a message...';

  @override
  String get groupName => 'Group Name';

  @override
  String get publicGroup => 'Public Group';

  @override
  String get publicGroupDescription =>
      'Public groups can be found by other users';

  @override
  String get createChallenge => 'Create Challenge';

  @override
  String get challengeCreated => 'Challenge created!';

  @override
  String get errorCreatingChallenge => 'Error creating challenge';

  @override
  String get errorCreatingGroup => 'Error creating group';

  @override
  String get groupCreated => 'Group created!';

  @override
  String get steps => 'Steps';

  @override
  String get savings => 'Savings';

  @override
  String get hydration => 'Hydration';

  @override
  String get welcomeToGroup => 'Welcome to the group!';

  @override
  String get emergencyMode => 'Crisis/Emergency Mode';

  @override
  String get emergencyButton => 'Emergency Button';

  @override
  String get emergencyButtonDescription =>
      'Press to call emergency services and notify your emergency contact';

  @override
  String get callEmergency => 'Call Emergency';

  @override
  String get emergencyActionTriggered =>
      'Emergency call initiated and SMS sent to your emergency contact';

  @override
  String get emergencyActionError =>
      'Error triggering emergency action. Please try again.';

  @override
  String get emergencyResources => 'Emergency Resources';

  @override
  String get nationalSuicidePrevention =>
      'National Suicide Prevention Lifeline';

  @override
  String get nationalSuicidePreventionDescription =>
      '24/7 mental health crisis helpline';

  @override
  String get crisisTextLine => 'Crisis Text Line';

  @override
  String get crisisTextLineDescription =>
      'Text HOME to 741741 for text support';

  @override
  String get mentalHealthHotline => 'Mental Health Hotline';

  @override
  String get mentalHealthHotlineDescription =>
      'Mental health and substance abuse helpline';

  @override
  String get personalizedActionPlan => 'Personalized Action Plan';

  @override
  String get refresh => 'Refresh';

  @override
  String get noActionPlanAvailable => 'No action plan available';

  @override
  String get errorGeneratingActionPlan => 'Error generating action plan';

  @override
  String get emergencyContacts => 'Emergency Contacts';

  @override
  String get addContact => 'Add';

  @override
  String get noEmergencyContacts =>
      'You don\'t have any emergency contacts configured';

  @override
  String get addFirstContact => 'Add First Contact';

  @override
  String get addEmergencyContact => 'Add Emergency Contact';

  @override
  String get editEmergencyContact => 'Edit Emergency Contact';

  @override
  String get deleteEmergencyContact => 'Delete Emergency Contact';

  @override
  String get deleteEmergencyContactConfirmation =>
      'Are you sure you want to delete this emergency contact?';

  @override
  String get contactNameHint => 'Contact name';

  @override
  String get phoneNumber => 'Phone Number';

  @override
  String get relationship => 'Relationship';

  @override
  String get relationshipHint => 'E.g: Family, Friend, Therapist';

  @override
  String get setAsPrimary => 'Set as primary';

  @override
  String get primary => 'Primary';

  @override
  String get edit => 'Edit';

  @override
  String get errorCallingContact => 'Error calling contact';

  @override
  String get customEmergencyNumber => 'Custom Emergency Number';

  @override
  String get customEmergencyNumberDescription =>
      'You can configure a custom emergency number that will be displayed on the main button.';

  @override
  String get addCustomNumber => 'Add Custom Number';

  @override
  String get configuredNumber => 'Configured number:';

  @override
  String get enterCustomEmergencyNumber =>
      'Enter the emergency number you want to use. This number will be displayed on the main emergency button.';

  @override
  String get customNumberLabel => 'Emergency number';

  @override
  String get customNumberHint => '911, 112, etc.';

  @override
  String get removeCustomNumber => 'Remove Custom Number';

  @override
  String get removeCustomNumberConfirmation =>
      'Are you sure you want to remove your custom emergency number? The default number for your country will be used.';

  @override
  String get personalizedNumber => 'Personalized number';

  @override
  String get smartReminders => 'Smart Reminders';

  @override
  String get smartRemindersDescription =>
      'Contextual reminders based on your patterns and wellness state';

  @override
  String get enableSmartReminders => 'Enable Smart Reminders';

  @override
  String get contextualReminders => 'Contextual Reminders';

  @override
  String get contextualRemindersDescription =>
      'Reminders after stressful days or when we detect patterns';

  @override
  String get hydrationReminders => 'Hydration Reminders';

  @override
  String get hydrationRemindersDescription =>
      'Receive reminders every 2 hours to stay hydrated';

  @override
  String get restReminders => 'Rest Reminders';

  @override
  String get restRemindersDescription =>
      'Reminders to relax and prepare for rest';

  @override
  String get patternBasedReminders => 'Pattern-Based Reminders';

  @override
  String get patternBasedRemindersDescription =>
      'Reminders based on patterns detected in your data';

  @override
  String get remindersEnabled => 'Reminders enabled';

  @override
  String get remindersDisabled => 'Reminders disabled';

  @override
  String get riskAlerts => 'Risk Alerts';

  @override
  String get riskAlertsDescription =>
      'Automatically send alerts to your emergency contact when risk factors are detected (extreme stress, very low mood, etc.)';

  @override
  String get enableRiskAlerts => 'Enable Risk Alerts';

  @override
  String get riskAlertSent => 'Risk alert sent to your emergency contact';

  @override
  String get noEmergencyContactConfigured =>
      'No emergency contact configured. Set one up in the emergency page to receive alerts.';

  @override
  String get backgroundNotifications => 'Background Notifications';

  @override
  String get backgroundNotificationsDescription =>
      'Configure permissions for notifications to work when the app is closed';

  @override
  String get allPermissionsGranted => 'All permissions granted';

  @override
  String get notificationsWillWorkInBackground =>
      'Notifications will work even when the app is closed';

  @override
  String get exactAlarmPermission => 'Exact Alarm Permission';

  @override
  String get exactAlarmPermissionDescription =>
      'Required for notifications at exact times';

  @override
  String get permissionRequested =>
      'Permission requested. Please grant it in settings if prompted.';

  @override
  String get enable => 'Enable';

  @override
  String get batteryOptimization => 'Battery Optimization';

  @override
  String get batteryOptimizationDescription =>
      'Disable battery optimization so notifications are not blocked';

  @override
  String get configure => 'Configure';

  @override
  String get welcomeToWellness => 'Welcome to Wellness App';

  @override
  String get welcomeSubtitle => 'Your journey to integral wellness';

  @override
  String get emotionalWellness => 'Emotional Wellness';

  @override
  String get emotionalWellnessDescription =>
      'Record your daily emotions and track your mood to better understand your emotional patterns.';

  @override
  String get physicalWellness => 'Physical Wellness';

  @override
  String get physicalWellnessDescription =>
      'Monitor your sleep, exercise, and nutrition to maintain a healthy and balanced lifestyle.';

  @override
  String get financialWellness => 'Financial Wellness';

  @override
  String get financialWellnessDescription =>
      'Keep track of your expenses and financial concerns for greater control and economic peace of mind.';

  @override
  String get stressManagementDescription =>
      'Identify your stress factors and learn techniques to manage them effectively.';

  @override
  String get getStarted => 'Get Started';

  @override
  String get skip => 'Skip';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get noNotifications => 'No notifications';

  @override
  String get markAllAsRead => 'Mark all as read';

  @override
  String get allNotificationsMarkedAsRead => 'All notifications marked as read';
}
