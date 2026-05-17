import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import '../services/tts_service.dart';
class BedtimeScreen extends StatelessWidget {
  const BedtimeScreen({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Scaffold(
  appBar: AppBar(
    leading: IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        Navigator.pushNamedAndRemoveUntil(
  context,
  '/',
  (route) => false,
);
      },
    ),
    title: const Text('🌙 وقت النوم'),
    centerTitle: true,
    backgroundColor: const Color(0xFF1A1A4E),
  ),
      backgroundColor: const Color(0xFF1A1A4E),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              const SizedBox(height: 20),
              const Text(
                '🌙 وقت النوم',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'قصص هادئة تساعدك على النوم',
                style: TextStyle(fontSize: 14, color: Colors.white70),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),
              Expanded(
                child: ListView(
                  physics: const BouncingScrollPhysics(),
                  children: _stories
    .map((s) => _buildStoryCard(context, s))
    .toList(),
                ),
              ),

            ],
          ),
        ),
      ),
    );
  }

 static const List<Map<String, String>> _stories = [
  {
    'emoji': '🦁',
    'title': 'الأسد الصغير الخائف',
    'duration': '5 دقائق',
    'story': 'كان هناك أسد صغير يعيش في غابة جميلة مليئة بالأشجار العالية والطيور الملونة. كان الأسد يحب اللعب مع أصدقائه طوال النهار، لكنه كان يخاف كثيراً عندما يأتي الليل. في كل مساء كان يختبئ خلف أمه ولا يريد البقاء وحده أبداً. وفي ليلة هادئة ظهرت نجمة كبيرة ومضيئة في السماء وقالت له: لا تخف، فأنت قوي وشجاع. بدأ الأسد ينظر إلى السماء ويتنفس بهدوء. ثم خرج ببطء ليمشي تحت ضوء القمر الجميل. سمع أصوات الطبيعة واكتشف أن الليل ليس مخيفاً كما كان يظن. ومنذ تلك الليلة أصبح الأسد الصغير أكثر شجاعة وثقة بنفسه، وصار يساعد الحيوانات الصغيرة التي تخاف من الظلام.',
  },

  {
    'emoji': '🌟',
    'title': 'النجمة التي أضاءت الليل',
    'duration': '7 دقائق',
    'story': 'في سماء بعيدة كانت هناك نجمة صغيرة تحب الأطفال كثيراً. كل ليلة كانت تراقب الأرض وترى الأطفال وهم يستعدون للنوم. وفي يوم من الأيام رأت طفلاً صغيراً يبكي لأنه يخاف من الظلام. حزنت النجمة كثيراً وقررت أن تساعده. بدأت تلمع بقوة أكبر حتى أصبح نورها يملأ الغرفة الجميلة. نظر الطفل إلى السماء وابتسم عندما رأى الضوء الهادئ. ثم بدأت النجمة ترسل له ألواناً جميلة تشبه قوس قزح. شعر الطفل بالراحة والطمأنينة وأغلق عينيه بهدوء. ومنذ ذلك اليوم أصبحت النجمة تزور كل طفل يحتاج إلى الشجاعة قبل النوم.',
  },

  {
    'emoji': '🐢',
    'title': 'السلحفاة الصبورة',
    'duration': '4 دقائق',
    'story': 'عاشت سلحفاة صغيرة بالقرب من بحيرة صافية تحيط بها الأزهار الجميلة. كانت السلحفاة تتحرك ببطء شديد، وكانت الحيوانات الأخرى تسخر منها أحياناً. لكنها لم تكن تغضب أبداً، بل كانت تبتسم وتكمل طريقها بهدوء. في أحد الأيام قررت الحيوانات تنظيم سباق كبير في الغابة. انطلقت الحيوانات بسرعة كبيرة بينما بدأت السلحفاة بالمشي ببطء وثبات. وبعد وقت قصير تعبت الحيوانات وتوقفت للراحة، أما السلحفاة فواصلت السير دون توقف. ومع غروب الشمس وصلت السلحفاة إلى النهاية وفازت بالسباق. تعلم الجميع أن الصبر والاجتهاد أهم من السرعة فقط.',
  },

  {
    'emoji': '🌈',
    'title': 'قوس القزح والمطر',
    'duration': '6 دقائق',
    'story': 'في صباح جميل بدأت الغيوم تتجمع في السماء وبدأ المطر ينزل بهدوء فوق الأشجار والزهور. كانت طفلة صغيرة تنظر من نافذتها وتشعر بالحزن لأن الطقس أصبح ممطراً. وبعد دقائق قليلة خرجت الشمس من بين الغيوم وظهر قوس قزح رائع بألوانه الجميلة. فرحت الطفلة كثيراً وخرجت إلى الحديقة لتشاهد الألوان المدهشة. كانت الألوان تلمع في السماء مثل لوحة سحرية كبيرة. أدركت الطفلة أن المطر ليس شيئاً سيئاً، لأنه يساعد الزهور على النمو ويصنع قوس القزح الجميل. ومنذ ذلك اليوم أصبحت تحب المطر كثيراً.',
  },

  {
    'emoji': '🐠',
    'title': 'السمكة الشجاعة',
    'duration': '5 دقائق',
    'story': 'في أعماق البحر الأزرق عاشت سمكة صغيرة تحب الاستكشاف والمغامرات. كانت تسبح دائماً بالقرب من الشعاب المرجانية الملونة وتشاهد الأسماك الكبيرة بإعجاب. وفي يوم من الأيام ضاعت سمكة صغيرة أخرى ولم تستطع العودة إلى منزلها. شعرت جميع الأسماك بالخوف، لكن السمكة الشجاعة قررت مساعدتها. بدأت تبحث في أنحاء البحر حتى وجدت السمكة الضائعة خلف الصخور الكبيرة. أمسكت بزعانفها وساعدتها على العودة إلى عائلتها بأمان. شكرت جميع الأسماك السمكة الشجاعة وأصبحت مثالاً للشجاعة واللطف في البحر كله.',
  },
];
 Widget _buildStoryCard(BuildContext context, Map<String, String> story) {
  return GestureDetector(
    onTap: () async {
      await TTSService.speak(
  story['story']!,
);
    },
    child: Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: Colors.white24),
      ),
      child: Row(
        children: [
          Text(
            story['emoji']!,
            style: const TextStyle(fontSize: 36),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  story['title']!,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  story['duration']!,
                  style: const TextStyle(
                    color: Colors.white60,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child:  Icon(
  TTSService.isSpeaking
      ? Icons.stop
      : Icons.play_arrow,
  color: Colors.white,
  size: 20,
),
          ),
        ],
      ),
    ),
  );
}
}