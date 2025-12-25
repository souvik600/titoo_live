import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../services/facebook_auth_service.dart';
import '../../../services/google_auth_service.dart';
import '../controllers/auth_controller.dart';

class LoginView extends GetView<AuthController> {
  const LoginView({super.key});

  // ═══════════════════════ GOOGLE SIGN IN ════════════════════════════════

  Future<void> _handleGoogleSignIn() async {
    try {
      debugPrint('🔐 Starting Google Sign-In...');

      // Use controller's Google login method (consistent with Facebook)
      final success = await controller.handleGoogleLogin();

      if (success) {
        debugPrint('✅ Google login complete!');
        _navigateToHome();
      }
    } catch (e) {
      debugPrint('❌ Google Sign-In Error: $e');
      _showErrorSnackbar('Google Sign-In failed: ${_getErrorMessage(e)}');
    }
  }

  // ═══════════════════════ FACEBOOK LOGIN ════════════════════════════════

  Future<void> _handleFacebookLogin() async {
    try {
      debugPrint('🔵 Starting Facebook Login...');

      // Use the controller's Facebook login method
      final success = await controller.handleFacebookLogin();

      if (success) {
        debugPrint('✅ Facebook login complete!');
        _navigateToHome();
      }
    } catch (e) {
      debugPrint('❌ Facebook Login Error: $e');
      _showErrorSnackbar('Facebook login failed: ${_getErrorMessage(e)}');
    }
  }

  // ═══════════════════════ APPLE LOGIN ═══════════════════════════════════

  Future<void> _handleAppleSignIn() async {
    if (Platform.isIOS || Platform.isMacOS) {
      // TODO: Implement Apple Sign In
      _showInfoSnackbar('Apple Sign In coming soon');
    } else {
      _showInfoSnackbar('Apple Sign In is only available on iOS devices');
    }
  }

  // ═══════════════════════ HELPER METHODS ════════════════════════════════

  void _navigateToHome() {
    Get.offAllNamed('/home');
  }

  void _showErrorSnackbar(String message) {
    Get.snackbar(
      'Error',
      message,
      backgroundColor: Colors.red.withValues(alpha: 0.9),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.error_outline, color: Colors.white),
    );
  }

  void _showSuccessSnackbar(String message) {
    Get.snackbar(
      'Success',
      message,
      backgroundColor: Colors.green.withValues(alpha: 0.9),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 2),
      icon: const Icon(Icons.check_circle_outline, color: Colors.white),
    );
  }

  void _showInfoSnackbar(String message) {
    Get.snackbar(
      'Info',
      message,
      backgroundColor: Colors.orange.withValues(alpha: 0.9),
      colorText: Colors.white,
      snackPosition: SnackPosition.BOTTOM,
      margin: const EdgeInsets.all(16),
      borderRadius: 12,
      duration: const Duration(seconds: 3),
      icon: const Icon(Icons.info_outline, color: Colors.white),
    );
  }

  String _getErrorMessage(dynamic error) {
    String message = error.toString();

    // Clean up common error formats
    if (message.contains('Exception:')) {
      message = message.split('Exception:').last.trim();
    }
    if (message.contains('ApiException:')) {
      message = message.split('ApiException:').last.trim();
    }

    // Truncate very long messages
    if (message.length > 100) {
      message = '${message.substring(0, 100)}...';
    }

    return message;
  }

  // ═══════════════════════ BUILD METHOD ══════════════════════════════════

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

          // Main Content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 32.0),
              child: LayoutBuilder(
                builder: (context, constraints) {
                  return SingleChildScrollView(
                    physics: const BouncingScrollPhysics(),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        minHeight: constraints.maxHeight,
                      ),
                      child: IntrinsicHeight(
                        child: Column(
                          children: [
                            const SizedBox(height: 60),

                            // Logo Section
                            _buildLogoSection(),

                            const SizedBox(height: 40),

                            // Tagline
                            _buildTagline(),

                            const SizedBox(height: 40),

                            // Social Login Buttons
                            _buildSocialLoginButtons(),

                            const SizedBox(height: 32),

                            // Bottom Circle Buttons
                            _buildBottomCircleButtons(),

                            const Spacer(),

                            // Footer
                            _buildFooter(),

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
          _buildLoadingOverlay(),
        ],
      ),
    );
  }

  // ═══════════════════════ UI COMPONENTS ═════════════════════════════════

  Widget _buildLogoSection() {
    return Center(
      child: Column(
        children: [
          Container(
            width: 106,
            height: 106,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                  offset: const Offset(0, 10),
                ),
              ],
            ),
            child: Center(
              child: Image.asset(
                'assets/images/logo.png',
                errorBuilder: (context, error, stackTrace) {
                  return Container(
                    width: 106,
                    height: 106,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.play_circle_filled,
                      size: 60,
                      color: Colors.white,
                    ),
                  );
                },
              ),
            ),
          ),
          const SizedBox(height: 16),
          const Text(
            'Titoo Live',
            style: TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w900,
              fontSize: 24,
              letterSpacing: 1.2,
              shadows: [
                Shadow(
                  offset: Offset(0, 2),
                  blurRadius: 8.0,
                  color: Colors.black45,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTagline() {
    return const Text(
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
    );
  }

  Widget _buildSocialLoginButtons() {
    return Column(
      children: [
        // Facebook Button
        _buildSocialButton(
          text: 'Login with Facebook',
          color: Colors.white.withValues(alpha: 0.1),
          imagePath: 'assets/icons/facebook.png',
          fallbackIcon: Icons.facebook,
          fallbackColor: const Color(0xFF1877F2),
          onTap: _handleFacebookLogin,
          hasBorder: true,
        ),

        const SizedBox(height: 16),

        // Google Button
        _buildSocialButton(
          text: 'Login with Google',
          color: Colors.white.withValues(alpha: 0.1),
          imagePath: 'assets/icons/google.png',
          fallbackIcon: Icons.g_mobiledata,
          fallbackColor: Colors.red,
          onTap: _handleGoogleSignIn,
          hasBorder: true,
        ),

        const SizedBox(height: 16),

        // Phone Button
        _buildSocialButton(
          text: 'Login with Phone',
          color: Colors.white.withValues(alpha: 0.1),
          imagePath: 'assets/icons/call.png',
          fallbackIcon: Icons.phone,
          fallbackColor: Colors.green,
          onTap: () => Get.toNamed('/phone-login'),
          hasBorder: true,
        ),
      ],
    );
  }

  Widget _buildBottomCircleButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        // ID Login Button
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
          onTap: () => Get.toNamed('/login-id'),
        ),

        const SizedBox(width: 24),

        // Apple Login Button
        _buildCircleButton(
          color: Colors.black,
          child: Center(
            child: Image.asset(
              'assets/icons/apple.png',
              height: 37,
              width: 35,
              color: Colors.white,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.apple,
                  color: Colors.white,
                  size: 30,
                );
              },
            ),
          ),
          onTap: _handleAppleSignIn,
        ),
      ],
    );
  }

  Widget _buildFooter() {
    return GestureDetector(
      onTap: () => Get.toNamed('/terms'),
      child: const Opacity(
        opacity: 0.7,
        child: Text(
          'By logging in, you confirm you\'re over 18 years old and\nagree to our Terms and Conditions',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: Colors.white,
            fontSize: 11,
            height: 1.5,
            decoration: TextDecoration.underline,
            decorationColor: Colors.white54,
          ),
        ),
      ),
    );
  }

  Widget _buildLoadingOverlay() {
    return Obx(() {
      final isLoading = controller.isLoading.value ||
          FacebookAuthService.to.isLoading.value ||
          GoogleAuthService.to.isLoading.value;

      if (!isLoading) {
        return const SizedBox.shrink();
      }

      return Container(
        color: Colors.black.withValues(alpha: 0.6),
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: Colors.grey[900],
              borderRadius: BorderRadius.circular(16),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.3),
                  blurRadius: 20,
                ),
              ],
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const CircularProgressIndicator(
                  valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                  strokeWidth: 3,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Signing in...',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'Please wait',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.6),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    });
  }

  // ═══════════════════════ REUSABLE WIDGETS ══════════════════════════════

  Widget _buildSocialButton({
    required String text,
    required Color color,
    String? imagePath,
    IconData? fallbackIcon,
    Color? fallbackColor,
    required VoidCallback onTap,
    bool hasBorder = false,
  }) {
    return Obx(() {
      // Check loading state from all services
      final isLoading = controller.isLoading.value ||
          FacebookAuthService.to.isLoading.value ||
          GoogleAuthService.to.isLoading.value;

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(30),
          splashColor: Colors.white.withValues(alpha: 0.1),
          highlightColor: Colors.white.withValues(alpha: 0.05),
          child: AnimatedOpacity(
            opacity: isLoading ? 0.5 : 1.0,
            duration: const Duration(milliseconds: 200),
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

                  // Icon
                  SizedBox(
                    width: 24,
                    height: 24,
                    child: Center(
                      child: imagePath != null
                          ? Image.asset(
                        imagePath,
                        width: 24,
                        height: 24,
                        fit: BoxFit.contain,
                        errorBuilder: (context, error, stackTrace) {
                          return Icon(
                            fallbackIcon ?? Icons.login,
                            color: fallbackColor ?? Colors.white,
                            size: 24,
                          );
                        },
                      )
                          : Icon(
                        fallbackIcon ?? Icons.login,
                        color: fallbackColor ?? Colors.white,
                        size: 24,
                      ),
                    ),
                  ),

                  // Text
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
        ),
      );
    });
  }

  Widget _buildCircleButton({
    required Color color,
    required Widget child,
    required VoidCallback onTap,
  }) {
    return Obx(() {
      // Check loading state from all services
      final isLoading = controller.isLoading.value ||
          FacebookAuthService.to.isLoading.value ||
          GoogleAuthService.to.isLoading.value;

      return Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: isLoading ? null : onTap,
          borderRadius: BorderRadius.circular(50),
          splashColor: Colors.white.withValues(alpha: 0.2),
          child: AnimatedOpacity(
            opacity: isLoading ? 0.5 : 1.0,
            duration: const Duration(milliseconds: 200),
            child: Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: color,
                shape: BoxShape.circle,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              alignment: Alignment.center,
              child: child,
            ),
          ),
        ),
      );
    });
  }
}