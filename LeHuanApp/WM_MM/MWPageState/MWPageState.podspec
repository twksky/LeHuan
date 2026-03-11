#
# Be sure to run `pod lib lint MWPageState.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWPageState'
  s.version          = '1.3.2'
  s.summary          = '默往页面状态控制组件'
  s.description      = <<-DESC
  1、修复图片按钮点击无响应的问题
                       DESC

  s.homepage         = 'git@192.168.199.108:ios/framework/MWPageState.git'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'http://182.92.161.213/ios/framework/MWPageState.git', :tag => s.version.to_s }
  s.ios.deployment_target = '9.0'
  s.vendored_frameworks = "MWPageState/**/*.{framework}"
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true
end
