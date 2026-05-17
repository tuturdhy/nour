import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'videos_screen_v2.dart';
import 'space_screen.dart';
import 'music_screen.dart';
import 'art_screen.dart';
import 'numbers_screen.dart';
import 'bedtime_screen.dart';
import 'nature_screen.dart';
class ExploreScreen extends StatelessWidget {
  const ExploreScreen({Key? key}) : super(key: key);

  static const List<Map<String, dynamic>> _worlds = [
    {'emoji': '🌍', 'title': 'عالم الطبيعة', 'color': AppColors.mintGreen, 'desc': 'الحيوانات والنباتات والطبيعة'},
    {'emoji': '🔭', 'title': 'عالم الفضاء', 'color': AppColors.babyBlue, 'desc': 'النجوم والكواكب والمجرات'},
    {'emoji': '🎵', 'title': 'عالم الموسيقى', 'color': AppColors.candyPink, 'desc': 'الأناشيد والألحان الجميلة'},
    {'emoji': '🧮', 'title': 'عالم الأرقام', 'color': AppColors.softYellow, 'desc': 'الأرقام والحساب الممتع'},
    {'emoji': '🎨', 'title': 'عالم الفن', 'color': AppColors.pastelPurple, 'desc': 'الرسم والألوان والإبداع'},
    {'emoji': '📚', 'title': 'عالم القصص', 'color': AppColors.peachColor, 'desc': 'قصص مثيرة ومغامرات رائعة'},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 20, 24, 8),
              child: Text(
                'استكشف العوالم 🗺️',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 0, 24, 16),
              child: Text(
                'اختر عالماً لتبدأ رحلتك!',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
            ),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.symmetric(horizontal: 24),
                physics: const BouncingScrollPhysics(),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 0.9,
                ),
                itemCount: _worlds.length,
                itemBuilder: (context, index) {
                  final world = _worlds[index];
                  final color = world['color'] as Color;
                  return GestureDetector(
                 onTap: () {
  Widget screen;

  switch (world['title']) {
    case 'عالم الفضاء':
      screen = const SpaceScreen();
      break;
    case 'عالم الطبيعة':
      screen = const NatureScreen();
      break;
    case 'عالم الموسيقى':
      screen = const MusicScreen();
      break;

    case 'عالم الفن':
      screen = const ArtScreen();
      break;

    case 'عالم الأرقام':
      screen = const NumbersScreen();
      break;

    case 'عالم القصص':
      screen = const BedtimeScreen();
      break;

    default:
      screen = const VideosScreenV2();
  }

  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => screen,
    ),
  );
},
                    child: Container(
                      decoration: BoxDecoration(
                        color: color.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: color.withOpacity(0.3), width: 2),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(world['emoji'] as String,
                              style: const TextStyle(fontSize: 48)),
                          const SizedBox(height: 10),
                          Text(
                            world['title'] as String,
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: AppColors.textPrimary,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          const SizedBox(height: 6),
                          Text(
                            world['desc'] as String,
                            style: TextStyle(
                              fontSize: 11,
                              color: AppColors.textSecondary,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
