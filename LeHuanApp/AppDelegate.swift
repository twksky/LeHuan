//
//  AppDelegate.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit
import Cupcake

import YYModel

@main
class AppDelegate: UIResponder, UIApplicationDelegate {



    func application(_ application: UIApplication, didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?) -> Bool {
        // Override point for customization after application launch.
        
        UIApplication.shared.isIdleTimerDisabled = true
        
        GCModuleService.lh_dele()
        
//        UserDefaults.standard.removeObject(forKey: LH_LHUserDB_Key)
//        UserDefaults.standard.removeObject(forKey: LH_LHTieDB_Key)
//        UserDefaults.standard.removeObject(forKey: LH_LHDyDB_Key)
//        UserDefaults.standard.removeObject(forKey: LH_LHZanDB_Key)
//        UserDefaults.standard.removeObject(forKey: LH_LHLikeDB_Key)
//        UserDefaults.standard.removeObject(forKey: LH_LHCollectDB_Key)
//        UserDefaults.standard.removeObject(forKey: LH_LHHisDB_Key)
//        UserDefaults.standard.synchronize()
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: #function) { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
        return true
    }

    // MARK: UISceneSession Lifecycle

    func application(_ application: UIApplication, configurationForConnecting connectingSceneSession: UISceneSession, options: UIScene.ConnectionOptions) -> UISceneConfiguration {
        // Called when a new scene session is being created.
        // Use this method to select a configuration to create the new scene with.
        return UISceneConfiguration(name: "Default Configuration", sessionRole: connectingSceneSession.role)
    }

    func application(_ application: UIApplication, didDiscardSceneSessions sceneSessions: Set<UISceneSession>) {
        // Called when the user discards a scene session.
        // If any sessions were discarded while the application was not running, this will be called shortly after application:didFinishLaunchingWithOptions.
        // Use this method to release any resources that were specific to the discarded scenes, as they will not return.
    }
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    
    //mark************************************************************************************************************************
    
//    func lh_socket_act(){
//
////        "{\"loginType\":5,\"cellphone\":13826435126,\"source\":\"zrl\",\"yd\":{},\"deviceInfo\":{\"brand\":\"Google\",\"phoneModel\":\"2107119DC\",\"deviceID\":\"GoogleTestPhoneDevice\",\"oaID\":\"64695b10a4642620\",\"androidID\":\"5eec5fef2d2f5428\"},\"password\":\"123456\",\"account\":\"13826435126\",\"riskToken\":\"tINAb37dUr0V70ptBe_deWUvD36Wkje2UfkKLA==\",\"package\":\"com.mengyuan.and\",\"appId\":1004}"
//        
//        var param:Pb_LoginArg = Pb_LoginArg()
//        param.loginType = .password
//        param.cellphone = 13826435126
//        param.source = "zrl"
//        param.yd = Pb_WangYiYunDun()
//        param.deviceInfo = LHSocketTool.deviceInfoFunc()
//        param.password = "123456"
//        param.account = "13826435126"
//        param.riskToken = "tINAb37dUr0V70ptBe_deWUvD36Wkje2UfkKLA=="
//        param.package = "com.mengyuan.and"
////        param.appID = 1004//其他接口3003
//        param.appID = 3003//其他接口3003
//        
//        LHSocketTool.sendData(op: GCReqOp.reqOp_LoginAndRegister, dataString: param.customJsonString()) { result in
//            
//            var options = JSONDecodingOptions()
//            options.ignoreUnknownFields = true
//            
//            do {
//                let loginReply = try Pb_LoginReply(jsonString: result.description ,options: options)
//                // 使用 loginReply
//                print(loginReply.user.nickname)
//            } catch {
//                //illegalNull
//                print("解析失败: \(error)")
//            }
//
//        } failure: { result in
//            
//        }
//    }


}

