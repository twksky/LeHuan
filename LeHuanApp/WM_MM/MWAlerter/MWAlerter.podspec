#
# Be sure to run `pod lib lint MWAlerter.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWAlerter'
  s.version          = '3.0.1'
  s.summary          = '弹窗组件'
  s.description      = <<-DESC
  1、弹窗重构，持续迭代中...
  2、修复iOS14底部列表分割线问题
  DESC
  s.homepage         = 'https://github.com/yxh418983798/MWAlerter'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'git@182.92.161.213:ios/private_oc/mwalerter.git', :tag => s.version.to_s }
  s.ios.deployment_target = '9.0'
  s.source_files = 'MWAlerter/Classes/**/*'
  s.dependency 'Masonry'

  s.public_header_files = 'MWAlerter/Classes/{MWAlerter,MWAlerterMaker,MWAlerterStyle,MWAlerterDefines,MWAlerterDelegate,MWMenuItem,UIViewController+MWAlerter,UIView+MWAlerter,MWAlerterSupplementItem}.h'
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true
end
