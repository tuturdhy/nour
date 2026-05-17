import 'dart:async'; 
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../theme/app_colors.dart';
import '../providers/profile_provider.dart';
import '../models/child_profile.dart';
import '../services/api_service.dart';
import 'main_layout.dart';
 // ← Ajoutez ceci en première ligne
class SignupScreen extends StatefulWidget {
  const SignupScreen({Key? key}) : super(key: key);

  @override
  State<SignupScreen> createState() => _SignupScreenState();
}

class _SignupScreenState extends State<SignupScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  // 📝 Contrôleurs de formulaire
  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  int _age = 6;

  // 🎯 Préférences enfant
  String _language = 'ar';
  String _cognitiveLevel = 'beginner';
  bool _hasAutism = false;
  
  // ❤️ Ce que l'enfant AIME
  final List<String> _likedInterests = [];
  final List<String> _likedActivities = [];
  final List<String> _preferredThemes = [];
  
  // ❌ Ce que l'enfant N'AIME PAS / Éviter
  final List<String> _dislikedThings = [];
  final List<String> _anxietyTriggers = [];
  
  // 😌 Ce qui calme l'enfant
  final List<String> _calmingStrategies = [];
  
  // 🎓 Objectifs d'apprentissage
  final List<String> _learningGoals = [];

  // 🎨 Personnalisation
  String _avatarColor = '#8AB4F8';
  String _voicePreference = 'douce';

  // 📋 Options disponibles
  final List<Map<String, String>> _interestOptions = [
    {'icon': '🐾', 'label': 'Animaux'},
    {'icon': '🎵', 'label': 'Musique'},
    {'icon': '🎨', 'label': 'Dessin & Art'},
    {'icon': '📚', 'label': 'Histoires'},
    {'icon': '🔢', 'label': 'Chiffres & Maths'},
    {'icon': '🔤', 'label': 'Lettres & Langue'},
    {'icon': '🌈', 'label': 'Couleurs'},
    {'icon': '🚀', 'label': 'Espace & Science'},
    {'icon': '⚽', 'label': 'Sport & Mouvement'},
    {'icon': '🍎', 'label': 'Cuisine & Nourriture'},
    {'icon': '🌳', 'label': 'Nature & Jardin'},
    {'icon': '🧩', 'label': 'Jeux & Puzzles'},
  ];

  final List<Map<String, String>> _calmingOptions = [
    {'icon': '🎧', 'label': 'Musique douce'},
    {'icon': '🤗', 'label': 'Câlins & contact'},
    {'icon': '📖', 'label': 'Lire une histoire'},
    {'icon': '🧸', 'label': 'Jouet réconfortant'},
    {'icon': '🌬️', 'label': 'Exercices de respiration'},
    {'icon': '🚶', 'label': 'Marcher calmement'},
    {'icon': '💧', 'label': 'Eau & sensations'},
    {'icon': '🕯️', 'label': 'Lumière douce'},
  ];

  final List<Map<String, String>> _triggerOptions = [
    {'icon': '🔊', 'label': 'Bruits forts'},
    {'icon': '👥', 'label': 'Foule & beaucoup de monde'},
    {'icon': '💡', 'label': 'Lumières vives/clignotantes'},
    {'icon': '🔄', 'label': 'Changements imprévus'},
    {'icon': '⏰', 'label': 'Attentes longues'},
    {'icon': '📱', 'label': 'Écrans trop brillants'},
    {'icon': '👔', 'label': 'Vêtements inconfortables'},
    {'icon': '🍽️', 'label': 'Certaines textures alimentaires'},
  ];

  final List<Map<String, String>> _goalOptions = [
    {'icon': '🗣️', 'label': 'Expression orale'},
    {'icon': '👋', 'label': 'Saluer & interactions'},
    {'icon': '😊', 'label': 'Reconnaître les émotions'},
    {'icon': '👐', 'label': 'Autonomie (habillage, hygiène)'},
    {'icon': '🔢', 'label': 'Compter & reconnaître chiffres'},
    {'icon': '🔤', 'label': 'Apprendre lettres & mots'},
    {'icon': '🎨', 'label': 'Créativité & expression'},
    {'icon': '🤝', 'label': 'Partager & jouer avec autres'},
  ];

  final List<Map<String, String>> _themeOptions = [
    {'icon': '🌌', 'label': 'Espace & Étoiles', 'color': '#6366F1'},
    {'icon': '🌊', 'label': 'Océan & Animaux marins', 'color': '#38BDF8'},
    {'icon': '🌸', 'label': 'Jardin & Fleurs', 'color': '#F472B6'},
    {'icon': '🦁', 'label': 'Savane & Animaux', 'color': '#FBBF24'},
    {'icon': '🏰', 'label': 'Château & Contes', 'color': '#A78BFA'},
    {'icon': '🚗', 'label': 'Véhicules & Transport', 'color': '#FB923C'},
  ];

  bool _isLoading = false;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // 🔄 Navigation entre étapes
  void _nextPage() {
    if (_currentPage == 0 && _nameController.text.trim().isEmpty) {
      _showError('Veuillez entrer le nom de votre enfant');
      return;
    }
    if (_currentPage < 5) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage++);
    } else {
      _saveProfile();
    }
  }

  void _previousPage() {
    if (_currentPage > 0) {
      _pageController.previousPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
      setState(() => _currentPage--);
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

  // 💾 Sauvegarder le profil complet
  Future<void> _saveProfile() async {
    setState(() => _isLoading = true);
    
    final profile = ChildProfile(
      id: const Uuid().v4(),
      name: _nameController.text.trim(),
      age: _age,
      language: _language,
      interests: _likedInterests,
      cognitiveLevel: _cognitiveLevel,
      hasAutism: _hasAutism,
      calmingThings: _calmingStrategies,
      anxietyTriggers: _anxietyTriggers,
      learningGoals: _learningGoals,
      avatarColor: _avatarColor,
    );

    // Sauvegarde locale immédiate
    Provider.of<ProfileProvider>(context, listen: false).setProfile(profile);
    
    // Synchronisation backend (non-bloquante)
    unawaited(ApiService.saveProfileToServer(profile));

    if (mounted) {
      setState(() => _isLoading = false);
      Navigator.of(context).pushReplacement(
        PageRouteBuilder(
          pageBuilder: (_, __, ___) => const MainLayout(),
          transitionsBuilder: (_, anim, __, child) => 
              FadeTransition(opacity: anim, child: child),
          transitionDuration: const Duration(milliseconds: 600),
        ),
      );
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
                  _buildPage_BasicInfo(),
                  _buildPage_AgeLanguage(),
                  _buildPage_Interests_Likes(),
                  _buildPage_Calming_Triggers(),
                  _buildPage_LearningGoals(),
                  _buildPage_Customization(),
                ],
              ),
            ),
            _buildBottomNavigation(),
          ],
        ),
      ),
    );
  }

  // 📊 Barre de progression
  Widget _buildProgressBar() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text('Profil de ${_nameController.text.isNotEmpty ? _nameController.text : "votre enfant"}',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
              Text('Étape ${_currentPage + 1}/6',
                  style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.w500)),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: (_currentPage + 1) / 6,
              backgroundColor: AppColors.darkBackground,
              valueColor: AlwaysStoppedAnimation<Color>(AppColors.babyBlue),
              minHeight: 8,
            ),
          ),
        ],
      ),
    );
  }

  // 👤 Page 1 : Informations de base
  Widget _buildPage_BasicInfo() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('Informations de base', '👤'),
          const SizedBox(height: 32),
          
          _buildTextField(_nameController, 'Nom de l\'enfant', Icons.child_care),
          const SizedBox(height: 16),
          _buildTextField(_emailController, 'Email du parent (optionnel)', Icons.email, keyboardType: TextInputType.emailAddress),
          const SizedBox(height: 16),
          _buildTextField(_passwordController, 'Mot de passe', Icons.lock, obscure: true),
          
          const SizedBox(height: 32),
          _buildSectionTitle('Profil spécifique', '🧩'),
          const SizedBox(height: 16),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _buildCardDecoration(),
            child: Row(
              children: [
                const Icon(Icons.accessibility_new, color: AppColors.candyPink, size: 28),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Profil TSA / Autisme', 
                          style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                      Text('Adapter les activités et le langage', 
                          style: TextStyle(color: AppColors.textSecondary, fontSize: 12)),
                    ],
                  ),
                ),
                Switch(
                  value: _hasAutism,
                  onChanged: (v) => setState(() => _hasAutism = v),
                  activeColor: AppColors.candyPink,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🎂 Page 2 : Âge & Langue
  Widget _buildPage_AgeLanguage() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('Âge & Langue', '🌍'),
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(24),
            decoration: _buildCardDecoration(),
            child: Column(
              children: [
                Text('$_age ans', 
                    style: TextStyle(fontSize: 42, fontWeight: FontWeight.w900, color: AppColors.babyBlue)),
                Slider(
                  value: _age.toDouble(),
                  min: 4, max: 14, divisions: 10,
                  activeColor: AppColors.babyBlue,
                  inactiveColor: AppColors.darkBackground,
                  onChanged: (v) => setState(() => _age = v.round()),
                ),
                Row(mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [Text('4', style: TextStyle(color: AppColors.textSecondary)),
                            Text('14', style: TextStyle(color: AppColors.textSecondary))]),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          _buildSectionTitle('Langue principale', '🗣️'),
          const SizedBox(height: 12),
          Row(
            children: [
              _buildLanguageChip('العربية', 'ar'),
              const SizedBox(width: 8),
              _buildLanguageChip('English', 'en'),
              const SizedBox(width: 8),
              _buildLanguageChip('Français', 'fr'),
            ],
          ),
          
          const SizedBox(height: 24),
          _buildSectionTitle('Niveau de développement', '🧠'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 8,
            children: [
              _buildLevelChip('Débutant', 'beginner'),
              _buildLevelChip('Intermédiaire', 'intermediate'),
              _buildLevelChip('Avancé', 'advanced'),
            ],
          ),
        ],
      ),
    );
  }

  // ❤️ Page 3 : Ce que l'enfant AIME
  Widget _buildPage_Interests_Likes() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('Ce que votre enfant adore ❤️', '✨'),
          const SizedBox(height: 8),
          Text('Sélectionnez les centres d\'intérêt et activités préférées',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          
          _buildSectionTitle('Centres d\'intérêt', '🎯'),
          const SizedBox(height: 12),
          _buildChipGrid(_interestOptions, _likedInterests, AppColors.babyBlue),
          
          const SizedBox(height: 24),
          _buildSectionTitle('Activités favorites', '🎪'),
          const SizedBox(height: 12),
          _buildChipGrid([
            {'icon': '🎬', 'label': 'Regarder des vidéos'},
            {'icon': '🎮', 'label': 'Jeux interactifs'},
            {'icon': '✏️', 'label': 'Colorier & dessiner'},
            {'icon': '🎤', 'label': 'Chanter & danser'},
            {'icon': '🧪', 'label': 'Expériences simples'},
            {'icon': '📸', 'label': 'Prendre des photos'},
          ], _likedActivities, AppColors.mintGreen),
        ],
      ),
    );
  }

  // 😌 Page 4 : Apaisement & Éviter
  Widget _buildPage_Calming_Triggers() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('Bien-être & Confort', '💙'),
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.mintGreen.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.mintGreen.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('😌', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Text('Ce qui aide à calmer', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ]),
                const SizedBox(height: 12),
                _buildChipGrid(_calmingOptions, _calmingStrategies, AppColors.mintGreen),
              ],
            ),
          ),
          
          const SizedBox(height: 24),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.candyPink.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: AppColors.candyPink.withOpacity(0.3)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Text('⚠️', style: TextStyle(fontSize: 24)),
                  const SizedBox(width: 8),
                  Text('À éviter / Facteurs de stress', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ]),
                const SizedBox(height: 12),
                _buildChipGrid(_triggerOptions, _anxietyTriggers, AppColors.candyPink),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🎓 Page 5 : Objectifs d'apprentissage
  Widget _buildPage_LearningGoals() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('Objectifs d\'apprentissage', '🎯'),
          const SizedBox(height: 8),
          Text('Sur quoi souhaitez-vous travailler en priorité ?',
              style: TextStyle(color: AppColors.textSecondary)),
          const SizedBox(height: 24),
          
          _buildChipGrid(_goalOptions, _learningGoals, AppColors.babyBlue),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: _buildCardDecoration(),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(children: [
                  const Icon(Icons.mic, color: AppColors.babyBlue),
                  const SizedBox(width: 8),
                  Text('Style de voix préféré', 
                      style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                ]),
                const SizedBox(height: 12),
                Row(
                  children: [
                    _buildVoiceChip('Voix douce 🕊️', 'douce'),
                    const SizedBox(width: 12),
                    _buildVoiceChip('Voix énergique ⚡', 'energique'),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🎨 Page 6 : Personnalisation visuelle
  Widget _buildPage_Customization() {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 20),
          _buildPageTitle('Personnalisation', '🎨'),
          const SizedBox(height: 24),
          
          _buildSectionTitle('Couleur de l\'avatar', '🔵'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            children: [
              _buildColorOption('#8AB4F8', 'Bleu doux'),
              _buildColorOption('#F472B6', 'Rose'),
              _buildColorOption('#38BDF8', 'Cyan'),
              _buildColorOption('#A78BFA', 'Violet'),
              _buildColorOption('#FBBF24', 'Jaune'),
              _buildColorOption('#34D399', 'Vert'),
            ],
          ),
          
          const SizedBox(height: 24),
          _buildSectionTitle('Thème préféré', '🌟'),
          const SizedBox(height: 12),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: _themeOptions.map((theme) {
              final color = theme['color'];
              final label = theme['label'];
              final icon = theme['icon'];
              if (color == null || label == null || icon == null) return const SizedBox.shrink();
              
              final selected = _avatarColor == color;
              return GestureDetector(
                onTap: () => setState(() => _avatarColor = color),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  width: 140,
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: selected ? Color(int.parse(color.replaceAll('#', '0xFF'))) : Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: selected ? Color(int.parse(color.replaceAll('#', '0xFF'))) : AppColors.darkBackground.withOpacity(0.2),
                      width: selected ? 3 : 1,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Color(int.parse(color.replaceAll('#', '0xFF'))).withOpacity(0.2),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  child: Column(
                    children: [
                      Text(icon, style: const TextStyle(fontSize: 32)),
                      const SizedBox(height: 8),
                      Text(label, 
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: selected ? Colors.white : AppColors.textPrimary,
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          )),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
          
          const SizedBox(height: 32),
          
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: AppColors.background,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('📋 Résumé du profil', 
                    style: TextStyle(fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
                const SizedBox(height: 8),
                _buildSummaryRow('Nom', _nameController.text.isNotEmpty ? _nameController.text : 'Non défini'),
                _buildSummaryRow('Âge', '$_age ans'),
                _buildSummaryRow('Intérêts', '${_likedInterests.length} sélectionnés'),
                _buildSummaryRow('Objectifs', '${_learningGoals.length} définis'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // 🔘 Boutons de navigation bas de page
  Widget _buildBottomNavigation() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Row(
              children: [
                if (_currentPage > 0)
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _previousPage,
                      style: OutlinedButton.styleFrom(
                        foregroundColor: AppColors.textPrimary,
                        side: BorderSide(color: AppColors.darkBackground.withOpacity(0.2)),
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      ),
                      child: const Text('← Retour'),
                    ),
                  ),
                if (_currentPage > 0) const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    onPressed: _nextPage,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentPage == 5 ? AppColors.candyPink : AppColors.babyBlue,
                      padding: const EdgeInsets.symmetric(vertical: 16),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                    ),
                    child: Text(
                      _currentPage == 5 ? '🚀 Commencer avec Nour !' : 'Suivant →',
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  // 🧩 Widgets utilitaires
  Widget _buildPageTitle(String title, String emoji) {
    return Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 28)),
      const SizedBox(width: 12),
      Text(title, style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
    ]);
  }

  Widget _buildSectionTitle(String title, String emoji) {
    return Row(children: [
      Text(emoji, style: const TextStyle(fontSize: 20)),
      const SizedBox(width: 8),
      Text(title, style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
    ]);
  }

  Widget _buildTextField(TextEditingController controller, String label, IconData icon, {bool obscure = false, TextInputType? keyboardType}) {
    return Container(
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]),
      child: TextField(
        controller: controller, obscureText: obscure, keyboardType: keyboardType,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          hintText: label, hintStyle: TextStyle(color: AppColors.textSecondary.withOpacity(0.5)),
          prefixIcon: Icon(icon, color: AppColors.babyBlue), border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
        ),
      ),
    );
  }

  BoxDecoration _buildCardDecoration() {
    return BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(20), boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 15)]);
  }

  // ✅ FONCTION CORRIGÉE : Null safety pour opt['label'] et opt['icon']
  Widget _buildChipGrid(List<Map<String, String>> options, List<String> selectedList, Color activeColor) {
    return Wrap(
      spacing: 10, runSpacing: 10,
      children: options.map((opt) {
        final label = opt['label'];
        final icon = opt['icon'];
        // 🔒 Skip si label ou icon est null
        if (label == null || icon == null) return const SizedBox.shrink();
        
        final selected = selectedList.contains(label);
        return GestureDetector(
          onTap: () => setState(() {
            if (selected) {
              selectedList.remove(label);  // ✅ label est String (non-nullable)
            } else {
              selectedList.add(label);     // ✅ Safe
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
            decoration: BoxDecoration(
              color: selected ? activeColor : Colors.white,
              borderRadius: BorderRadius.circular(20),
              border: Border.all(
                color: selected ? activeColor : AppColors.darkBackground.withOpacity(0.2),
              ),
              boxShadow: [
                BoxShadow(
                  color: (selected ? activeColor : Colors.black).withOpacity(0.1),
                  blurRadius: 8, 
                  offset: const Offset(0, 3),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min, 
              children: [
                Text(icon, style: const TextStyle(fontSize: 16)),  // ✅ icon vérifié
                const SizedBox(width: 6),
                Text(
                  label,  // ✅ label vérifié
                  style: TextStyle(
                    color: selected ? Colors.white : AppColors.textPrimary, 
                    fontWeight: FontWeight.w600, 
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildLanguageChip(String label, String code) {
    final selected = _language == code;
    return GestureDetector(
      onTap: () => setState(() => _language = code),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.babyBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.babyBlue : AppColors.darkBackground.withOpacity(0.2)),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildLevelChip(String label, String value) {
    final selected = _cognitiveLevel == value;
    return GestureDetector(
      onTap: () => setState(() => _cognitiveLevel = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.mintGreen : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.mintGreen : AppColors.darkBackground.withOpacity(0.2)),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildVoiceChip(String label, String value) {
    final selected = _voicePreference == value;
    return GestureDetector(
      onTap: () => setState(() => _voicePreference = value),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: selected ? AppColors.babyBlue : Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: selected ? AppColors.babyBlue : AppColors.darkBackground.withOpacity(0.2)),
        ),
        child: Text(label, style: TextStyle(color: selected ? Colors.white : AppColors.textPrimary, fontWeight: FontWeight.w600)),
      ),
    );
  }

  Widget _buildColorOption(String color, String label) {
    final selected = _avatarColor == color;
    return GestureDetector(
      onTap: () => setState(() => _avatarColor = color),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        width: 50, height: 50,
        decoration: BoxDecoration(
          color: Color(int.parse(color.replaceAll('#', '0xFF'))),
          shape: BoxShape.circle,
          border: Border.all(color: selected ? AppColors.textPrimary : Colors.transparent, width: 3),
          boxShadow: [BoxShadow(color: Colors.black.withOpacity(0.1), blurRadius: 10, offset: const Offset(0, 4))],
        ),
        child: selected ? const Icon(Icons.check, color: Colors.white, size: 24) : null,
      ),
    );
  }

  Widget _buildSummaryRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
        Text(label, style: TextStyle(color: AppColors.textSecondary)),
        Text(value, style: TextStyle(fontWeight: FontWeight.w600, color: AppColors.textPrimary)),
      ]),
    );
  }
}