#
# To learn more about a Podspec see http://guides.cocoapods.org/syntax/podspec.html.
# Run `pod lib lint flutter_video_kit_ios.podspec` to validate before publishing.
#
Pod::Spec.new do |s|
  s.name             = 'flutter_video_kit_ios'
  s.version          = '0.0.1'
  s.summary          = 'A new Flutter plugin project.'
  s.description      = <<-DESC
A new Flutter plugin project.
                       DESC
  s.homepage         = 'http://example.com'
  s.license          = { :file => '../LICENSE' }
  s.author           = { 'Your Company' => 'email@example.com' }
  s.source           = { :path => '.' }
  s.source_files = 'Classes/**/*'
  s.dependency 'Flutter'
  s.platform = :ios, '13.0'

  s.static_framework = true
  s.requires_arc = true


  # Flutter.framework does not contain a i386 slice.
  # s.pod_target_xcconfig = { 'DEFINES_MODULE' => 'YES', 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386' }

  s.pod_target_xcconfig = { 
    'DEFINES_MODULE' => 'YES', 
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'i386 arm64',
    'FRAMEWORK_SEARCH_PATHS' => '"$(PODS_TARGET_SRCROOT)/Frameworks"',
  }
  s.swift_version = '5.0'


  s.static_framework = true


  # s.default_subspec = 'video'

  # s.subspec 'video' do |ss|
  #   s.prepare_command = <<-CMD
  #     if [ ! -d "./Frameworks" ]; then
  #       chmod +x ../scripts/setup_ios.sh
  #       ../scripts/setup_ios.sh
  #       fi
  #   CMD
  # end

  # s.vendored_frameworks = 'Frameworks/ffmpegkit.framework',
  #                         'Frameworks/libavcodec.framework',
  #                         'Frameworks/libavdevice.framework',
  #                         'Frameworks/libavfilter.framework',
  #                         'Frameworks/libavformat.framework',
  #                         'Frameworks/libavutil.framework',
  #                         'Frameworks/libswresample.framework',
  #                         'Frameworks/libswscale.framework'


  s.default_subspec = 'full-gpl'

  s.subspec 'full-gpl' do |ss|
    s.prepare_command = <<-CMD
      if [ ! -d "./Frameworks" ]; then
        chmod +x ../scripts/setup_ios.sh
        ../scripts/setup_ios.sh
        fi
    CMD
  end

  s.vendored_frameworks = 'Frameworks/ffmpegkit.framework',
                          'Frameworks/libavcodec.framework',
                          'Frameworks/libavdevice.framework',
                          'Frameworks/libavfilter.framework',
                          'Frameworks/libavformat.framework',
                          'Frameworks/libavutil.framework',
                          'Frameworks/libswresample.framework',
                          'Frameworks/libswscale.framework'


  # s.default_subspec = 'min-gpl'

  # s.subspec 'min-gpl' do |ss|
  #   s.prepare_command = <<-CMD
  #     if [ ! -d "./Frameworks" ]; then
  #       chmod +x ../scripts/setup_ios.sh
  #       ../scripts/setup_ios.sh
  #       fi
  #   CMD
  # end

  # s.vendored_frameworks = 'Frameworks/ffmpegkit.framework',
  #                         'Frameworks/libavcodec.framework',
  #                         'Frameworks/libavdevice.framework',
  #                         'Frameworks/libavfilter.framework',
  #                         'Frameworks/libavformat.framework',
  #                         'Frameworks/libavutil.framework',
  #                         'Frameworks/libswresample.framework',
  #                         'Frameworks/libswscale.framework'

  s.libraries = 'z', 'bz2', 'iconv', 'c++'
  s.frameworks = 'AudioToolbox', 'VideoToolbox', 'CoreMedia', 'AVFoundation'

  # If your plugin requires a privacy manifest, for example if it uses any
  # required reason APIs, update the PrivacyInfo.xcprivacy file to describe your
  # plugin's privacy impact, and then uncomment this line. For more information,
  # see https://developer.apple.com/documentation/bundleresources/privacy_manifest_files
  # s.resource_bundles = {'flutter_video_kit_ios_privacy' => ['Resources/PrivacyInfo.xcprivacy']}
end
