import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widgets/live_stream_grid_item.dart';

class LiveTabView extends StatelessWidget {
  const LiveTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 10.h),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10.w,
        mainAxisSpacing: 10.h,
        childAspectRatio: 0.75,
      ),
      itemCount: 6, // Dummy count
      itemBuilder: (context, index) {
        FrameType type = FrameType.none;
        if (index == 0) type = FrameType.frame1;
        if (index == 1) type = FrameType.frame2;

        return LiveStreamGridItem(
          name: 'Bithi✌️',
          viewers: '1.6K',
          imageUrl: 'https://picsum.photos/200/300?random=$index',
          frameType: type,
        );
      },
    );
  }
}
