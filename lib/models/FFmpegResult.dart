import 'package:ffmpeg_kit_flutter_new_video/ffmpeg_session.dart';
import 'package:flutter_video_kit/models/FFprobeImageInfo.dart';
import 'package:flutter_video_kit/models/FFprobeVideoInfo.dart';

class FFmpegVideoResult {
  final String outputPath;
  final FFmpegSession session;
  final FFprobeVideoInfo infoVideo;
  final FFprobeImageInfo? infoImage;

  FFmpegVideoResult(this.outputPath, this.session, this.infoVideo, this.infoImage);
}
