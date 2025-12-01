
import 'flutter_video_kit_ios_platform_interface.dart';

class FlutterVideoKitIos {
  Future<String?> getPlatformVersion() {
    return FlutterVideoKitIosPlatform.instance.getPlatformVersion();
  }
  Future<bool> getThumbnail({required String input, required String output, required int width, required int height}) {
    return FlutterVideoKitIosPlatform.instance.getThumbnail(input: input, output: output, width: width, height: height);
  }
}
