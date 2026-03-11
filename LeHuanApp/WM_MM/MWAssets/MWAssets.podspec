#
# Be sure to run `pod lib lint MWAssets.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWAssets'
  s.version          = '1.3.7'
  s.summary          = '默往资源加载/国际化组件 '

  s.description      = <<-DESC
  新增多语言的镜像布局适配，兼容系统控制器镜像，系统特殊控件镜像，镜像文本对齐问题，新增对齐镜像控制
                       DESC

  s.homepage         = 'https://github.com/Alfie/MWAssets'
  # s.screenshots     = 'www.example.com/screenshots_1', 'www.example.com/screenshots_2'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'http://182.92.161.213/ios/framework/MWAssets.git', :tag => s.version.to_s }
  # s.social_media_url = 'https://twitter.com/<TWITTER_USERNAME>'

  s.ios.deployment_target = '9.0'
  s.vendored_frameworks = "MWAssets/**/*.{framework}"
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true


end
