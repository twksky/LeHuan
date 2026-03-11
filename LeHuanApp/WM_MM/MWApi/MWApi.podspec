#
# Be sure to run `pod lib lint MWApi.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWApi'
  s.version          = '1.10.4'
  s.summary          = '默往网络请求框架'
  s.description      = <<-DESC
  1、修复bug:下载失败的判断加上状态判断
                       DESC
                       
  s.homepage         = 'http://182.92.161.213/ios/framework/MWApi.git'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'http://182.92.161.213/ios/framework/MWApi.git', :tag => s.version.to_s }

  s.ios.deployment_target = '9.0'
  s.dependency 'YYModel'
  s.dependency 'AFNetworking'
  s.vendored_frameworks = "MWApi/**/*.{framework}"
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true
                       
end
