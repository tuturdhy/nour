import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons/lucide_icons.dart';
import '../theme/app_colors.dart';
import '../providers/profile_provider.dart';
import 'explore_screen.dart';
import 'videos_screen_v2.dart';
import 'bedtime_screen.dart';
import 'numbers_screen.dart';
import 'colors_screen.dart';
import 'animals_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  const HomeDashboardScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    final profile = Provider.of<ProfileProvider>(context).currentProfile;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader(context, profile?.name ?? 'صديقي')),
            SliverToBoxAdapter(child: _buildMoodRow(context)),
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 8),
                child: Text(
                  'ماذا تريد أن تفعل اليوم؟',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              sliver: SliverGrid(
                delegate: SliverChildListDelegate(_buildActivityCards(context)),
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1.1,
                ),
              ),
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 100)),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, String name) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 16, 24, 16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'مرحباً $name! 👋',
                style: const TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w900,
                  color: AppColors.textPrimary,
                ),
              ),
              Text(
                'ماذا نتعلم اليوم؟',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          Container(
            width: 50,
            height: 50,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: AppColors.babyBlue.withOpacity(0.15),
            ),
            alignment: Alignment.center,
            child: const Text('🌟', style: TextStyle(fontSize: 26)),
          ),
        ],
      ),
    );
  }

 Widget _buildMoodRow(BuildContext context) {
    final moods = ['😊', '😐', '😢', '😴', '🤩'];
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 15,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'كيف حالك الآن؟',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 15,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: moods
                .map((m) => GestureDetector(
                 onTap: () {

  String message = '';

  if (m == '😊') {
    message =
        'رائع! لنلعب ونتعلم اليوم 🚀';
  }

  else if (m == '😢') {
    message =
        'لا تقلق 💙 لنشاهد قصة جميلة';
  }

  else if (m == '😴') {
    message =
        'لنستمع إلى شيء هادئ 🌙';
  }

  else if (m == '🤩') {
    message =
        'أنت متحمس جدًا اليوم ⭐';
  }

  else {
    message =
        'لنبدأ التعلم 😊';
  }

  showDialog(

    context: context,

    builder: (_) => AlertDialog(

      shape:
          RoundedRectangleBorder(
        borderRadius:
            BorderRadius.circular(
                20),
      ),

      title: Text(
        m,
        textAlign:
            TextAlign.center,
        style:
            const TextStyle(
          fontSize: 40,
        ),
      ),

      content: Text(

        message,

        textAlign:
            TextAlign.center,

        style:
            const TextStyle(
          fontSize: 20,
        ),
      ),

      actions: [

        Center(
          child: ElevatedButton(

            onPressed: () {

              Navigator.pop(
                context,
              );

              Navigator.push(
                context,

                MaterialPageRoute(
                  builder: (_) =>
                      const ExploreScreen(),
                ),
              );
            },

            child: const Text(
              'ابدأ الآن 🚀',
            ),
          ),
        ),
      ],
    ),
  );
},
                      child: Text(m, style: const TextStyle(fontSize: 32)),
                    ))
                .toList(),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildActivityCards(BuildContext context) {
  final activities = [
  {
    'emoji': '🎨',
    'title': 'الألوان',
    'color': AppColors.candyPink,
    'screen': const ColorsScreen(),
  },
  {
    'emoji': '🔢',
    'title': 'الأرقام',
    'color': AppColors.babyBlue,
    'screen': const NumbersScreen(),
  },
  {
    'emoji': '🐾',
    'title': 'الحيوانات',
    'color': AppColors.mintGreen,
    'screen': const AnimalsScreen(),
  },
  {
    'emoji': '📖',
    'title': 'القصص',
    'color': AppColors.softYellow,
    'screen': const BedtimeScreen(),
  },
];

  return activities.map((act) {
    final color = act['color'] as Color;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => act['screen'] as Widget,
          ),
        );
      },
      child: Container(
        decoration: BoxDecoration(
          color: color.withOpacity(0.15),
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: color.withOpacity(0.3)),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              act['emoji'] as String,
              style: const TextStyle(fontSize: 44),
            ),
            const SizedBox(height: 8),
            Text(
              act['title'] as String,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 16,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }).toList();
}
}
