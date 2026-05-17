import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

class MusicScreen extends StatelessWidget {
  const MusicScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final songs = [
      '🎵 أغنية الحروف',
      '🎶 أغنية الأرقام',
      '🥁 أغنية الحيوانات',
      '🎤 أغنية الألوان',
    ];

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('🎵 عالم الموسيقى'),
        backgroundColor: AppColors.candyPink,
      ),
      body: ListView.builder(
        padding: const EdgeInsets.all(24),
        itemCount: songs.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text('${songs[index]} قريباً'),
                ),
              );
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 16),
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.candyPink.withOpacity(0.15),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                children: [
                  const Text(
                    '🎵',
                    style: TextStyle(fontSize: 40),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Text(
                      songs[index],
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const Icon(Icons.play_arrow),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}