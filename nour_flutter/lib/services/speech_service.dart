import 'package:speech_to_text/speech_to_text.dart';

class SpeechService {

  static final SpeechToText
      _speech = SpeechToText();

  static Future<bool>
      initialize() async {

    bool available =
        await _speech.initialize(

      onStatus: (status) {

        print(
          'STATUS: $status',
        );
      },

      onError: (error) {

        print(
          'ERROR: $error',
        );
      },
    );

    print(
      'AVAILABLE: $available',
    );

    return available;
  }

  static Future<void>
      listen(
    Function(String)
        onResult,
  ) async {

    print('LISTEN STARTED');

    await _speech.listen(

      localeId: 'ar_MA',

      listenMode:
          ListenMode.confirmation,

      partialResults: true,

      onResult: (result) {

        print(
          'RECOGNIZED: ${result.recognizedWords}',
        );

        onResult(
          result.recognizedWords,
        );
      },
    );
  }

  static Future<void> stop()
      async {

    print('STOP LISTENING');

    await _speech.stop();
  }
}