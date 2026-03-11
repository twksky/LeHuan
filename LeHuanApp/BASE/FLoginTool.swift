//
//  FLoginTool.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit

@objcMembers
class FLoginTool: NSObject {
    
    static let shared: FLoginTool = {
        let instance = FLoginTool()
        // setup code
        print("swift-登录初始化~~~~~~~~~~~~~");
        return instance
    }()
    
    private override init() {
        super.init()
    }
    
    public func swift_flogin(){
        if (LHCache.lh_config_review()){
            print("省")
            Global_Login_Status = .visitor;
            let homenav = LHBaseNavigationController(rootViewController: LHBaseTabBarController())
            Global_LH_Windows.rootViewController = homenav
        }else{
            print("非省")
            self.lh_goooooooooo()
        }
    }
    
    func lh_goooooooooo(){
        if ((LHCache.shared.lhUserModel?.user) != nil) {
            
            LHAccountManager.lh_config_login(LHCache.shared.lhUserModel!.yy_modelToJSONString()!)
            
            if Global_Login_Status == .user_6_Succuss{
                if (LHCache.lh_config_review()){
                    let homenav = LHBaseNavigationController(rootViewController: LHBaseTabBarController())
                    Global_LH_Windows.rootViewController = homenav
                } else {
                    let homenav = LHBaseNavigationController(rootViewController: GCTabBarController())
                    Global_LH_Windows.rootViewController = homenav
                }
            }else{
                Global_Login_Status = .user_6
                //走op6
                ///完善资料 参数:RefreshTokenArg 响应:RefreshTokenReply */
                let sdb:RefreshTokenArg = RefreshTokenArg()
                let info:DeviceInfo = LHSocketTool.deviceInfoFunc()
                
                sdb.deviceInfo = info;
                sdb.reconnect = false;
                
                sdb.version = 100
                sdb.os = 100
                sdb.authKey = LHCache.shared.lhUserModel!.authKey
                sdb.source = "apple"
                
                let ps = sdb.yy_modelToJSONString() ?? ""
                
                print(ps)
                
                LHSocketTool.sendOP6Data(dataString: ps) { result in
                    
                    print("准备处理 : 6-6-6-6-6-6")
                    
                    Global_Login_Status = .user_6_Succuss
                    
                    LHCache.shared.lhUserModel!.user = GCLoginReplyModel.yy_model(withJSON: result)?.user
                    LHCache.shared.lhUserModel!.offlineTime = GCLoginReplyModel.yy_model(withJSON: result)?.offlineTime ?? 0
                    //10-200-{}
                    LHCache.lh_config_login(model: LHCache.shared.lhUserModel!)
                    LHAccountManager.lh_config_login(LHCache.shared.lhUserModel!.yy_modelToJSONString()!)
                    FLoginTool.shared.swift_flogin()
                    
                } failure: { result in
                    
                    print("准备处理失败 : 6-6-6-6-6-6")
                    
//                    Global_lh_Current_VC.view.showmsg(result)
                    Global_lh_Current_VC.view.showmsg("自动登陆失败")
                    self.swift_flogout()
                }
                
            }
        }else{
            Global_Login_Status = .none;
            let loginnav = LHBaseNavigationController(rootViewController: LHLoginViewController())
            Global_LH_Windows.rootViewController = loginnav
        }
    }
    
    public func swift_flogout(){
        Global_Login_Status = .none;
        LHCache.lh_config_out()
        LHAccountManager.lh_config_logout()
        if let viewController = UIStoryboard(name: "Main", bundle: nil).instantiateInitialViewController() {
            let viewControllerNav = LHBaseNavigationController(rootViewController: viewController)
            Global_LH_Windows.rootViewController = viewControllerNav
        }
    }
    
}

extension String {
    func localized() -> String {
        let path = Bundle.main.path(forResource: "en", ofType: "lproj")
        guard let path = path else {return self}
        let bundle = Bundle(path: path)
        guard let bundle = bundle else {return self}
        return bundle.localizedString(forKey: self, value: nil, table: nil)
    }
}

