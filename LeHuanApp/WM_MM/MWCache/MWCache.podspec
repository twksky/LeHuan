Pod::Spec.new do |s|
  s.name = "MWCache"
  s.version = "2.2.2"
  s.summary = "\u9ED8\u5F80\u8F7B\u91CF\u7EA7\u6570\u636E\u5B58\u50A8\u6846\u67B6"
  s.license = {"type"=>"MIT", "file"=>"LICENSE"}
  s.authors = {"Alfie"=>"418983798@qq.com"}
  s.homepage = "http://192.168.199.108/ios/module_oc/MWCache.git"
  s.description = "1\u3001\u4FEE\u590DGroup\u8BBE\u7F6E\u65F6\u7684bug"
  s.source = { :path => '.' }

  s.ios.deployment_target    = '9.0'
  s.vendored_frameworks = "MWCache/MWCache.embeddedframework/*.{framework}"
  s.dependency 'YYModel'
  s.dependency 'YYCache'
end
