import 'package:flutter/material.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
class VideoPlayerScreen extends StatefulWidget {
  final String videoId;
  final String title;

  const VideoPlayerScreen({
    Key? key,
    required this.videoId,
    required this.title,
  }) : super(key: key);

  @override
  State<VideoPlayerScreen> createState() =>
      _VideoPlayerScreenState();
}

class _VideoPlayerScreenState
    extends State<VideoPlayerScreen> {

  late YoutubePlayerController _controller;

  bool liked = false;
  bool disliked = false;
Future<void> savePreference(
    String type) async {

  final prefs =
      await SharedPreferences
          .getInstance();

  List<String> likedVideos =
      prefs.getStringList(
            'likedVideos',
          ) ??
          [];

  List<String> dislikedVideos =
      prefs.getStringList(
            'dislikedVideos',
          ) ??
          [];

  if (type == 'like') {

    if (!likedVideos.contains(
        widget.videoId)) {

      likedVideos.add(
          widget.videoId);
    }

    dislikedVideos.remove(
        widget.videoId);

    await prefs.setStringList(
      'likedVideos',
      likedVideos,
    );

    await prefs.setStringList(
      'dislikedVideos',
      dislikedVideos,
    );

  } else {

    if (!dislikedVideos.contains(
        widget.videoId)) {

      dislikedVideos.add(
          widget.videoId);
    }

    likedVideos.remove(
        widget.videoId);

    await prefs.setStringList(
      'likedVideos',
      likedVideos,
    );

    await prefs.setStringList(
      'dislikedVideos',
      dislikedVideos,
    );
  }
}
  @override
  void initState() {
    super.initState();

    _controller = YoutubePlayerController(
      initialVideoId: widget.videoId,
      flags: const YoutubePlayerFlags(
        autoPlay: true,
        mute: false,
      ),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void toggleLike() async {

  setState(() {
    liked = !liked;

    if (liked) {
      disliked = false;
    }
  });

  await savePreference('like');
}

  void toggleDislike() async {

  setState(() {
    disliked = !disliked;

    if (disliked) {
      liked = false;
    }
  });

  await savePreference(
      'dislike');
}

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
      ),

      body: Column(
        children: [

          YoutubePlayer(
            controller: _controller,
            showVideoProgressIndicator: true,
          ),

          const SizedBox(height: 20),

          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 24,
            ),
            child: Row(
              mainAxisAlignment:
                  MainAxisAlignment.center,
              children: [

                IconButton(
                  onPressed: toggleLike,
                  icon: Icon(
                    Icons.thumb_up,
                    color: liked
                        ? Colors.green
                        : Colors.grey,
                  ),
                ),

                const SizedBox(width: 30),

                IconButton(
                  onPressed: toggleDislike,
                  icon: Icon(
                    Icons.thumb_down,
                    color: disliked
                        ? Colors.red
                        : Colors.grey,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}