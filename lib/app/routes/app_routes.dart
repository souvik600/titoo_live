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
  static const CHAT_DETAIL = '/chat-detail';
  static const LIVE = '/live';
  static const SETTINGS = '/settings';
  static const CREATE_PASSWORD = '/create-password';
  static const CHANGE_PASSWORD = '/change-password';
  static const LINKED_ACCOUNTS = '/linked-accounts';
  static const USER_PROFILE = '/user_profile';

  // Future Routes (for 80+ screens)
  static const LIVE_VIEWER = '/live/viewer';
  static const LIVE_STREAM = '/live-stream';
  static const DISCOVER = '/discover';
  static const NOTIFICATIONS = '/notifications';
  static const FOLLOWING = '/following';
  static const WALLET = '/wallet';
// Add more routes as needed...
}