class ChildProfile {
  final String id;
  final String name;
  final int age;
  final String language;
  final List<String> interests;
  final String cognitiveLevel; // 'beginner', 'intermediate', 'advanced'
  final bool hasAutism;
  final List<String> calmingThings;
  final List<String> anxietyTriggers;
  final List<String> learningGoals;
  final String avatarColor;

  ChildProfile({
    required this.id,
    required this.name,
    required this.age,
    required this.language,
    required this.interests,
    required this.cognitiveLevel,
    required this.hasAutism,
    required this.calmingThings,
    required this.anxietyTriggers,
    required this.learningGoals,
    required this.avatarColor,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'age': age,
        'language': language,
        'interests': interests,
        'cognitiveLevel': cognitiveLevel,
        'hasAutism': hasAutism,
        'calmingThings': calmingThings,
        'anxietyTriggers': anxietyTriggers,
        'learningGoals': learningGoals,
        'avatarColor': avatarColor,
      };

  factory ChildProfile.fromJson(Map<String, dynamic> json) => ChildProfile(
        id: json['id'] ?? '',
        name: json['name'] ?? '',
        age: json['age'] ?? 5,
        language: json['language'] ?? 'ar',
        interests: List<String>.from(json['interests'] ?? []),
        cognitiveLevel: json['cognitiveLevel'] ?? 'beginner',
        hasAutism: json['hasAutism'] ?? false,
        calmingThings: List<String>.from(json['calmingThings'] ?? []),
        anxietyTriggers: List<String>.from(json['anxietyTriggers'] ?? []),
        learningGoals: List<String>.from(json['learningGoals'] ?? []),
        avatarColor: json['avatarColor'] ?? '#8AB4F8',
      );
}



class VideoItem {
  final String id;
  final String title;
  final String channelName;
  final String thumbnailUrl;
  final String videoId;
  final String duration;
  final String category;
  final double safetyScore;

  VideoItem({
    required this.id,
    required this.title,
    required this.channelName,
    required this.thumbnailUrl,
    required this.videoId,
    required this.duration,
    required this.category,
    required this.safetyScore,
  });

  factory VideoItem.fromJson(Map<String, dynamic> json) => VideoItem(
        id: json['id'] ?? '',
        title: json['title'] ?? '',
        channelName: json['channelName'] ?? '',
        thumbnailUrl: json['thumbnailUrl'] ?? '',
        videoId: json['videoId'] ?? '',
        duration: json['duration'] ?? '00:00',
        category: json['category'] ?? 'general',
        safetyScore: (json['safetyScore'] ?? 1.0).toDouble(),
      );
}
