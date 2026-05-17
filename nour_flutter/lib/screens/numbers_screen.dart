import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/tts_service.dart';
import 'numbers_quiz_screen.dart';

class NumbersScreen extends StatelessWidget {
  const NumbersScreen({Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {

    final numbers = [
      {
        'number': '1',
        'name': 'واحد',
      },
      {
        'number': '2',
        'name': 'اثنان',
      },
      {
        'number': '3',
        'name': 'ثلاثة',
      },
      {
        'number': '4',
        'name': 'أربعة',
      },
      {
        'number': '5',
        'name': 'خمسة',
      },
      {
        'number': '6',
        'name': 'ستة',
      },
      {
        'number': '7',
        'name': 'سبعة',
      },
      {
        'number': '8',
        'name': 'ثمانية',
      },
      {
        'number': '9',
        'name': 'تسعة',
      },
    ];

    return Scaffold(

      backgroundColor:
          AppColors.background,

      appBar: AppBar(
        title:
            const Text('🔢 تعلم الأرقام'),
        centerTitle: true,
        backgroundColor:
            AppColors.babyBlue,
      ),

      body: Column(
        children: [

          const SizedBox(height: 20),

          const Text(
            'اضغط على الرقم لسماع نطقه',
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
                  numbers.length,

              itemBuilder:
                  (context, index) {

                return GestureDetector(

                  onTap: () async {

                    await TTSService.speak(
                      numbers[index]['name']!,
                    );
                  },

                  child: Container(

                    decoration:
                        BoxDecoration(

                      color: AppColors
                          .babyBlue
                          .withOpacity(0.2),

                      borderRadius:
                          BorderRadius.circular(
                              24),

                      border: Border.all(
                        color:
                            AppColors.babyBlue,
                        width: 2,
                      ),
                    ),

                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,

                      children: [

                        Text(
                          numbers[index]
                              ['number']!,

                          style:
                              const TextStyle(
                            fontSize: 48,
                            fontWeight:
                                FontWeight
                                    .bold,
                          ),
                        ),

                        const SizedBox(
                            height: 8),

                        Text(
                          numbers[index]
                              ['name']!,

                          style:
                              const TextStyle(
                            fontSize: 18,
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
                          const NumbersQuizScreen(),
                    ),
                  );
                },

                child: const Text(
                  '🧠 ابدأ الاختبار',

                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}