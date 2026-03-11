#
# Be sure to run `pod lib lint MWFURenderKit.podspec' to ensure this is a
# valid spec before submitting.
#
# Any lines starting with a # are optional, but their use is encouraged
# To learn more about a Podspec see https://guides.cocoapods.org/syntax/podspec.html
#

Pod::Spec.new do |s|
  s.name             = 'MWFURenderKit'
  s.version          = '8.2.0.1'
  s.summary          = 'FURenderKit-lite的本地管理库'
  s.description      = <<-DESC
TODO: Add long description of the pod here.
                       DESC

  s.homepage         = 'https://github.com/Alfie/MWFURenderKit'
  s.license          = { :type => 'MIT', :file => 'LICENSE' }
  s.author           = { 'Alfie' => '418983798@qq.com' }
  s.source           = { :git => 'git@182.92.161.213:ios/framework/MWFURenderKit.git', :tag => s.version.to_s }
  s.ios.deployment_target = '9.0'
  s.vendored_frameworks = "MWFURenderKit/**/*.{framework}"
  s.resource = ['MWFURenderKit/Assets/ai_face_processor_lite.bundle','MWFURenderKit/Assets/face_beautification.bundle','MWFURenderKit/Assets/ai_face_processor.bundle']
  s.pod_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.user_target_xcconfig = { 'EXCLUDED_ARCHS[sdk=iphonesimulator*]' => 'arm64' }
  s.static_framework = true
  
#  s.source_files = 'MWFURenderKit/Classes/**/*'
  
  # s.resource_bundles = {
  #   'MWFURenderKit' => ['MWFURenderKit/Assets/*.png']
  # }

  # s.public_header_files = 'Pod/Classes/**/*.h'
  # s.frameworks = 'UIKit', 'MapKit'
  # s.dependency 'AFNetworking', '~> 2.3'
end
