class AppConstants {
  // App Info
  static const String appName = 'Loan Default Predictor';
  static const String appVersion = '1.0.0';

  // Database
  static const String databaseName = 'loan_predictor.db';
  static const int databaseVersion = 1;

  // Table Names
  static const String usersTable = 'users';
  static const String loansTable = 'loans';
  static const String borrowersTable = 'borrowers';
  static const String predictionsTable = 'predictions';

  // SharedPreferences Keys
  static const String isLoggedInKey = 'is_logged_in';
  static const String userIdKey = 'user_id';
  static const String userEmailKey = 'user_email';
  static const String userNameKey = 'user_name';
  static const String userRoleKey = 'user_role';

  // Risk Levels
  static const String lowRisk = 'Low Risk';
  static const String mediumRisk = 'Medium Risk';
  static const String highRisk = 'High Risk';
  static const String veryHighRisk = 'Very High Risk';

  // Risk Thresholds
  static const double lowRiskThreshold = 0.3;
  static const double mediumRiskThreshold = 0.5;
  static const double highRiskThreshold = 0.7;

  // Validation
  static const int minPasswordLength = 6;
  static const int maxLoanAmount = 10000000;
  static const int minLoanAmount = 1000;
  static const int maxLoanTerm = 60;
  static const int minLoanTerm = 1;

  // Date Formats
  static const String dateFormat = 'MMM dd, yyyy';
  static const String dateTimeFormat = 'MMM dd, yyyy hh:mm a';
  static const String timeFormat = 'hh:mm a';

  // Loan Purposes
  static const List<String> loanPurposes = [
    'Business Expansion',
    'Working Capital',
    'Equipment Purchase',
    'Inventory',
    'Agricultural',
    'Education',
    'Housing',
    'Medical',
    'Other',
  ];

  // Education Levels
  static const List<String> educationLevels = [
    'No Formal Education',
    'Primary',
    'Secondary',
    'Tertiary',
    'Vocational',
    'Graduate',
  ];

  // Employment Types
  static const List<String> employmentTypes = [
    'Self-Employed',
    'Salaried',
    'Business Owner',
    'Farmer',
    'Trader',
    'Artisan',
    'Other',
  ];

  // Marital Status
  static const List<String> maritalStatuses = [
    'Single',
    'Married',
    'Divorced',
    'Widowed',
  ];

  // Gender Options
  static const List<String> genders = [
    'Male',
    'Female',
    'Other',
  ];
}