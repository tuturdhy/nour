import 'package:flutter/material.dart';
import '../theme/app_colors.dart';
import 'main_layout.dart';
// import 'signup_screen.dart'; // Décommentez si vous avez un écran d'inscription

class LoginScreen extends StatefulWidget {
  const LoginScreen({Key? key}) : super(key: key);

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  
  // ✅ CHAMP PRINCIPAL : Nom d'utilisateur (requis)
  final _nameController = TextEditingController();
  
  // 🔐 Mot de passe (requis)
  final _passwordController = TextEditingController();
  
  // 📧 Email (optionnel - pour récupération ou liaison)
  final _emailController = TextEditingController();
  
  bool _isPasswordVisible = false;
  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _passwordController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  /// 🔐 Logique de connexion : NOM + MOT DE PASSE uniquement
  Future<void> _login() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      // 🔧 TODO: Remplacez par votre appel API réel
      // final success = await ApiService.login(
      //   name: _nameController.text.trim(),
      //   password: _passwordController.text,
      //   email: _emailController.text.trim().isNotEmpty ? _emailController.text.trim() : null,
      // );
      // if (!success) throw Exception('Nom ou mot de passe incorrect');
      
      // Simulation d'appel réseau (à supprimer en prod)
      await Future.delayed(const Duration(seconds: 1)); 

      if (mounted) {
        setState(() => _isLoading = false);
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => const MainLayout()),
        );
      }
    } catch (e) {
      if (mounted) {
        setState(() => _isLoading = false);
        _showError('اسم المستخدم أو كلمة المرور غير صحيحة');
      }
    }
  }

  /// 📢 Afficher une erreur
  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: AppColors.candyPink,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        margin: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // 🌟 Logo / Titre
                  const Text('🌟', textAlign: TextAlign.center, style: TextStyle(fontSize: 64)),
                  const SizedBox(height: 16),
                  Text(
                    'مرحباً بعودتك!',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 28,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    'سجّل الدخول للمتابعة مع نور',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 15),
                  ),
                  const SizedBox(height: 40),

                  // 👤 Champ NOM (REQUIS - essentiel)
                  _buildTextField(
                    controller: _nameController,
                    label: 'اسم المستخدم',
                    icon: Icons.person_outline,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'أدخل اسم المستخدم';
                      if (v.trim().length < 3) return 'الاسم يجب أن يحتوي على 3 أحرف على الأقل';
                      return null;
                    },
                  ),
                  const SizedBox(height: 20),

                  // 🔒 Champ Mot de passe (REQUIS)
                  _buildTextField(
                    controller: _passwordController,
                    label: 'كلمة المرور',
                    icon: Icons.lock_outline,
                    obscureText: !_isPasswordVisible,
                    suffixIcon: IconButton(
                      icon: Icon(_isPasswordVisible ? Icons.visibility_off : Icons.visibility),
                      onPressed: () => setState(() => _isPasswordVisible = !_isPasswordVisible),
                      color: AppColors.textSecondary,
                    ),
                    validator: (v) {
                      if (v == null || v.isEmpty) return 'أدخل كلمة المرور';
                      if (v.length < 6) return 'كلمة المرور يجب أن تحتوي على 6 أحرف على الأقل';
                      return null;
                    },
                  ),

                  const SizedBox(height: 8),

                  // 📧 Champ Email (OPTIONNEL - pour info uniquement)
                  _buildTextField(
                    controller: _emailController,
                    label: 'البريد الإلكتروني (اختياري)',
                    icon: Icons.email_outlined,
                    keyboardType: TextInputType.emailAddress,
                    required: false,  // ← Mark as optional
                    validator: (v) {
                      // ✅ Email is optional: only validate if user entered something
                      if (v == null || v.trim().isEmpty) return null;
                      if (!RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$').hasMatch(v.trim())) {
                        return 'صيغة البريد غير صحيحة';
                      }
                      return null;
                    },
                  ),

                  // 🔗 Lien "Mot de passe oublié"
                  Align(
                    alignment: Alignment.centerRight,
                    child: TextButton(
                      onPressed: () {
                        _showError('سيتم إضافة ميزة استعادة كلمة المرور قريباً');
                      },
                      child: Text(
                        'نسيت كلمة المرور؟',
                        style: TextStyle(color: AppColors.babyBlue, fontWeight: FontWeight.w600),
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // 🚀 Bouton Connexion
                  _isLoading
                      ? const Center(child: CircularProgressIndicator(color: AppColors.babyBlue))
                      : ElevatedButton(
                          onPressed: _login,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.babyBlue,
                            padding: const EdgeInsets.symmetric(vertical: 18),
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                            elevation: 4,
                          ),
                          child: const Text(
                            '🔐 دخول',
                            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
                          ),
                        ),

                  const SizedBox(height: 32),

                  // 📝 Lien vers inscription
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('ليس لديك حساب؟ ', style: TextStyle(color: AppColors.textSecondary)),
                      GestureDetector(
                        onTap: () {
                          // TODO: Navigator.push(context, MaterialPageRoute(builder: (_) => const SignupScreen()));
                          _showError('انتقل إلى شاشة التسجيل');
                        },
                        child: Text(
                          'إنشاء حساب جديد',
                          style: TextStyle(color: AppColors.candyPink, fontWeight: FontWeight.bold),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// 🧩 Widget de champ de formulaire réutilisable
  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType? keyboardType,
    bool obscureText = false,
    Widget? suffixIcon,
    String? Function(String?)? validator,
    bool required = true,  // ← Nouveau paramètre
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.04), blurRadius: 12, offset: const Offset(0, 4)),
        ],
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          hintText: label,
          hintStyle: TextStyle(
            color: AppColors.textSecondary.withOpacity(0.5),
            fontStyle: required ? FontStyle.normal : FontStyle.italic,  // Italic si optionnel
          ),
          prefixIcon: Icon(icon, color: AppColors.babyBlue),
          suffixIcon: suffixIcon,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
          suffixText: required ? null : '(اختياري)',  // ← Badge "optionnel" en arabe
          suffixStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.6), fontSize: 12),
        ),
        validator: validator,
      ),
    );
  }
}