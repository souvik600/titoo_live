// lib/app/modules/home/views/home_view.dart

import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/home_controller.dart';
import 'tabs/live_tab_view.dart';
import 'tabs/party_tab_view.dart';
import 'tabs/pk_tab_view.dart';
import '../widgets/home_banner.dart';
import '../widgets/top_nav_bar.dart';
import '../../../../core/theme/app_colors.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    Get.put(HomeController());

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            const TopNavBar(),
            const HomeBanner(),
            Expanded(
              child: PageView(
                controller: controller.pageController,
                onPageChanged: controller.onPageChanged,
                children: const [
                  LiveTabView(),
                  PartyTabView(),
                  PKTabView(),
                  Center(child: Text('Nearby', style: TextStyle(color: Colors.white))),
                  Center(child: Text('Game', style: TextStyle(color: Colors.white))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}