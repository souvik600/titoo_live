import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../widgets/party_list_item.dart';

class PartyTabView extends StatelessWidget {
  const PartyTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          ListView.builder(
            padding: EdgeInsets.zero,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: 5,
            itemBuilder: (context, index) {
              return PartyListItem(
                imageUrl: 'https://picsum.photos/200?random=$index',
                title: 'Fun forever',
                subtitle: 'Fun forever',
                countryFlag: '🇧🇩',
                memberCount: '234',
              );
            },
          ),

          /// Add bottom space here
          SizedBox(height: 100.h), // adjust as needed
        ],
      ),
    );

  }
}
