#
# Be sure to run `pod lib lint MWVoiceConverter.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWVoiceConverter'
  s.version          = '1.0.4'
  s.summary          = '默往 语音转化 wav < - > amr '

  
  s.homepage         = 'http://192.168.199.108/ios/module_oc/MWVoiceConverter'
  # s.screenshots     = 'www.example.com/screenshots_1', 'www.example.com/screenshots_2'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'xu' => '252697349.qq.com' }
  s.source           = { :git => 'http://192.168.199.108/ios/module_oc/MWVoiceConverter.git', :tag => s.version.to_s }
  # s.social_media_url = 'https://twitter.com/<TWITTER_USERNAME>'

  s.ios.deployment_target = '9.0'
  
  s.pod_target_xcconfig = {
    'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64',
#    'ENABLE_BITCODE' => 'NO',
    'OTHER_LDFLAGS'  =>  '-lObjC'
  }

  s.subspec 'LibCover' do |ss|
    # 源代码
    ss.source_files = 'MWVoiceConverter/LibCover/converter/*.{h,m,mm,c}'

    ss.vendored_library = ['MWVoiceConverter/LibCover/lib/libopencore-amrnb.a','MWVoiceConverter/LibCover/lib/libopencore-amrwb.a','MWVoiceConverter/LibCover/lib/libvo-amrwbenc.a']
    ss.libraries = ['c++', 'sqlite3','stdc++', 'z']
    ss.frameworks = ['AVFoundation', 'AudioToolbox' ,'Foundation']
    #    ss.requires_arc = true

  end

  
  
end
