import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import 'package:titoo_live/app/modules/home/controllers/home_controller.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../../widgets/home_banner.dart';
import '../../widgets/live_stream_grid_item.dart';
import '../../widgets/top_nav_bar.dart';
import 'party_tab_view.dart';
import 'pk_tab_view.dart';

class HomeTabView extends GetView<HomeController> {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
              gradient: AppColors.backgroundGradient,
            ),
          ),

          Padding(
            padding: const EdgeInsets.only(bottom: 200),
            child: Column(
              children: [
                const TopNavBar(),

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const HomeBanner(),
                        const SizedBox(height: 10),

                        Obx(() {
                          if (controller.selectedTopIndex.value == 1) {
                            return const PartyTabView();
                          } else if (controller.selectedTopIndex.value == 2) {
                            return const PKTabView();
                          } else {
                            return Padding(
                              padding: EdgeInsets.symmetric(horizontal: 16.w),
                              child: GridView.builder(
                                shrinkWrap: true,
                                physics: const NeverScrollableScrollPhysics(),
                                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                                  crossAxisCount: 2,
                                  crossAxisSpacing: 10.w,
                                  mainAxisSpacing: 10.h,
                                  childAspectRatio: 0.75,
                                ),
                                itemCount: 6,
                                itemBuilder: (context, index) {
                                  return LiveStreamGridItem(
                                    name: 'Bithi✌️',
                                    viewers: '1.6K',
                                    imageUrl:
                                    'https://picsum.photos/200/300?random=$index',
                                    frameType: FrameType.none,
                                  );

                                },
                              ),

                            );
                          }
                        }),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
