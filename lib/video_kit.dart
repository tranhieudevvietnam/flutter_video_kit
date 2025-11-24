part of 'video_kit_import.dart';

class VideoKit {
  // static Future<FFmpegVideoResult> muteVideo(String inputPath) async {
  //   String extension = inputPath.split('.').last;
  //   String outputPath =
  //       inputPath.replaceAll('.$extension', '_muted.$extension');

  //   var session =
  //       await FFmpegKit.execute('-i $inputPath -an -c:v copy $outputPath');
  //   return FFmpegVideoResult(outputPath, session);
  // }

  /// Convert video to H.264 + AAC and overwrite the original file
  static Future<bool> _convertVideoOverwrite(String filePath) async {
    try {
      final inputFile = File(filePath);
      if (!await inputFile.exists()) {
        print("Input file does not exist!");
        return false;
      }

      final inputPathUri = Uri.file(inputFile.path).toString();

      final cmd = '-y -i "$inputPathUri" -c:v libx264 -preset veryfast -crf 0 -c:a aac -b:a 256k "$inputPathUri"';

      final session = await FFmpegKit.execute(cmd);

      final returnCode = await session.getReturnCode();
      final logs = await session.getAllLogs();
      for (var log in logs) {
        print(log.getMessage());
      }

      if (ReturnCode.isSuccess(returnCode)) {
        print("Video converted successfully and overwritten original file!");
        return true;
      } else {
        print("Video conversion failed with return code: $returnCode");
        return false;
      }
    } catch (e) {
      print("Error converting video: $e");
      return false;
    }
  }

  static Future<FFmpegVideoResult?> getVideoThumbnail(
      String inputPath, String outputPath) async {
    try {
      final inputName = p.basenameWithoutExtension(inputPath);
      final exten = _extension(outputPath);
      outputPath = await _fixUnicodeFileName(
          '${p.dirname(outputPath)}/$inputName$exten');
      if (File(outputPath).existsSync()) {
        await File(outputPath).delete();
      }
      // === Video info ===
      await _convertVideoOverwrite(inputPath);
      var videoInfo = await getVideoInfo(inputPath);
      debugPrint('==========Video input info==========');
      debugPrint('Duration: ${videoInfo.duration}');
      debugPrint('Width: ${videoInfo.width}');
      debugPrint('Height: ${videoInfo.height}');

      final duration = double.tryParse(videoInfo.duration ?? "0")?.toInt() ?? 0;
      const startTime = 1;

      final outputPathVideoTrim = (await _fixUnicodeFileName(inputPath))
          .replaceAll(RegExp(r'\.[a-zA-Z0-9]+$'), '_trimmed.mp4');

      // === FFmpeg trim command ===
      final trimCmd =
          '-i "$inputPath" -ss $startTime -t $duration -c:v copy -c:a copy "$outputPathVideoTrim"';

      final trimSession = await FFmpegKit.execute(trimCmd);

      final trimState = await trimSession.getState();
      final trimCode = await trimSession.getReturnCode();

      debugPrint("TRIM STATE: $trimState");
      debugPrint("TRIM CODE: $trimCode");

      if (!ReturnCode.isSuccess(trimCode)) {
        debugPrint(
            "❌ Trim video failed: ${await trimSession.getAllLogsAsString()}");
        return null;
      }
      await Future.delayed(const Duration(milliseconds: 500));

      if (!await File(outputPathVideoTrim).exists()) {
        debugPrint("❌ Trimmed video file does NOT exist after trim!");
        return null;
      }

      // === FFmpeg create thumbnail ===
      final thumbCmd =
          '-i "$outputPathVideoTrim" -ss 1 -frames:v 1 -vf scale=320:-1 "$outputPath"';

      final thumbSession = await FFmpegKit.execute(thumbCmd);
      final thumbState = await thumbSession.getState();
      final thumbCode = await thumbSession.getReturnCode();

      debugPrint("THUMB STATE: $thumbState");
      debugPrint("THUMB CODE: $thumbCode");

      if (!ReturnCode.isSuccess(thumbCode)) {
        debugPrint(
            "❌ Thumbnail creation failed: ${await thumbSession.getAllLogsAsString()}");
        return null;
      }

      await Future.delayed(const Duration(milliseconds: 500));

      if (!await File(outputPath).exists()) {
        debugPrint("❌ Thumbnail file NOT FOUND after creation!");
        return null;
      }

      // final thumbnailInfo = await getImageInfo(outputPath);

      // return FFmpegVideoResult(
      //     outputPath, thumbSession, videoInfo, thumbnailInfo);
      return FFmpegVideoResult(
          outputPath, thumbSession, videoInfo, null);
    } catch (e) {
      return null;
    }
  }

  static Future<FFprobeVideoInfo> getVideoInfo(String inputPath) async {
    // Construct FFprobe command to get video duration
    var session = await FFprobeKit.getMediaInformation(inputPath);
    var information = session.getMediaInformation();

    var duration = information?.getDuration();
    var properties = information?.getAllProperties();
    var size = information?.getSize();
    var bitrate = information?.getBitrate();

    var width = properties?["streams"][0]["width"]??0;
    var height = properties?["streams"][0]["height"]??0;

    return FFprobeVideoInfo(width, height, duration, size, bitrate, session);
  }

  static Future<FFprobeImageInfo?> getImageInfo(String inputPath) async {
    final cmd =
        '-v quiet -print_format json -show_format -show_streams "$inputPath"';
    final session = await FFprobeKit.execute(cmd);
    final output = await session.getOutput();

    if (output == null || output.trim().isEmpty) {
      if (kDebugMode) {
        print("⚠️ FFprobe returned empty output");
      }
      return null;
    }

    final data = jsonDecode(output);

    final streams = data['streams'] as List?;
    if (streams == null || streams.isEmpty) return null;

    final stream = streams.first;

    final width = stream['width'] ?? 0;
    final height = stream['height'] ?? 0;

    final size = data['format']?['size']?.toString();

    return FFprobeImageInfo(width, height, size);
  }

  static Future<double> getVideoDuration(String inputPath) async {
    // Construct FFprobe command to get video duration
    var session = await FFprobeKit.getMediaInformation(inputPath);
    var information = session.getMediaInformation();

    var duration = information?.getDuration();

    return double.parse(duration!);
  }

  // static Future<List<String>> splitVideo(
  //     String inputPath, int numSegments) async {
  //   var durationResult = await getVideoDuration(inputPath);
  //   double videoDuration = durationResult;

  //   // Calculate duration for each segment
  //   double segmentDuration = videoDuration / numSegments;

  //   // Construct FFmpeg commands to split the video
  //   List<String> outputPaths = [];
  //   for (int i = 0; i < numSegments; i++) {
  //     String outputPath = inputPath.replaceAll(
  //         '.mp4', '_segment_$i.mp4'); // Change output path for each segment
  //     outputPaths.add(outputPath);

  //     double startTime = i * segmentDuration;
  //     String ffmpegCommand =
  //         '-i $inputPath -ss $startTime -t $segmentDuration -c:v copy -c:a copy $outputPath';

  //     // Execute FFmpeg command
  //     await FFmpegKit.execute(ffmpegCommand);
  //   }

  //   return outputPaths; // FFmpeg session is not used in this case
  // }

  // static Future<FFmpegVideoResult?> compressVideo(
  //     String inputPath) async {
  //   // Construct FFmpeg command to compress the video

  //   inputPath = await _fixUnicodeFileName(inputPath);
  //   final videoInfoCurrent = await getVideoInfo(inputPath);
  //   String extension = inputPath.split('.').last;
  //   String outputPath =
  //       inputPath.replaceAll('.$extension', '_muted.$extension');

  //   // String ffmpegCommand = '-i $inputPath -b:v ${bitrate}M $outputPath';
  //   final sizeVideoCurrent =
  //       double.parse(videoInfoCurrent.size ?? '0.0').toInt();
  //   if (sizeVideoCurrent == 0.0) {
  //     return null;
  //   }
  //   final ffmpegCommand =
  //       '-i "$inputPath" -c:v h264_videotoolbox -b:v ${sizeVideoCurrent / 2}k -c:a aac "$outputPath"';

  //   // Execute FFmpeg command
  //   var session = await FFmpegKit.execute(ffmpegCommand);
  //   final state = await session.getState();
  //   final code = await session.getReturnCode();

  //   debugPrint("compress STATE: $state");
  //   debugPrint("compress CODE: $code");
  //   final videoInfo = await getVideoInfo(outputPath);

  //   return FFmpegVideoResult(outputPath, session, videoInfo, null);
  // }

  // static Future<FFmpegVideoResult?> compressVideoEnum(
  //     String inputPath, VideoKitQuality quality) async {
  //   inputPath = await _fixUnicodeFileName(inputPath);

  //   final dir = p.dirname(inputPath);
  //   final nameWithoutExt = p.basenameWithoutExtension(inputPath);
  //   final ext = p.extension(inputPath);
  //   final outputPath = p.join(dir, '${nameWithoutExt}_compressed$ext');

  //   final crf = quality.crfValue;
  //   final ffmpegCommand =
  //       '-i "$inputPath" -c:v libx264 -crf $crf -preset ultrafast -c:a aac "$outputPath"';

  //   // ===== 4. Execute =====
  //   final session = await FFmpegKit.execute(ffmpegCommand);

  //   final state = await session.getState();
  //   final code = await session.getReturnCode();

  //   debugPrint("compress STATE: $state");
  //   debugPrint("compress CODE: $code");

  //   if (!ReturnCode.isSuccess(code)) {
  //     debugPrint('❌ Compress failed: ${await session.getAllLogsAsString()}');
  //     return null;
  //   }

  //   await Future.delayed(const Duration(milliseconds: 200));

  //   if (!await File(outputPath).exists()) {
  //     debugPrint("❌ Compressed file not found: $outputPath");
  //     return null;
  //   }

  //   final videoInfo = await getVideoInfo(outputPath);

  //   return FFmpegVideoResult(outputPath, session, videoInfo, null);
  // }
}

Future<String> _fixUnicodeFileName(String path) async {
  final file = File(path);
  if (!await file.exists()) return path;

  final dir = file.parent.path;
  // final dir = p.dirname(path);

  final safeName =
      "f_${DateTime.now().microsecondsSinceEpoch}${_extension(path)}";
  final newPath = "$dir/$safeName";
  // return newPath;

  return (await file.copy(newPath)).path;
}

String _extension(String path) {
  return path.contains(".") ? path.substring(path.lastIndexOf(".")) : "";
}
