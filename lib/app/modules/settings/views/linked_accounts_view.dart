import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/linked_accounts_controller.dart';

class LinkedAccountsView extends GetView<LinkedAccountsController> {
  const LinkedAccountsView({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF5D4037),
      appBar: AppBar(
        backgroundColor: const Color(0xFF5D4037),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios, color: Colors.white),
          onPressed: () => Get.back(),
        ),
        title: const Text(
          'Linked Accounts',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      body: SafeArea(
        child: Obx(() => controller.isLoading.value
            ? const Center(
          child: CircularProgressIndicator(color: Colors.white),
        )
            : ListView(
          padding: const EdgeInsets.all(16.0),
          children: [
            const SizedBox(height: 10),

            // Google Account
            _buildAccountItem(
              icon: _buildGoogleIcon(),
              title: 'Google',
              isConnected: controller.isGoogleConnected.value,
              subtitle: controller.isGoogleConnected.value
                  ? controller.googleEmail.value
                  : null,
              onTap: () {
                if (controller.isGoogleConnected.value) {
                  controller.disconnectGoogle();
                } else {
                  controller.connectGoogle();
                }
              },
            ),

            const SizedBox(height: 1),

            // Phone Account
            _buildAccountItem(
              icon: const Icon(
                Icons.phone,
                color: Color(0xFF42A5F5),
                size: 32,
              ),
              title: 'Phone',
              isConnected: controller.isPhoneConnected.value,
              subtitle: controller.isPhoneConnected.value
                  ? controller.phoneNumber.value
                  : null,
              actionText: controller.isPhoneConnected.value ? 'Logout' : null,
              actionColor: Colors.red,
              onTap: controller.isPhoneConnected.value
                  ? controller.logoutPhone
                  : null,
            ),

            // Uncomment if you want to add more social accounts
            // const SizedBox(height: 1),
            // _buildAccountItem(
            //   icon: const Icon(
            //     Icons.facebook,
            //     color: Color(0xFF1877F2),
            //     size: 32,
            //   ),
            //   title: 'Facebook',
            //   isConnected: controller.isFacebookConnected.value,
            //   onTap: () {
            //     if (controller.isFacebookConnected.value) {
            //       // Disconnect Facebook
            //     } else {
            //       controller.connectFacebook();
            //     }
            //   },
            // ),
            //
            // const SizedBox(height: 1),
            // _buildAccountItem(
            //   icon: const Icon(
            //     Icons.apple,
            //     color: Colors.white,
            //     size: 32,
            //   ),
            //   title: 'Apple',
            //   isConnected: controller.isAppleConnected.value,
            //   onTap: () {
            //     if (controller.isAppleConnected.value) {
            //       // Disconnect Apple
            //     } else {
            //       controller.connectApple();
            //     }
            //   },
            // ),
          ],
        ),
        ),
      ),
    );
  }

  Widget _buildGoogleIcon() {
    return Container(
      width: 40,
      height: 40,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Center(
        child: Image.asset(
          'assets/images/google_logo.png', // Add your Google logo asset
          width: 24,
          height: 24,
          errorBuilder: (context, error, stackTrace) {
            // Fallback to a simple colored G
            return const Text(
              'G',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xFF4285F4),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAccountItem({
    required Widget icon,
    required String title,
    required bool isConnected,
    String? subtitle,
    String? actionText,
    Color? actionColor,
    VoidCallback? onTap,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 1),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        border: Border(
          bottom: BorderSide(
            color: Colors.white.withOpacity(0.2),
            width: 1,
          ),
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            child: Row(
              children: [
                // Icon
                SizedBox(
                  width: 40,
                  height: 40,
                  child: icon,
                ),

                const SizedBox(width: 16),

                // Title and subtitle
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.7),
                            fontSize: 14,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),

                const SizedBox(width: 12),

                // Status or Action
                if (isConnected)
                  if (actionText != null)
                    Row(
                      children: [
                        Text(
                          actionText,
                          style: TextStyle(
                            color: actionColor ?? Colors.red,
                            fontSize: 16,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Icon(
                          Icons.logout,
                          color: actionColor ?? Colors.red,
                          size: 20,
                        ),
                      ],
                    )
                  else
                    const Text(
                      'Connected',
                      style: TextStyle(
                        color: Color(0xFF4CAF50),
                        fontSize: 16,
                        fontWeight: FontWeight.w500,
                      ),
                    )
                else
                  Text(
                    'Connect',
                    style: TextStyle(
                      color: Colors.white.withOpacity(0.7),
                      fontSize: 16,
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}