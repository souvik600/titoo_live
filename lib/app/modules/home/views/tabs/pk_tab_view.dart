import 'package:flutter/material.dart';
import '../../widgets/pk_list_item.dart';

class PKTabView extends StatelessWidget {
  const PKTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: ListView.builder(
        padding: EdgeInsets.zero,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        itemCount: 3, // Dummy count
        itemBuilder: (context, index) {
          return PKListItem(
            dateTime: '14 Oct  08:00 PM',
            backgroundUrl: 'assets/images/pk_background.png', // Use your asset image
            contestant1Url: 'https://picsum.photos/200?random=${index + 20}',
            contestant1Name: '(っ◕‿◕)っ rubina\nkhanom ❤️ ⊃(◕‿◕⊂)',
            contestant2Url: 'https://picsum.photos/200?random=${index + 30}',
            contestant2Name: 'Nusrat 🌸 Jahan',
          );
        },
      ),
    );
  }
}