Pod::Spec.new do |s|
  s.name = "MWAlerter"
  s.version = "3.0"
  s.summary = "\u5F39\u7A97\u7EC4\u4EF6"
  s.license = {"type"=>"MIT", "file"=>"LICENSE"}
  s.authors = {"Alfie"=>"418983798@qq.com"}
  s.homepage = "https://github.com/yxh418983798/MWAlerter"
  s.description = "1\u3001\u5F39\u7A97\u91CD\u6784\uFF0C\u6301\u7EED\u8FED\u4EE3\u4E2D..."
  s.source = { :path => '.' }

  s.ios.deployment_target    = '9.0'
  s.ios.vendored_framework   = 'ios/MWAlerter.embeddedframework/MWAlerter.framework'
end
