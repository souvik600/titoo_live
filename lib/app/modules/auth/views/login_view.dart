import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/auth/controllers/auth_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // Background Gradient
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),

          // Background Image
          Container(
            decoration: BoxDecoration(
              image: DecorationImage(
                image: const AssetImage('assets/images/login_bg.png'),
                fit: BoxFit.cover,
                colorFilter: ColorFilter.mode(
                  Colors.black.withValues(alpha: 0.2),
                  BlendMode.darken,
                ),
              ),
            ),
          ),

          // Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const SizedBox(height: 60),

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
                                    'Titoo Live',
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

                            const SizedBox(height: 40),

                            // Tagline
                            const Text(
                              'Show Your Streaming,\nwith Titoo Live entertainment',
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
                              onTap: () async {
                                // TODO: Implement Facebook login SDK
                                // Get access token from Facebook SDK
                                // final accessToken = await FacebookAuth.instance.login();
                                // if (accessToken != null) {
                                //   await controller.loginWithFacebook(accessToken.token);
                                // }
                                Get.snackbar(
                                  'Info',
                                  'Facebook login not yet implemented',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              },
                              hasBorder: true,
                            ),

                            const SizedBox(height: 16),

                            // Google Button
                            _buildSocialButton(
                              text: 'Login with Google',
                              color: Colors.white.withValues(alpha: 0.1),
                              imagePath: 'assets/icons/google.png',
                              onTap: () async {
                                // TODO: Implement Google Sign-In
                                // final googleUser = await GoogleSignIn().signIn();
                                // if (googleUser != null) {
                                //   final googleAuth = await googleUser.authentication;
                                //   await controller.loginWithGoogle(googleAuth.idToken!);
                                // }
                                Get.snackbar(
                                  'Info',
                                  'Google login not yet implemented',
                                  snackPosition: SnackPosition.BOTTOM,
                                );
                              },
                              hasBorder: true,
                            ),

                            const SizedBox(height: 16),

                            // Phone Button
                            _buildSocialButton(
                              text: 'Login with Phone',
                              color: Colors.white.withValues(alpha: 0.1),
                              imagePath: 'assets/icons/call.png',
                              onTap: () {
                                Get.toNamed('/phone-login');
                              },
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
                                    Get.toNamed('/login-id');
                                  },
                                ),
                                const SizedBox(width: 24),
                                _buildCircleButton(
                                  color: Colors.black,
                                  child: Center(
                                    child: Image.asset(
                                      'assets/icons/apple.png',
                                      height: 37,
                                      width: 35,
                                    ),
                                  ),
                                  onTap: () async {
                                    // TODO: Implement Apple Sign In
                                    // final credential = await SignInWithApple.getAppleIDCredential();
                                    // await controller.loginWithApple(credential.identityToken);
                                    Get.snackbar(
                                      'Info',
                                      'Apple login not yet implemented',
                                      snackPosition: SnackPosition.BOTTOM,
                                    );
                                  },
                                ),
                              ],
                            ),

                            const Spacer(),

                            // Footer Text
                            const Opacity(
                              opacity: 0.7,
                              child: Text(
                                'By logging in, you confirm you\'re over 18 years old and\nagree to our Terms and Conditions',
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
                  );
                },
              ),
            ),
          ),

          // Loading Overlay
          Obx(() {
            if (controller.isLoading.value) {
              return Container(
                color: Colors.black54,
                child: const Center(
                  child: CircularProgressIndicator(
                    valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  ),
                ),
              );
            }
            return const SizedBox.shrink();
          }),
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
        alignment: Alignment.center,
        child: child,
      ),
    );
  }
}