//
//  LHCache.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/9.
//

import UIKit

let LH_LHCacheUser_Key = "LH_LHCacheUser_Key"
let LH_LHCache_Key = "LH_LHCache_Key"

@objcMembers
class LHCache: LHDB {
    
    var lhUserModel:GCLoginReplyModel? = GCLoginReplyModel() {
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeUSERsandbox(fno)
            }else{
                swift_removeUSER()
            }
        }
    }
    
    var model:LHCacheModel! = LHCacheModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHCache = {
        let instance = LHCache()
        // setup code
        var mmmmmmm:LHCacheModel = instance.swift_readuserinfosandbox()
        var uuuuuuu:GCLoginReplyModel = instance.swift_readUSERsandbox()
        instance.model = mmmmmmm
        instance.lhUserModel = uuuuuuu
        //赋值
        LHAccountManager.lh_config_login(uuuuuuu.yy_modelToJSONString()!)
        return instance
    }()
    
    private func swift_readuserinfosandbox() -> (LHCacheModel){
        return LHCacheModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHCache_Key) as? String) ?? LHCacheModel()
    }
    
    private func swift_readUSERsandbox() -> (GCLoginReplyModel){
        do {
            
            let str:String =  UserDefaults.standard.value(forKey: LH_LHCacheUser_Key) as? String ?? ""
           
            let model:GCLoginReplyModel = GCLoginReplyModel.yy_model(withJSON: str) ?? GCLoginReplyModel();

            return model
        } catch {
            print("解析 JSON 到 Protobuf 失败: \(error)")
            return GCLoginReplyModel()
        }
        
    }
    
    private func swift_writeuserinfosandbox(_ user:LHCacheModel?){
        guard user != nil else { print("swift-配置为空"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHCache_Key)
        UserDefaults.standard.synchronize()
        
    }
    private func swift_writeUSERsandbox(_ user:GCLoginReplyModel?){
        
        guard user != nil else { print("swift-用户对象为空"); return }
//        let data:String = String(data:user!.data()!,encoding: .utf8)!
        let data:String = user!.yy_modelToJSONString() ?? "";
        UserDefaults.standard.set(data, forKey: LH_LHCacheUser_Key)
        UserDefaults.standard.synchronize()
    }
    
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHCache_Key)
        UserDefaults.standard.synchronize()
    }
    private func swift_removeUSER(){
        UserDefaults.standard.removeObject(forKey: LH_LHCacheUser_Key)
        UserDefaults.standard.synchronize()
    }
}


extension LHCache {
    //登录
    class func lh_config_login(model:GCLoginReplyModel){
        //AAAAA
        LHCache.shared.lhUserModel = model
        LHCache.shared.lhUserModel = LHCache.shared.lhUserModel;
        //BBBBBB
    }
    //登出
    class func lh_config_out(){
        LHCache.shared.lhUserModel = nil
        LHCache.shared.lhUserModel = LHCache.shared.lhUserModel

    }
    //状态
    class func lh_config_review() -> Bool{
//        if (LHCache.shared.lhUserModel?.user.id_p ?? 0 > 0) {
//            return ((LHCache.shared.lhUserModel?.user.review) != nil)
//        }else{
//            return true
//        }
        //debug 测试模式
//        return false
        return true
    }
//    class func lh_config_(){
//        
//    }

}
