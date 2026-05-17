import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/tts_service.dart';
import 'space_quiz_screen.dart';

class SpaceScreen extends StatelessWidget {

  const SpaceScreen({Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {

    final planets = [

      {
        'emoji': '☀️',
        'name': 'الشمس',
        'info':
            'الشمس تعطينا الضوء والحرارة',
      },

      {
        'emoji': '🌍',
        'name': 'الأرض',
        'info':
            'نحن نعيش على كوكب الأرض',
      },

      {
        'emoji': '🌕',
        'name': 'القمر',
        'info':
            'القمر يدور حول الأرض',
      },

      {
        'emoji': '🔴',
        'name': 'المريخ',
        'info':
            'المريخ يسمى الكوكب الأحمر',
      },

      {
        'emoji': '🪐',
        'name': 'زحل',
        'info':
            'زحل يملك حلقات جميلة',
      },

      {
        'emoji': '🟠',
        'name': 'المشتري',
        'info':
            'المشتري أكبر كوكب',
      },
    ];

    return Scaffold(

      backgroundColor:
          const Color(0xFF0B1026),

      appBar: AppBar(

        title:
            const Text(
          '🚀 عالم الفضاء',
        ),

        centerTitle: true,

        backgroundColor:
            AppColors.babyBlue,
      ),

      body: Column(

        children: [

          const SizedBox(height: 20),

          const Text(
            'اضغط على الكوكب للتعلم',
            style: TextStyle(
              color: Colors.white,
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
                childAspectRatio: 0.9,
              ),

              itemCount:
                  planets.length,

              itemBuilder:
                  (context, index) {

                final planet =
                    planets[index];

                return GestureDetector(

                  onTap: () async {

                    await TTSService.speak(
                      '${planet['name']} . ${planet['info']}',
                    );
                  },

                  child: Container(

                    padding:
                        const EdgeInsets.all(
                            16),

                    decoration:
                        BoxDecoration(

                      color: Colors.white
                          .withOpacity(0.08),

                      borderRadius:
                          BorderRadius.circular(
                              24),

                      border: Border.all(
                        color:
                            Colors.white24,
                      ),
                    ),

                   child: SingleChildScrollView(
  child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        Text(
                          planet['emoji']!
                              .toString(),

                          style:
                              const TextStyle(
                            fontSize: 60,
                          ),
                        ),

                        const SizedBox(
                            height: 12),

                        Text(
                          planet['name']!
                              .toString(),

                          textAlign:
                              TextAlign.center,

                          style:
                              const TextStyle(
                            color:
                                Colors.white,

                            fontSize: 24,

                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        const SizedBox(
                            height: 10),

                        Text(
                          planet['info']!
                              .toString(),

                          textAlign:
                              TextAlign.center,

                          style:
                              const TextStyle(
                            color:
                                Colors.white70,

                            fontSize: 12,
                          ),
                        ),
                      ]                      ,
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
                      AppColors.babyBlue,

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
                          const SpaceQuizScreen(),
                    ),
                  );
                },

                child: const Text(
                  '🧠 ابدأ اختبار الفضاء',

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