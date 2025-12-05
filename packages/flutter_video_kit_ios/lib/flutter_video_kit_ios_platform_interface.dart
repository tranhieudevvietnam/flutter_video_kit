import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'flutter_video_kit_ios_method_channel.dart';

abstract class FlutterVideoKitIosPlatform extends PlatformInterface {
  /// Constructs a FlutterVideoKitIosPlatform.
  FlutterVideoKitIosPlatform() : super(token: _token);

  static final Object _token = Object();

  static FlutterVideoKitIosPlatform _instance = MethodChannelFlutterVideoKitIos();

  /// The default instance of [FlutterVideoKitIosPlatform] to use.
  ///
  /// Defaults to [MethodChannelFlutterVideoKitIos].
  static FlutterVideoKitIosPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [FlutterVideoKitIosPlatform] when
  /// they register themselves.
  static set instance(FlutterVideoKitIosPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
  Future getThumbnail({required String input, required String output, required int width, required int height}) {
    throw UnimplementedError('getThumbnail() has not been implemented.');
  }
  Future<bool?> checkHDR({required String input}) {
    throw UnimplementedError('checkHDR() has not been implemented.');
  }
  Future<String?> convertVideoHDR({required String input}) {
    throw UnimplementedError('convertVideoHDR() has not been implemented.');
  }
}
