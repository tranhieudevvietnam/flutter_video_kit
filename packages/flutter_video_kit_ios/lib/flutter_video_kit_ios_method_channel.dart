import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'flutter_video_kit_ios_platform_interface.dart';

/// An implementation of [FlutterVideoKitIosPlatform] that uses method channels.
class MethodChannelFlutterVideoKitIos extends FlutterVideoKitIosPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('flutter_video_kit_ios');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }

  @override
  Future<bool> getThumbnail({required String input, required String output, required int width, required int height}) async {
    try {
      if (Platform.isIOS) {
        final result = await methodChannel.invokeMethod<bool>('getThumbnail', {
          'srcFile': input,
          'destFile': output,
          'width': width,
          'height': height,
        });
        return result ?? false;
      } else {
        return false;
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<bool?> checkHDR({required String input}) async{
    try {
      if (Platform.isIOS) {
        final result = await methodChannel.invokeMethod('checkHDR', {
          'srcFile': input,
        });
        return result ;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }

  @override
  Future<String?> convertVideoHDR({required String input}) async{
   try {
      if (Platform.isIOS) {
        final result = await methodChannel.invokeMethod('convertVideo', {
          'srcFile': input,
        });
        return result??input;
      } else {
        return null;
      }
    } catch (e) {
      rethrow;
    }
  }
}
