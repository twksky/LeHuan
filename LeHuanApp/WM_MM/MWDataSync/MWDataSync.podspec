#
# Be sure to run `pod lib lint MWDataSync.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWDataSync'
  s.version          = '1.1.1'
  s.summary          = '默往数据同步框架'

  s.description      = <<-DESC
  默往数据同步框架
  1、修复不同模型复用字段的问题
                       DESC

  s.homepage         = 'git@182.92.161.213:ios/private_oc/MWDataSync.git'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'git@182.92.161.213:ios/private_oc/MWDataSync.git', :tag => s.version.to_s }
  s.ios.deployment_target = '9.0'
  s.source_files = 'MWDataSync/Classes/**/*'
  s.public_header_files = 'Pod/Classes/**/MWDataSync.h'
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true
  
end
