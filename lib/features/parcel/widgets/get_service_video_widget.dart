import 'package:flutter/material.dart';
import 'package:sixam_mart/common/widgets/profile_tokens.dart';
import 'package:sixam_mart/util/dimensions.dart';
import 'package:youtube_player_flutter/youtube_player_flutter.dart';
import 'package:video_player/video_player.dart';

class GetServiceVideoWidget extends StatefulWidget {
  final String youtubeVideoUrl;
  final String fileVideoUrl;
  const GetServiceVideoWidget({super.key, required this.youtubeVideoUrl, required this.fileVideoUrl});

  @override
  State<GetServiceVideoWidget> createState() => _GetServiceVideoWidgetState();
}

class _GetServiceVideoWidgetState extends State<GetServiceVideoWidget> {

  VideoPlayerController? _videoPlayerController;
  YoutubePlayerController? _youtubeController;
  bool _isYoutubeVideo = false;

  @override
  void initState() {
    super.initState();

    String mediaUrl = widget.youtubeVideoUrl;
    final String? videoId = YoutubePlayerController.convertUrlToId(mediaUrl);
    if(videoId != null && videoId.isNotEmpty) {
      _isYoutubeVideo = true;
      _youtubeController = YoutubePlayerController.fromVideoId(
        videoId: videoId,
        autoPlay: true,
        params: const YoutubePlayerParams(mute: true),
      );
    } else if(widget.fileVideoUrl.isNotEmpty){
      _isYoutubeVideo = false;
      configureForMp4(widget.fileVideoUrl);
    }
  }

  void configureForMp4(String videoUrl) {
    _videoPlayerController = VideoPlayerController.networkUrl(Uri.parse(videoUrl))
      ..initialize().then((_) {
        if (mounted) {
          setState(() {});
        }
      });
    _videoPlayerController?.play();
    _videoPlayerController?.setVolume(0);
    Future.delayed(const Duration(seconds: 2), () {
      if (mounted && _videoPlayerController != null) {
        _videoPlayerController?.pause();
        _videoPlayerController?.setVolume(1);
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _youtubeController?.close();
    _videoPlayerController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ProfileTokens tokens = ProfileTokens.of(context);

    if (_isYoutubeVideo && _youtubeController != null) {
      return _VideoFrame(borderColor: tokens.cardBorder, child: YoutubePlayer(controller: _youtubeController!, aspectRatio: 16 / 9));
    }

    final VideoPlayerController? video = _videoPlayerController;
    if (_isYoutubeVideo || video == null) return const SizedBox();

    return _VideoFrame(
      borderColor: tokens.cardBorder,
      child: !video.value.isInitialized
        ? Center(child: SizedBox(height: 28, width: 28, child: CircularProgressIndicator(strokeWidth: 2.5, color: tokens.brand)))
        : Stack(alignment: Alignment.center, children: [
            FittedBox(
              fit: BoxFit.cover, clipBehavior: Clip.hardEdge,
              child: SizedBox(width: video.value.size.width, height: video.value.size.height, child: VideoPlayer(video)),
            ),

            InkWell(
              onTap: () => setState(() => video.value.isPlaying ? video.pause() : video.play()),
              customBorder: const CircleBorder(),
              child: AnimatedOpacity(
                opacity: video.value.isPlaying ? 0.0 : 1.0,
                duration: const Duration(milliseconds: 200),
                child: Container(
                  height: 60, width: 60,
                  decoration: BoxDecoration(
                    color: tokens.brand, shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 2),
                    boxShadow: const [BoxShadow(color: Colors.black38, blurRadius: 14, offset: Offset(0, 4))],
                  ),
                  child: const Icon(Icons.play_arrow_rounded, size: 36, color: Colors.white),
                ),
              ),
            ),
          ]),
    );
  }
}

class _VideoFrame extends StatelessWidget {
  final Widget child;
  final Color borderColor;
  const _VideoFrame({required this.child, required this.borderColor});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF15151B),
        borderRadius: BorderRadius.circular(Dimensions.radiusLarge),
        border: Border.all(color: borderColor),
      ),
      clipBehavior: Clip.antiAlias,
      child: AspectRatio(aspectRatio: 16 / 9, child: child),
    );
  }
}

// SUMMARY
// Parcel "how it works" video. Plays a YouTube link muted, or an uploaded MP4 that previews briefly and then waits
// for a tap on the centred play button, inside a dark rounded 16:9 frame.
