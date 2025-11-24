part of '../video_kit_import.dart';

class FFmpegVideoResult {
  final String outputPath;
  final FFmpegSession session;
  final FFprobeVideoInfo infoVideo;
  final FFprobeImageInfo? infoImage;

  FFmpegVideoResult(this.outputPath, this.session, this.infoVideo, this.infoImage);
}
