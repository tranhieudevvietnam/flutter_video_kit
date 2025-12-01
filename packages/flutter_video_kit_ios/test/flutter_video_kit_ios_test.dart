import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_video_kit_ios/flutter_video_kit_ios.dart';
import 'package:flutter_video_kit_ios/flutter_video_kit_ios_method_channel.dart';
import 'package:flutter_video_kit_ios/flutter_video_kit_ios_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class MockFlutterVideoKitIosPlatform
    with MockPlatformInterfaceMixin
    implements FlutterVideoKitIosPlatform {

  @override
  Future<String?> getPlatformVersion() => Future.value('42');
  
  @override
  Future<bool> getThumbnail({required String input, required String output, required int width, required int height}) {
    throw UnimplementedError();
  }
}

void main() {
  final FlutterVideoKitIosPlatform initialPlatform = FlutterVideoKitIosPlatform.instance;

  test('$MethodChannelFlutterVideoKitIos is the default instance', () {
    expect(initialPlatform, isInstanceOf<MethodChannelFlutterVideoKitIos>());
  });

  test('getPlatformVersion', () async {
    FlutterVideoKitIos flutterVideoKitIosPlugin = FlutterVideoKitIos();
    MockFlutterVideoKitIosPlatform fakePlatform = MockFlutterVideoKitIosPlatform();
    FlutterVideoKitIosPlatform.instance = fakePlatform;

    expect(await flutterVideoKitIosPlugin.getPlatformVersion(), '42');
  });
}
