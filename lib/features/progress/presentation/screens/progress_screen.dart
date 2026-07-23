import 'package:flutter/material.dart';

class ProgressScreen extends StatelessWidget {
  const ProgressScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
      appBar: AppBar(
        title: const Text('التقدم'),
        backgroundColor: const Color(0xFFD4AF37),
      ),
      body: const Center(
        child: Text(
          'التقدم - قريباً',
          style: TextStyle(fontSize: 24),
        ),
      ),
    );
}
