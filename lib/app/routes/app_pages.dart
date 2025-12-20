import 'package:get/get.dart';
import 'package:titoo_live/app/modules/auth/views/login_id_view.dart';
import 'package:titoo_live/app/modules/auth/views/login_phone_view.dart';
import 'package:titoo_live/app/modules/bottom_nav/bindings/bottom_nav_binding.dart';
import 'package:titoo_live/app/modules/bottom_nav/views/bottom_nav.dart';
import 'package:titoo_live/app/modules/chat/bindings/chat_detail_binding.dart';
import 'package:titoo_live/app/modules/chat/views/chat_detail_view.dart';
import 'package:titoo_live/app/modules/profile/views/edit_profile_view.dart';
import '../modules/auth/bindings/auth_binding.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/signup_view.dart' hide LoginView;
import '../modules/profile/bindings/profile_binding.dart';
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
  ];
}
