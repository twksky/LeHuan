#
# Be sure to run `pod lib lint MWPlayer.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWPlayer'
  s.version          = '1.3.3'
  s.summary          = '默往播放器'

  s.description      = <<-DESC
  1、修复播放音频闪退问题
  2、优化音频解码卡顿问题
  3、播放进度回调，新增当前item
  4、item新增userInfo参数
  
  修复播放语音第一帧丢失的问题, => 1.3.3

  DESC

  s.homepage         = 'https://github.com/Alfie/MWPlayer'
  # s.screenshots     = 'www.example.com/screenshots_1', 'www.example.com/screenshots_2'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'git@gitee.com:alfie_418983798/mwplayer.git', :tag => s.version.to_s }
  # s.social_media_url = 'https://twitter.com/<TWITTER_USERNAME>'
  s.ios.deployment_target = '9.0'
  
  s.dependency 'MWApi'
  s.dependency 'AFModule', '1.5.0'
  
  s.source_files = 'MWPlayer/Classes/**/*'
  s.public_header_files = 'Pod/Classes/**/{MWAudioPlayer,MWPlayerDefine,MWAudioItem}.h'
  
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true
  
  # s.resource_bundles = {
  #   'MWPlayer' => ['MWPlayer/Assets/*.png']
  # }

   s.frameworks = 'AVFoundation'

end
