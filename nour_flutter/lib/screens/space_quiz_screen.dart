import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/tts_service.dart';
import '../services/speech_service.dart';

class SpaceQuizScreen
    extends StatefulWidget {

  const SpaceQuizScreen({
    Key? key,
  }) : super(key: key);

  @override
  State<SpaceQuizScreen>
      createState() =>
          _SpaceQuizScreenState();
}

class _SpaceQuizScreenState
    extends State<SpaceQuizScreen> {

  int score = 0;

  int currentQuestion = 0;

  String recognizedText = '';

  bool isListening = false;

  final questions = [

    {
      'emoji': '🌍',
      'answer': 'الأرض',
    },

    {
      'emoji': '🌕',
      'answer': 'القمر',
    },

    {
      'emoji': '🪐',
      'answer': 'زحل',
    },
  ];

  Future<void> toggleListening()
  async {

    if (isListening) {

      await SpeechService.stop();

      setState(() {
        isListening = false;
      });

      String answer =
          questions[currentQuestion]
              ['answer']!
              .toLowerCase();

      String userAnswer =
          recognizedText
              .toLowerCase()
              .trim();

      bool correct =
          userAnswer.contains(
              answer);

      if (correct) {

        setState(() {
          score++;
        });

        await TTSService.speak(
          'أحسنت!',
        );

      } else {

        await TTSService.speak(
          'حاول مرة أخرى',
        );
      }

      return;
    }

    bool initialized =
        await SpeechService
            .initialize();

    if (!initialized) return;

    await TTSService.speak(
      'ابدأ التحدث الآن',
    );

    await Future.delayed(
      const Duration(seconds: 2),
    );

    setState(() {
      recognizedText = '';
      isListening = true;
    });

    await SpeechService.listen(
      (result) {

        setState(() {
          recognizedText = result;
        });
      },
    );
  }

  void nextQuestion() {

    if (currentQuestion <
        questions.length - 1) {

      setState(() {
        currentQuestion++;
        recognizedText = '';
      });

    } else {

      TTSService.speak(
        'لقد أنهيت اختبار الفضاء',
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final current =
        questions[currentQuestion];

    return Scaffold(

      backgroundColor:
          AppColors.background,

      appBar: AppBar(
        title:
            const Text(
          '🌌 اختبار الفضاء',
        ),

        centerTitle: true,

        backgroundColor:
            AppColors.pastelPurple,
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(24),

        child: Column(

          children: [

            const SizedBox(height: 20),

            Text(
              'النقاط: $score ⭐',

              style: const TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 40),

            const Text(
              'ما اسم هذا الكوكب؟',

              style: TextStyle(
                fontSize: 30,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 40),

            Container(

              width: 220,
              height: 220,

              decoration: BoxDecoration(

                color: AppColors
                    .pastelPurple
                    .withOpacity(0.2),

                borderRadius:
                    BorderRadius.circular(
                        30),

                border: Border.all(
                  color: AppColors
                      .pastelPurple,
                  width: 4,
                ),
              ),

              child: Center(
                child: Text(
                  current['emoji']!,

                  style:
                      const TextStyle(
                    fontSize: 120,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 50),

            SizedBox(
              width: double.infinity,
              height: 60,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      AppColors
                          .pastelPurple,
                ),

                onPressed:
                    toggleListening,

                child: Text(

                  isListening
                      ? '⏹️ أوقف التحدث'
                      : '🎤 ابدأ التحدث',

                  style:
                      const TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 30),

            Text(
              recognizedText,

              style: const TextStyle(
                fontSize: 24,
              ),
            ),

            const Spacer(),

            SizedBox(
              width: double.infinity,
              height: 60,

              child: ElevatedButton(

                style:
                    ElevatedButton.styleFrom(
                  backgroundColor:
                      Colors.green,
                ),

                onPressed:
                    nextQuestion,

                child: const Text(
                  '➡️ السؤال التالي',

                  style: TextStyle(
                    fontSize: 22,
                    fontWeight:
                        FontWeight.bold,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}