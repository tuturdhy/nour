import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../services/tts_service.dart';
import '../services/speech_service.dart';

class NumbersQuizScreen extends StatefulWidget {
  const NumbersQuizScreen({Key? key})
      : super(key: key);

  @override
  State<NumbersQuizScreen>
      createState() =>
          _NumbersQuizScreenState();
}

class _NumbersQuizScreenState
    extends State<NumbersQuizScreen> {

  int score = 0;

  int currentQuestion = 0;

  String recognizedText = '';

  bool isListening = false;

  final questions = [

    {
      'number': '1',
      'answer': 'واحد',
    },

    {
      'number': '2',
      'answer': 'اثنان',
    },

    {
      'number': '3',
      'answer': 'ثلاثة',
    },

    {
      'number': '4',
      'answer': 'أربعة',
    },

    {
      'number': '5',
      'answer': 'خمسة',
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

      bool correct = false;

      if (answer == 'واحد') {

        correct =
            userAnswer.contains('واحد') ||
            userAnswer.contains('1');

      } else if (answer == 'اثنان') {

        correct =
            userAnswer.contains('اثنان') ||
            userAnswer.contains('اثنين') ||
            userAnswer.contains('2');

      } else if (answer == 'ثلاثة') {

        correct =
            userAnswer.contains('ثلاثة') ||
            userAnswer.contains('3');

      } else if (answer == 'أربعة') {

        correct =
            userAnswer.contains('أربعة') ||
            userAnswer.contains('اربعة') ||
            userAnswer.contains('4');

      } else if (answer == 'خمسة') {

        correct =
            userAnswer.contains('خمسة') ||
            userAnswer.contains('5');
      }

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
        'لقد أنهيت الاختبار',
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
          '🧠 اختبار الأرقام',
        ),

        centerTitle: true,

        backgroundColor:
            AppColors.babyBlue,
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
              'ما هذا الرقم؟',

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
                    .babyBlue
                    .withOpacity(0.2),

                borderRadius:
                    BorderRadius.circular(
                        30),

                border: Border.all(
                  color:
                      AppColors.babyBlue,
                  width: 4,
                ),
              ),

              child: Center(
                child: Text(
                  current['number']!,

                  style:
                      const TextStyle(
                    fontSize: 120,
                    fontWeight:
                        FontWeight.bold,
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
                      AppColors.babyBlue,

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            20),
                  ),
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

            Container(

              width: double.infinity,

              padding:
                  const EdgeInsets.all(
                      16),

              decoration: BoxDecoration(
                color: Colors.white,

                borderRadius:
                    BorderRadius.circular(
                        20),
              ),

              child: Text(

                recognizedText.isEmpty
                    ? 'إجابتك ستظهر هنا'
                    : recognizedText,

                textAlign:
                    TextAlign.center,

                style: const TextStyle(
                  fontSize: 24,
                ),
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

                  shape:
                      RoundedRectangleBorder(
                    borderRadius:
                        BorderRadius.circular(
                            20),
                  ),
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

            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }
}