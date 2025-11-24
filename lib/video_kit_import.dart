library video_kit;

import 'dart:convert';
import 'dart:io';

import 'package:ffmpeg_kit_flutter_new/ffmpeg_kit.dart';
import 'package:ffmpeg_kit_flutter_new/ffprobe_kit.dart';
import 'package:ffmpeg_kit_flutter_new/media_information_session.dart';
import 'package:ffmpeg_kit_flutter_new/return_code.dart';
import 'package:flutter/foundation.dart';

// ignore: depend_on_referenced_packages
import 'package:path/path.dart' as p;

import 'package:ffmpeg_kit_flutter_new/ffmpeg_session.dart';

part 'video_kit.dart';
part './models/FFmpegResult.dart';
part './models/FFprobeResult.dart';
part './models/FFprobeVideoInfo.dart';
part './models/FFprobeImageInfo.dart';