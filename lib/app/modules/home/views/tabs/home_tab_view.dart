import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:titoo_live/core/theme/app_colors.dart';
import '../../widgets/home_banner.dart';
import '../../widgets/live_stream_grid_item.dart';
import '../../widgets/top_nav_bar.dart';

class HomeTabView extends StatelessWidget {
  const HomeTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Container(
            decoration: const BoxDecoration(
                gradient: AppColors.backgroundGradient
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              children: [
                const TopNavBar(),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      children: [
                        const HomeBanner(),
                        // Live Stream Grid
                        const SizedBox(height: 10,),
                        Padding(
                          padding: EdgeInsets.symmetric(horizontal: 16.w),
                          child: GridView.builder(
                            shrinkWrap: true,
                            physics: const NeverScrollableScrollPhysics(),
                            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 2,
                              crossAxisSpacing: 10.w,
                              mainAxisSpacing: 10.h,
                              childAspectRatio: 0.75, // Adjust for aspect ratio
                            ),
                            itemCount: 6, // Dummy count
                            itemBuilder: (context, index) {
                              // Assign FrameType.frame1 to the first item to match your request
                              FrameType type = FrameType.none;
                              if (index == 0) {
                                type = FrameType.simpleRed; // Use the new Frame 1
                              } else if (index == 1) {
                                type = FrameType.simpleRed; // Use Frame 2
                              } else if (index == 3) {
                                type = FrameType.simplegreen;
                              } else if (index == 4) {
                                type = FrameType.simpleRed;
                              }

                              return LiveStreamGridItem(
                                name: 'Bithi✌️',
                                viewers: '1.6K',
                                imageUrl: 'https://picsum.photos/200/300?random=$index',
                                frameType: type,
                              );
                            },
                          ),
                        ),
                        SizedBox(height: 100.h), // Space for bottom nav bar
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
