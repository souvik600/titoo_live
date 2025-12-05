import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../../../routes/app_routes.dart';
import '../controllers/login_controller.dart';

class LoginView extends GetView<LoginController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient
            ),
          ),
         // You would typically put a background image here
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('assets/images/login_bg.png'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(Colors.black.withValues(alpha: 0.2), BlendMode.darken),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: Column(
                children: [
                  const Spacer(flex: 2),
                  // Logo Section
                  Center(
                    child: Column(
                      children: [
                        SizedBox(
                          width: 106,
                          height: 106,
                          child: Center(
                            child: Image.asset('assets/images/logo.png'),
                          ),
                        ),
                        const Text(
                          'Tito Live',
                          style: TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.w900,
                            fontSize: 20,
                            letterSpacing: 1.2,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Spacer(flex: 1),

                  // Tagline
                  const Text(
                    'Show Your Streaming ,\nwith Titoo Live entertainment',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      height: 1.4,
                      shadows: [
                        Shadow(
                          offset: Offset(0, 2),
                          blurRadius: 4.0,
                          color: Colors.black54,
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 40),

                  // Facebook Button
                  _buildSocialButton(
                    text: 'Login with Facebook',
                    color: Colors.white.withValues(alpha: 0.1),
                    imagePath: 'assets/icons/facebook.png',
                    onTap: () {},
                    hasBorder: true,
                  ),

                  const SizedBox(height: 16),

                  // Google Button
                  _buildSocialButton(
                    text: 'Login with Google',
                    color: Colors.white.withValues(alpha: 0.1),
                    imagePath: 'assets/icons/google.png',
                    onTap: () {},
                    hasBorder: true,
                  ),

                  const SizedBox(height: 16),

                  // Phone Button
                  _buildSocialButton(
                    text: 'Login with Phone',
                    color: Colors.white.withValues(alpha: 0.1),
                    imagePath: 'assets/icons/call.png',
                    onTap: () {},
                    hasBorder: true,
                  ),

                  const SizedBox(height: 32),

                  // Bottom Circular Buttons
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      _buildCircleButton(
                        color: Colors.orange,
                        child: const Center(
                          child: Text(
                            'ID',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              fontSize: 19,
                            ),
                          ),
                        ),
                        onTap: () {
                          Get.toNamed(AppRoutes.LOGIN_ID);
                        },
                      ),
                      const SizedBox(width: 24),
                      _buildCircleButton(
                        color: Colors.black,
                        child: Center(child: Image.asset('assets/icons/apple.png',height: 37,width: 35,)),
                        onTap: () {},
                      ),
                    ],
                  ),

                  const Spacer(flex: 2),

                  // Footer Text
                  const Opacity(
                    opacity: 0.7,
                    child: Text(
                      'By logging in,you confim your over 18 years old and\nagree to our Terms and Condition',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        height: 1.5,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSocialButton({
    required String text,
    required Color color,
    String? imagePath,
    Widget? iconWidget,
    required VoidCallback onTap,
    bool hasBorder = false,
  }) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(30),
        child: Container(
          height: 52,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(30),
            border: hasBorder
                ? Border.all(color: Colors.white38, width: 1)
                : null,
          ),
          child: Row(
            children: [
              const SizedBox(width: 24),
              SizedBox(
                width: 24,
                height: 24,
                child: Center(
                  child: iconWidget ??
                      (imagePath != null
                          ? Image.asset(
                        imagePath,
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                      )
                          : null),
                ),
              ),
              Expanded(
                child: Text(
                  text,
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              const SizedBox(width: 48),
            ],
          ),
        ),
      ),
    );
  }


  Widget _buildCircleButton({
    required Color color,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(50),
      child: Container(
        width: 50,
        height: 50,
        decoration: BoxDecoration(
          color: color,
          shape: BoxShape.circle,
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 6,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        alignment: Alignment.topCenter,
        child: child,
      ),
    );
  }
}
