Pod::Spec.new do |s|
  s.name = "MWDataSync"
  s.version = "1.1.0"
  s.summary = "\u9ED8\u5F80\u6570\u636E\u540C\u6B65\u6846\u67B6"
  s.license = {"type"=>"MIT", "file"=>"LICENSE"}
  s.authors = {"Alfie"=>"418983798@qq.com"}
  s.homepage = "git@182.92.161.213:ios/private_oc/MWDataSync.git"
  s.description = "\u9ED8\u5F80\u6570\u636E\u540C\u6B65\u6846\u67B6"
  s.source = { :path => '.' }

  s.ios.deployment_target    = '9.0'
  s.ios.vendored_framework   = 'ios/MWDataSync.embeddedframework/MWDataSync.framework'
end
