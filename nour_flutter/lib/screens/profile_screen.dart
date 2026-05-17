import 'package:flutter/material.dart';
import 'welcome_screen.dart';
class ProfileScreen extends StatelessWidget {

  const ProfileScreen({Key? key})
      : super(key: key);

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title:
            const Text(
          '👤 الملف الشخصي',
        ),

        centerTitle: true,
      ),

      body: Padding(
        padding:
            const EdgeInsets.all(24),

        child: Column(

          children: [

            const SizedBox(height: 30),

            const CircleAvatar(
              radius: 50,
              child: Icon(
                Icons.person,
                size: 60,
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'طفل نور 🌟',

              style: TextStyle(
                fontSize: 28,
                fontWeight:
                    FontWeight.bold,
              ),
            ),

            const SizedBox(height: 10),

            const Text(
              'مستكشف صغير يتعلم كل يوم 🚀',

              textAlign:
                  TextAlign.center,

              style: TextStyle(
                fontSize: 18,
              ),
            ),

            const SizedBox(height: 40),

            ListTile(
              leading:
                  const Icon(Icons.star),

              title:
                  const Text(
                'النقاط',
              ),

              trailing:
                  const Text(
                '120 ⭐',
              ),
            ),

            ListTile(
              leading:
                  const Icon(Icons.school),

              title:
                  const Text(
                'الدروس المكتملة',
              ),

              trailing:
                  const Text(
                '18',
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
                      Colors.red,
                ),

                onPressed: () {

                  Navigator.pushAndRemoveUntil(

  context,

  MaterialPageRoute(
    builder: (_) =>
        const WelcomeScreen(),
  ),

  (route) => false,
);
                },

                child: const Text(
                  '🚪 تسجيل الخروج',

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