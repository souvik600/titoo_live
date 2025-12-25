import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get_storage/get_storage.dart';
import 'package:titoo_live/app/services/auth_service.dart';
import 'app/bindings/initial_binding.dart';
import 'app/services/api_service.dart';
import 'app/services/facebook_auth_service.dart';  // ← Add this import
import 'app/routes/app_pages.dart';
import 'app/routes/app_routes.dart';
import 'app/services/storage_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Initialize GetStorage
  await GetStorage.init();


  debugPrint('🚀 Initializing services...');

  // 1. Storage Service (must be first)
  await Get.putAsync(() => StorageService().init());
  debugPrint('✅ StorageService initialized');

  // 2. API Service
  await Get.putAsync(() => ApiService().init());
  debugPrint('✅ ApiService initialized');

  // 3. Facebook Auth Service
  await Get.putAsync(() => AuthService().init());
  debugPrint('✅ AuthService initialized');

  // 3. Facebook Auth Service
  await Get.putAsync(() => FacebookAuthService().init());
  debugPrint('✅ FacebookAuthService initialized');

  debugPrint('🎉 All services initialized!');

  // Set portrait orientation only
  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  // Set status bar style
  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.light,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ScreenUtilInit(
      designSize: const Size(390, 844),
      minTextAdapt: true,
      splitScreenMode: true,
      builder: (context, child) {
        return GetMaterialApp(
          title: 'Titoo Live',
          debugShowCheckedModeBanner: false,
          // theme: AppTheme.lightTheme,
          // darkTheme: AppTheme.darkTheme,
          // themeMode: ThemeMode.dark,
          initialBinding: InitialBinding(),
          initialRoute: AppRoutes.HOME,
          getPages: AppPages.pages,
          defaultTransition: Transition.fade,
          transitionDuration: const Duration(milliseconds: 300),
        );
      },
    );
  }
}