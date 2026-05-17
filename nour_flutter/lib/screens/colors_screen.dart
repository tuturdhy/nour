import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/tts_service.dart';
import 'colors_quiz_screen.dart';

class ColorsScreen extends StatelessWidget {

  const ColorsScreen({Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {

    final colors = [

      {
        'name': 'أحمر',
        'color': Colors.red,
      },

      {
        'name': 'أزرق',
        'color': Colors.blue,
      },

      {
        'name': 'أخضر',
        'color': Colors.green,
      },

      {
        'name': 'أصفر',
        'color': Colors.yellow,
      },

      {
        'name': 'برتقالي',
        'color': Colors.orange,
      },

      {
        'name': 'بنفسجي',
        'color': Colors.purple,
      },
    ];

    return Scaffold(

      backgroundColor:
          AppColors.background,

      appBar: AppBar(

        title:
            const Text(
          '🎨 تعلم الألوان',
        ),

        centerTitle: true,

        backgroundColor:
            AppColors.candyPink,
      ),

      body: Column(

        children: [

          const SizedBox(height: 20),

          const Text(
            'اضغط على اللون للتعلم',
            style: TextStyle(
              fontSize: 22,
              fontWeight:
                  FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          Expanded(
            child: GridView.builder(

              padding:
                  const EdgeInsets.all(24),

              gridDelegate:
                  const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
              ),

              itemCount:
                  colors.length,

              itemBuilder:
                  (context, index) {

                final item =
                    colors[index];

                return GestureDetector(

                  onTap: () async {

                    await TTSService.speak(
                      'هذا اللون ${item['name']}',
                    );
                  },

                  child: Container(

                    decoration:
                        BoxDecoration(

                      color:
                          item['color']
                              as Color,

                      borderRadius:
                          BorderRadius.circular(
                              24),
                    ),

                    child: Center(
                      child: Text(
                        item['name']
                            .toString(),

                        style:
                            const TextStyle(
                          color:
                              Colors.white,

                          fontSize: 28,

                          fontWeight:
                              FontWeight
                                  .bold,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),

          Padding(
            padding:
                const EdgeInsets.all(24),

            child: SizedBox(

              width: double.infinity,
              height: 60,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      AppColors.candyPink,

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            20),
                  ),
                ),

                onPressed: () {

                  Navigator.push(
                    context,

                    MaterialPageRoute(
                      builder: (_) =>
                          const ColorsQuizScreen(),
                    ),
                  );
                },

                child: const Text(
                  '🧠 ابدأ اختبار الألوان',

                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),

          const SizedBox(height: 10),
        ],
      ),
    );
  }
}