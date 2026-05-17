import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class ArtScreen extends StatelessWidget {
  const ArtScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final drawings = [
      '🎨 رسم شجرة',
      '🌈 رسم قوس قزح',
      '🐱 رسم قطة',
      '🏠 رسم منزل',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('🎨 عالم الفن'),
        backgroundColor: AppColors.pastelPurple,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: drawings.length,
        itemBuilder: (context, index) {
          return Container(
            margin: const EdgeInsets.only(bottom: 16),
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: AppColors.pastelPurple.withOpacity(0.15),
              borderRadius: BorderRadius.circular(24),
            ),
            child: Text(
              drawings[index],
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
              ),
            ),
          );
        },
      ),
    );
  }
}