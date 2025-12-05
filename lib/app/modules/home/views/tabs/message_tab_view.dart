import 'package:flutter/material.dart';

class MessageTabView extends StatelessWidget {
  const MessageTabView({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: Text(
          'Message Tab View',
          style: TextStyle(color: Colors.white, fontSize: 24),
        ),
      ),
    );
  }
}
