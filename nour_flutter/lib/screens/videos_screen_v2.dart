import 'package:flutter/material.dart';
import 'package:lucide_icons/lucide_icons.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../widgets/soft_card.dart';
import '../providers/profile_provider.dart';
import '../models/child_profile.dart';
import '../services/api_service.dart';
import 'video_player_screen.dart';
class VideosScreenV2 extends StatefulWidget {
  const VideosScreenV2({Key? key}) : super(key: key);

  @override
  State<VideosScreenV2> createState() => _VideosScreenV2State();
}

class _VideosScreenV2State extends State<VideosScreenV2> {
  List<VideoItem> _videos = [];
  bool _isLoading = true;
  String _selectedCategory = 'الكل';
final TextEditingController
    _searchController =
        TextEditingController();

String _searchQuery = '';
  final List<Map<String, String>> _categories = [
    {'label': 'الكل', 'key': 'all'},
    {'label': 'علوم', 'key': 'science'},
    {'label': 'قصص', 'key': 'stories'},
    {'label': 'أناشيد', 'key': 'songs'},
    {'label': 'حيوانات', 'key': 'animals'},
    {'label': 'رياضيات', 'key': 'math'},
  ];

  @override
  void initState() {
    super.initState();
    _loadVideos();
  }

  Future<void> _loadVideos({String? category}) async {
    setState(() => _isLoading = true);
    final profile = Provider.of<ProfileProvider>(context, listen: false).currentProfile;
    if (profile != null) {
      final videos = await ApiService.getVideos(
        profile: profile,
        category: category == 'all' || category == null ? null : category,
      );
      if (mounted) setState(() { _videos = videos; _isLoading = false; });
    } else {
      if (mounted) setState(() => _isLoading = false);
    }
  }

 

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
  _buildHeader(),
  _buildSearchBar(),
  _buildTagsScroll(),
            Expanded(child: _isLoading ? _buildLoading() : _buildVideoList()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 16.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text('وقت المشاهدة',
              style: TextStyle(
                  fontSize: 24, fontWeight: FontWeight.bold, color: AppColors.textPrimary)),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: AppColors.mintGreen.withOpacity(0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Row(
              children: [
                const Icon(LucideIcons.shieldCheck, size: 16, color: AppColors.mintGreen),
                const SizedBox(width: 4),
                Text('آمن ١٠٠٪',
                    style: TextStyle(
                        fontSize: 12,
                        color: AppColors.mintGreen,
                        fontWeight: FontWeight.w600)),
              ],
            ),
          ),
        ],
      ),
    );
  }
  Widget _buildSearchBar() {
  return Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: 24,
      vertical: 12,
    ),
    child: TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          _searchQuery =
              value.toLowerCase();
        });
      },
      decoration: InputDecoration(
        hintText: 'ابحث عن فيديو...',
        prefixIcon:
            const Icon(Icons.search),
        filled: true,
        fillColor: Colors.white,
        border: OutlineInputBorder(
          borderRadius:
              BorderRadius.circular(20),
          borderSide: BorderSide.none,
        ),
      ),
    ),
  );
}

  Widget _buildTagsScroll() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          children: _categories.map((cat) {
            final isActive = _selectedCategory == cat['label'];
            return GestureDetector(
              onTap: () {
                setState(() => _selectedCategory = cat['label']!);
                _loadVideos(category: cat['key']);
              },
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                margin: const EdgeInsets.only(right: 10),
                padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
                decoration: BoxDecoration(
                  color: isActive ? AppColors.babyBlue : Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    if (!isActive)
                      BoxShadow(
                          color: Colors.black.withOpacity(0.05),
                          blurRadius: 8,
                          offset: const Offset(0, 2)),
                  ],
                ),
                child: Text(
                  cat['label']!,
                  style: TextStyle(
                    color: isActive ? Colors.white : AppColors.textSecondary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(color: AppColors.babyBlue),
          const SizedBox(height: 16),
          Text('نور تبحث عن مقاطع آمنة لك...',
              style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
        ],
      ),
    );
  }

  Widget _buildVideoList() {
    if (_videos.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(LucideIcons.videoOff, size: 60, color: AppColors.textSecondary.withOpacity(0.3)),
            const SizedBox(height: 16),
            Text('لا توجد مقاطع في هذه الفئة حالياً',
                style: TextStyle(color: AppColors.textSecondary, fontWeight: FontWeight.bold)),
          ],
        ),
      );
    }
    final filteredVideos =
    _videos.where((video) {

  return video.title
      .toLowerCase()
      .contains(_searchQuery);

}).toList();
    return RefreshIndicator(
      onRefresh: _loadVideos,
      color: AppColors.babyBlue,
      child: ListView.builder(
        padding: const EdgeInsets.symmetric(horizontal: 24),
        physics: const BouncingScrollPhysics(),
        itemCount: filteredVideos.length,
        itemBuilder: (context, index) {
         final video =
    filteredVideos[index];
          return Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: _buildVideoCard(video),
          );
        },
      ),
    );
  }

  Widget _buildVideoCard(VideoItem video) {
    final color = _colorForCategory(video.category);
    return SoftCard(
      color: Colors.white,
      padding: 16,
      onTap: () {
  Navigator.push(
    context,
    MaterialPageRoute(
      builder: (_) => VideoPlayerScreen(
        videoId: video.videoId,
        title: video.title,
      ),
    ),
  );
},
      child: Row(
        children: [
          
          // Thumbnail
          ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Stack(
              children: [
                Container(
                  width: 120, height: 80,
                  color: color.withOpacity(0.2),
                  child: video.thumbnailUrl.isNotEmpty
                      ? Image.network(video.thumbnailUrl, fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              Icon(LucideIcons.play, color: color, size: 32))
                      : Icon(LucideIcons.play, color: color, size: 32),
                ),
                Positioned(
                 
                  child: Center(
                    child: Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.8), shape: BoxShape.circle),
                      child: Icon(LucideIcons.play, color: color, size: 18),
                    ),
                  ),
                ),
                Positioned(
                  bottom: 6, right: 6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                        color: Colors.black.withOpacity(0.6),
                        borderRadius: BorderRadius.circular(8)),
                    child: Text(video.duration,
                        style: const TextStyle(
                            color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold)),
                  ),
                ),
                // Safety badge
                Positioned(
                  top: 4, left: 4,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                        color: AppColors.mintGreen, shape: BoxShape.circle),
                    child: const Icon(LucideIcons.shieldCheck,
                        color: Colors.white, size: 10),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(video.title,
                    style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis),
                const SizedBox(height: 4),
                Text(video.channelName,
                    style: TextStyle(fontSize: 12, color: AppColors.textSecondary)),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                      color: color.withOpacity(0.15),
                      borderRadius: BorderRadius.circular(12)),
                  child: Text(
                    _labelForCategory(video.category),
                    style: TextStyle(
                        fontSize: 11, color: color, fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color _colorForCategory(String cat) {
    switch (cat) {
      case 'science': return AppColors.mintGreen;
      case 'stories': return AppColors.pastelPurple;
      case 'songs': return AppColors.candyPink;
      case 'animals': return AppColors.babyBlue;
      case 'math': return AppColors.softYellow;
      default: return AppColors.babyBlue;
    }
  }

  String _labelForCategory(String cat) {
    switch (cat) {
      case 'science': return 'علوم';
      case 'stories': return 'قصص';
      case 'songs': return 'أناشيد';
      case 'animals': return 'حيوانات';
      case 'math': return 'رياضيات';
      default: return 'تعليمي';
    }
  }
}
