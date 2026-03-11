platform :ios, "13.0"
install! "cocoapods", :disable_input_output_paths => true

target "LeHuanApp" do
    use_frameworks!
    pod "Alamofire"
    pod "Cupcake"
    pod "Masonry"
    pod "SDWebImage"
    pod "YYText"
    pod "YYImage"
    pod "YYModel"
    pod "FMDB"
    pod "AFModule"
    pod "AFPageClient", :path => "./LeHuanApp/WM_MM/AFPageClient", :inhibit_warnings => true
    pod "AppsFlyerFramework"
    pod "KVOController"
    pod "YYCategories"
    pod "AliyunOSSiOS"
    pod "AgoraRtcEngine_iOS/RtcBasic", "4.2.1"
    pod "AGMCapturer_iOS", "2.0.1"
    pod "SDCycleScrollView"
    pod "QGVAPlayer"
    pod "MGSwipeTableCell"
    pod "AFBrowser", :path => "./LeHuanApp/WM_MM/AFBrowser", :inhibit_warnings => true
    pod "GCSocket", :path => "./LeHuanApp/WM_MM/GCSocket", :inhibit_warnings => true
    pod "MWAlerter", :path => "./LeHuanApp/WM_MM/MWAlerter", :inhibit_warnings => true
    pod "MWAmrRecord", :path => "./LeHuanApp/WM_MM/MWAmrRecord", :inhibit_warnings => true
    pod "MWApi", :path => "./LeHuanApp/WM_MM/MWApi", :inhibit_warnings => true
    pod "MWAssets", :path => "./LeHuanApp/WM_MM/MWAssets", :inhibit_warnings => true
    pod "MWCache", :path => "./LeHuanApp/WM_MM/MWCache", :inhibit_warnings => true
    pod "MWDataSync", :path => "./LeHuanApp/WM_MM/MWDataSync", :inhibit_warnings => true
    pod "MWFURenderKit", :path => "./LeHuanApp/WM_MM/MWFURenderKit", :inhibit_warnings => true
    pod "MWLottie", :path => "./LeHuanApp/WM_MM/MWLottie", :inhibit_warnings => true
    pod "MWPageState", :path => "./LeHuanApp/WM_MM/MWPageState", :inhibit_warnings => true
    pod "MWPlayer", :path => "./LeHuanApp/WM_MM/MWPlayer", :inhibit_warnings => true
    pod "MWUIKit", :path => "./LeHuanApp/WM_MM/MWUIKit", :inhibit_warnings => true
    pod "MWVoiceConverter", :path => "./LeHuanApp/WM_MM/MWVoiceConverter", :inhibit_warnings => true
    pod "OpenSSL-Universal", "~> 1.1.1100"
    pod "WechatOpenSDK-XCFramework", "~> 2.0.5"
    pod "RyukieSwifty/ScreenShield", :modular_headers => true
    pod "WCDB", "~> 1.0.7.5"
    pod "MJRefresh"
    pod "NerdyUI"
    # Swift 依赖
    pod "HandyJSON"
    pod "SwiftyJSON"
    pod "SVGAPlayer"
    pod "Toast-Swift"
    pod "AlignedCollectionViewFlowLayout"
    pod "DBSphereTagCloudSwift"
    # GPBMessage（Protobuf）
    pod "Protobuf"
end

post_install do |installer|
    installer.pods_project.targets.each do |target|
        target.build_configurations.each do |config|
            config.build_settings["EXPANDED_CODE_SIGN_IDENTITY"] = ""
            config.build_settings["CODE_SIGNING_REQUIRED"] = "NO"
            config.build_settings["ENABLE_BITCODE"] = "NO"
            config.build_settings["IPHONEOS_DEPLOYMENT_TARGET"] = "13.0"

            if target.name == "WCDB"
                config.build_settings["CLANG_CXX_LANGUAGE_STANDARD"] = "gnu++14"
                config.build_settings["CLANG_CXX_LIBRARY"] = "libc++"
                config.build_settings["ENABLE_USER_SCRIPT_SANDBOXING"] = "NO"
                config.build_settings["OTHER_CPLUSPLUSFLAGS"] = "$(inherited) -D_LIBCPP_ENABLE_CXX17_REMOVED_UNARY_BINARY_FUNCTION -D_LIBCPP_DISABLE_DEPRECATED_WARNINGS -Wno-error -Wno-pedantic"
                config.build_settings["GCC_WARN_INHIBIT_ALL_WARNINGS"] = "YES"
                config.build_settings["CLANG_WARN_QUOTED_INCLUDE_IN_FRAMEWORK_HEADER"] = "NO"
                config.build_settings["WARNING_CFLAGS"] = "$(inherited) -w -Wno-error"
                config.build_settings["OTHER_CFLAGS"] = "$(inherited) -w -Wno-error"
                config.build_settings["GCC_WARN_DEPRECATED_DECLARATIONS"] = "NO"
                config.build_settings["GCC_WARN_DOCUMENTATION_COMMENTS"] = "NO"
                config.build_settings["GCC_WARN_64_TO_32_BIT_CONVERSION"] = "NO"
                config.build_settings["GCC_WARN_UNGUARDED_AVAILABILITY"] = "NO"
                config.build_settings["GCC_WARN_ABOUT_RETURN_TYPE"] = "NO"
                config.build_settings["GCC_WARN_ABOUT_DEPRECATED_FUNCTIONS"] = "NO"
                config.build_settings["GCC_WARN_ABOUT_MISSING_FIELD_INITIALIZERS"] = "NO"
                config.build_settings["GCC_WARN_ABOUT_MISSING_PARENTHESES"] = "NO"
                config.build_settings['OTHER_CPLUSPLUSFLAGS'] = '$(inherited) -D_LIBCPP_ENABLE_CXX17_REMOVED_UNARY_BINARY_FUNCTION -D_LIBCPP_DISABLE_DEPRECATION_WARNINGS -D_LIBCPP_HARDENING_MODE=_LIBCPP_HARDENING_MODE_NONE -D_LIBCPP_ENABLE_CXX17_REMOVED_FEATURES'
                config.build_settings['CLANG_CXX_LANGUAGE_STANDARD'] = 'gnu++14'
                config.build_settings['GCC_C_LANGUAGE_STANDARD'] = 'gnu11'
            end
        end
    end

    # ========================================
    # 自动修复 WCDB C++ 兼容性问题
    # 解决 std::allocator 不支持 const 类型的问题
    # ========================================
    puts "🔧 正在修复 WCDB C++ 兼容性问题..."
    
    wcdb_path = File.join(installer.sandbox.root, 'WCDB')
    if Dir.exist?(wcdb_path)
      # 修复 abstract 目录中的 C++ 兼容性问题
      puts "📝 修复 abstract 目录中的 C++ 兼容性问题..."
      abstract_path = File.join(wcdb_path, 'objc/WCDB/abstract')
      if Dir.exist?(abstract_path)
        # 修复 std::list<const T> 为 std::list<T>
        system("find '#{abstract_path}' \\( -name '*.hpp' -o -name '*.cpp' \\) -print0 | xargs -0 sed -i '' 's/std::list<const /std::list</g'")
        
        # 修复 std::pair<const T, U> 为 std::pair<T, U>
        system("find '#{abstract_path}' \\( -name '*.hpp' -o -name '*.cpp' \\) -print0 | xargs -0 sed -i '' 's/std::pair<const /std::pair</g'")
        
        puts "  ✅ abstract 目录修复完成"
      end
      
      # 修复 interface 目录中的 C++ 兼容性问题
      puts "📝 修复 interface 目录中的 C++ 兼容性问题..."
      interface_path = File.join(wcdb_path, 'objc/WCDB/interface')
      if Dir.exist?(interface_path)
        # 修复 .h 文件中的 const 类型问题
        system("find '#{interface_path}' -name '*.h' -print0 | xargs -0 sed -i '' 's/std::list<const /std::list</g'")
        system("find '#{interface_path}' -name '*.h' -print0 | xargs -0 sed -i '' 's/std::initializer_list<const /std::initializer_list</g'")
        
        # 修复 .mm 文件中的 const 类型问题
        system("find '#{interface_path}' -name '*.mm' -print0 | xargs -0 sed -i '' 's/std::list<const /std::list</g'")
        system("find '#{interface_path}' -name '*.mm' -print0 | xargs -0 sed -i '' 's/std::initializer_list<const /std::initializer_list</g'")
        
        puts "  ✅ interface 目录修复完成"
      end
      
      puts "✅ WCDB C++ 兼容性问题修复完成！"
      puts "   修复内容："
      puts "   - std::list<const T> → std::list<T>"
      puts "   - std::pair<const T, const U> → std::pair<T, U>"
      puts "   - std::initializer_list<const T> → std::initializer_list<T>"
    else
      puts "⚠️  未找到 WCDB 目录，跳过 C++ 兼容性修复"
    end
end
