// ignore_for_file: constant_identifier_names

abstract class AppRoutes {
  // Auth Routes
  static const SPLASH = '/splash';
  static const LOGIN = '/login';
  static const LOGIN_ID = '/login-id';
  static const PHONE_LOGIN = '/phone-login';
  static const SIGNUP = '/signup';
  static const PHONE_VERIFICATION = '/phone-verification';
  static const CONFIRM_NUMBER = '/confirm-number';

  // Main Routes
  static const HOME = '/home';
  static const PROFILE = '/profile';
  static const EDIT_PROFILE = '/edit-profile';
  static const CHAT = '/chat';
  static const CHAT_DETAIL = '/chat-detail'; // Added route
  static const LIVE = '/live';
  static const SETTINGS = '/settings';

  // Future Routes (for 80+ screens)
  static const LIVE_STREAM = '/live-stream';
  static const DISCOVER = '/discover';
  static const NOTIFICATIONS = '/notifications';
  static const FOLLOWING = '/following';
  static const WALLET = '/wallet';
// Add more routes as needed...
}