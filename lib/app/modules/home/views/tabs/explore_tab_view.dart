import 'package:flutter/material.dart';

class ExploreTabView extends StatelessWidget {
  const ExploreTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Explore Tab View',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
    );
  }
}
