import 'package:flutter/material.dart';

class LiveTabView extends StatelessWidget {
  const LiveTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Live Tab View',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
    );
  }
}
