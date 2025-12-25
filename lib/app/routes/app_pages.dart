import 'package:get/get.dart';
import 'package:titoo_live/app/modules/auth/views/login_id_view.dart';
import 'package:titoo_live/app/modules/auth/views/login_phone_view.dart';
import 'package:titoo_live/app/modules/bottom_nav/bindings/bottom_nav_binding.dart';
import 'package:titoo_live/app/modules/bottom_nav/views/bottom_nav.dart';
import 'package:titoo_live/app/modules/chat/bindings/chat_detail_binding.dart';
import 'package:titoo_live/app/modules/chat/views/chat_detail_view.dart';
import 'package:titoo_live/app/modules/home/bindings/home_binding.dart';
import 'package:titoo_live/app/modules/profile/views/edit_profile_view.dart';
import 'package:titoo_live/app/modules/settings/views/change_password_view.dart';
import 'package:titoo_live/app/modules/settings/views/create_pass_view.dart';
import 'package:titoo_live/app/modules/settings/views/linked_accounts_view.dart';
import 'package:titoo_live/app/modules/settings/views/settings_view.dart';
import 'package:titoo_live/app/modules/wallet/bindings/wallet_binding.dart';
import 'package:titoo_live/app/modules/wallet/views/wallet_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/signup_view.dart' hide LoginView;
import '../modules/live/views/live_view.dart';
import '../modules/live/views/live_viewer_view.dart';
import '../modules/profile/bindings/profile_binding.dart';
import '../modules/profile/views/user_profile_view.dart';
import '../modules/settings/binding/setting_binding.dart';
import 'app_routes.dart';

class AppPages {
  static final pages = [
    GetPage(
      name: AppRoutes.LOGIN,
      page: () => const LoginView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.LOGIN_ID,
      page: () =>  LoginIdView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.SIGNUP,
      page: () =>  SignupView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.PHONE_LOGIN,
      page: () =>  LoginPhoneView(),
      binding: AuthBinding(),
    ),
    GetPage(
      name: AppRoutes.HOME,
      page: () => const BottomNavView(),
      binding: BottomNavBinding(),
    ),
    GetPage(
      name: AppRoutes.EDIT_PROFILE,
      page: () => const EditProfileView(),
      binding: ProfileBinding(),
    ),
    GetPage(
      name: AppRoutes.CHAT_DETAIL,
      page: () => const ChatDetailView(),
      binding: ChatDetailBinding(),
    ),
    GetPage(
      name: AppRoutes.SETTINGS,
      page: () => const SettingsView(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: AppRoutes.CREATE_PASSWORD,
      page: () => const CreatePasswordView(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: AppRoutes.CHANGE_PASSWORD,
      page: () => const ChangePasswordView(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: AppRoutes.LINKED_ACCOUNTS,
      page: () => const LinkedAccountsView(),
      binding: SettingBinding(),
    ),
    GetPage(
      name: AppRoutes.USER_PROFILE,
      page: () => const UserProfileView(),
      binding: ProfileBinding(),
    ),

    GetPage(
      name: AppRoutes.LIVE,
      page: () => const LiveView(),
      binding: HomeBinding(),
    ),

    // Live Viewer
    GetPage(
      name: AppRoutes.LIVE_VIEWER,
      page: () => const LiveViewerView(),
      binding: HomeBinding(),
    ),
    GetPage(
      name: AppRoutes.WALLET,
      page: () => const WalletView(),
      binding: WalletBinding(),
    ),
  ];
}
