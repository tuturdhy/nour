import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';
import '../theme/app_colors.dart';
import '../widgets/soft_button.dart';
import '../providers/profile_provider.dart';
import '../models/child_profile.dart';
import '../services/api_service.dart';
import 'main_layout.dart';

class ProfileSetupScreen extends StatefulWidget {
  const ProfileSetupScreen({Key? key}) : super(key: key);

  @override
  State<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends State<ProfileSetupScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // Form data
  final _nameController = TextEditingController();
  int _age = 6;
  String _language = 'ar';
  String _cognitiveLevel = 'beginner';
  bool _hasAutism = false;
  final List<String> _selectedInterests = [];
  final List<String> _selectedGoals = [];
  bool _isLoading = false;

  final List<String> _interestOptions = [
    'حيوانات', 'موسيقى', 'رياضيات', 'قصص', 'رسم', 'ألوان',
    'طبيعة', 'فضاء', 'أغاني', 'ألعاب',
  ];

  final List<String> _goalOptions = [
    'غسل اليدين', 'ارتداء الملابس', 'قول مرحباً',
    'التعبير عن المشاعر', 'الأرقام', 'الحروف', 'الألوان',
  ];

  @override
  void dispose() {
    _nameController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  void _nextPage() {
    if (_currentPage == 0 && _nameController.text.trim().isEmpty) {
      _showError('يرجى كتابة اسم طفلك');
      return;
    }
    if (_currentPage < 3) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage++);
    } else {
      _saveProfile();
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
      content: Text(msg),
      backgroundColor: AppColors.candyPink,
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
    ));
  }

  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    final profile = ChildProfile(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      age: _age,
      language: _language,
      interests: _selectedInterests,
      cognitiveLevel: _cognitiveLevel,
      hasAutism: _hasAutism,
      calmingThings: [],
      anxietyTriggers: [],
      learningGoals: _selectedGoals,
      avatarColor: '#8AB4F8',
    );
    await Provider.of<ProfileProvider>(context, listen: false).saveProfile(profile);
    await ApiService.saveProfileToServer(profile);
    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.of(context).pushReplacement(PageRouteBuilder(
        pageBuilder: (_, __, ___) => const MainLayout(),
        transitionsBuilder: (_, anim, __, child) =>
            FadeTransition(opacity: anim, child: child),
        transitionDuration: const Duration(milliseconds: 600),
      ));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildProgressBar(),
            Expanded(
              child: PageView(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  _buildPage1_Name(),
                  _buildPage2_AgeLanguage(),
                  _buildPage3_Interests(),
                  _buildPage4_Goals(),
                ],
              ),
            ),
            _buildBottomButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('إنشاء ملف طفلك',
                  style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary)),
              Text('${_currentPage + 1}/4',
                  style: TextStyle(color: AppColors.textSecondary)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentPage + 1) / 4,
              backgroundColor: AppColors.darkBackground,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.babyBlue),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPage1_Name() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('ما اسم طفلك؟', '✨'),
          const SizedBox(height: 40),
          _buildTextField(
            controller: _nameController,
            hint: 'اكتب اسم طفلك هنا',
            icon: Icons.child_care,
          ),
          const SizedBox(height: 32),
          _buildPageTitle('هل لديه/لديها توحد؟', '🧩'),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildSelectableChip('نعم', _hasAutism, () => setState(() => _hasAutism = true)),
              const SizedBox(width: 12),
              _buildSelectableChip('لا', !_hasAutism, () => setState(() => _hasAutism = false)),
            ],
          ),
          const SizedBox(height: 32),
          _buildPageTitle('المستوى المعرفي', '🧠'),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildSelectableChip('مبتدئ', _cognitiveLevel == 'beginner',
                  () => setState(() => _cognitiveLevel = 'beginner')),
              const SizedBox(width: 8),
              _buildSelectableChip('متوسط', _cognitiveLevel == 'intermediate',
                  () => setState(() => _cognitiveLevel = 'intermediate')),
              const SizedBox(width: 8),
              _buildSelectableChip('متقدم', _cognitiveLevel == 'advanced',
                  () => setState(() => _cognitiveLevel = 'advanced')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPage2_AgeLanguage() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('كم عمره/عمرها؟', '🎂'),
          const SizedBox(height: 32),
          Container(
            padding: const EdgeInsets.all(24),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(24),
              boxShadow: [BoxShadow(color: AppColors.babyBlue.withOpacity(0.1), blurRadius: 20)],
            ),
            child: Column(
              children: [
                Text('$_age سنوات',
                    style: TextStyle(
                        fontSize: 48, fontWeight: FontWeight.w900, color: AppColors.babyBlue)),
                Slider(
                  value: _age.toDouble(),
                  min: 4,
                  max: 14,
                  divisions: 10,
                  activeColor: AppColors.babyBlue,
                  inactiveColor: AppColors.darkBackground,
                  onChanged: (v) => setState(() => _age = v.round()),
                ),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text('4', style: TextStyle(color: AppColors.textSecondary)),
                    Text('14', style: TextStyle(color: AppColors.textSecondary)),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 32),
          _buildPageTitle('اللغة المفضلة', '🌍'),
          const SizedBox(height: 16),
          Row(
            children: [
              _buildSelectableChip('العربية', _language == 'ar',
                  () => setState(() => _language = 'ar')),
              const SizedBox(width: 8),
              _buildSelectableChip('English', _language == 'en',
                  () => setState(() => _language = 'en')),
              const SizedBox(width: 8),
              _buildSelectableChip('Français', _language == 'fr',
                  () => setState(() => _language = 'fr')),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPage3_Interests() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('ماذا يحب/تحب؟', '❤️'),
          const SizedBox(height: 8),
          Text('اختر اهتمامات طفلك (يمكن اختيار أكثر من واحد)',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _interestOptions.map((interest) {
              final selected = _selectedInterests.contains(interest);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedInterests.remove(interest);
                    } else {
                      _selectedInterests.add(interest);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.babyBlue : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (selected ? AppColors.babyBlue : Colors.black).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Text(
                    interest,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPage4_Goals() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('أهداف التعلم', '🎯'),
          const SizedBox(height: 8),
          Text('ما الذي تريد أن يتعلمه طفلك؟',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: _goalOptions.map((goal) {
              final selected = _selectedGoals.contains(goal);
              return GestureDetector(
                onTap: () {
                  setState(() {
                    if (selected) {
                      _selectedGoals.remove(goal);
                    } else {
                      _selectedGoals.add(goal);
                    }
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    color: selected ? AppColors.mintGreen : Colors.white,
                    borderRadius: BorderRadius.circular(20),
                    boxShadow: [
                      BoxShadow(
                        color: (selected ? AppColors.mintGreen : Colors.black).withOpacity(0.1),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      )
                    ],
                  ),
                  child: Text(
                    goal,
                    style: TextStyle(
                      color: selected ? Colors.white : AppColors.textPrimary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPageTitle(String title, String emoji) {
    return Row(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 28)),
        const SizedBox(width: 12),
        Text(title,
            style: TextStyle(
                fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)],
      ),
      child: TextField(
        controller: controller,
        textAlign: TextAlign.center,
        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        decoration: InputDecoration(
          hintText: hint,
          hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.5)),
          prefixIcon: Icon(icon, color: AppColors.babyBlue),
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        ),
      ),
    );
  }

  Widget _buildSelectableChip(String label, bool selected, VoidCallback onTap) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.candyPink : Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: (selected ? AppColors.candyPink : Colors.black).withOpacity(0.1),
              blurRadius: 8,
              offset: const Offset(0, 3),
            )
          ],
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? Colors.white : AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
    );
  }

  Widget _buildBottomButton() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SoftButton(
              text: _currentPage < 3 ? 'التالي' : 'ابدأ مع نور! 🌟',
              backgroundColor: _currentPage < 3 ? AppColors.babyBlue : AppColors.candyPink,
              onPressed: _nextPage,
            ),
    );
  }
}
