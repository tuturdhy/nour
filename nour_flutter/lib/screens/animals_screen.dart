import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/tts_service.dart';
import 'animals_quiz_screen.dart';

class AnimalsScreen extends StatelessWidget {

  const AnimalsScreen({Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {

    final animals = [

      {
        'emoji': '🦁',
        'name': 'أسد',
      },

      {
        'emoji': '🐘',
        'name': 'فيل',
      },

      {
        'emoji': '🐼',
        'name': 'باندا',
      },

      {
        'emoji': '🐬',
        'name': 'دلفين',
      },

      {
        'emoji': '🐵',
        'name': 'قرد',
      },

      {
        'emoji': '🦒',
        'name': 'زرافة',
      },
    ];

    return Scaffold(

      backgroundColor:
          AppColors.background,

      appBar: AppBar(

        title:
            const Text(
          '🐾 الحيوانات',
        ),

        centerTitle: true,

        backgroundColor:
            AppColors.mintGreen,
      ),

      body: Column(

        children: [

          const SizedBox(height: 20),

          const Text(
            'اضغط على الحيوان للتعلم',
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
                  animals.length,

              itemBuilder:
                  (context, index) {

                final animal =
                    animals[index];

                return GestureDetector(

                  onTap: () async {

                    await TTSService.speak(
                      'هذا ${animal['name']}',
                    );

                    ScaffoldMessenger.of(
                      context,
                    ).showSnackBar(

                      SnackBar(
                        content: Text(
                          'هذا ${animal['name']}',
                        ),
                      ),
                    );
                  },

                  child: Container(

                    decoration:
                        BoxDecoration(

                      color: AppColors
                          .mintGreen
                          .withOpacity(0.2),

                      borderRadius:
                          BorderRadius.circular(
                              24),

                      border: Border.all(
                        color:
                            AppColors
                                .mintGreen,
                        width: 3,
                      ),
                    ),

                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        Text(
                          animal['emoji']
                              .toString(),

                          style:
                              const TextStyle(
                            fontSize: 60,
                          ),
                        ),

                        const SizedBox(
                            height: 12),

                        Text(
                          animal['name']
                              .toString(),

                          style:
                              const TextStyle(
                            fontSize: 24,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),
                      ],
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
                      AppColors.mintGreen,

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
                          AnimalsQuizScreen(),
                    ),
                  );
                },

                child: const Text(
                  '🧠 ابدأ اختبار الحيوانات',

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