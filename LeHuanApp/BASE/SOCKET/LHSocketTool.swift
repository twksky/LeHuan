//
//  LHSocketTool.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import YYModel

import YYModel
import Cupcake

@objcMembers

class LHSocketTool: NSObject {
    
    let kmore_net_msg:Bool = true
    
    var serialQueue:DispatchQueue = DispatchQueue(label: "com.lh.serialQueue")
    var mqttQueue:DispatchQueue = DispatchQueue(label: "com.lhmqtt.serialQueue")
//    var concurrentQueue:DispatchQueue = DispatchQueue(label: "com.lh.concurrentQueue", attributes: .concurrent)
    
    func test(){
//        ios-websocket
    }
   
    //------------------
    private var instanceRun: Bool = false
    private var requstRunning: Bool = false
    
    static let sharedInstance: LHSocketTool = {
        let instance = LHSocketTool()
        
//        self.serialQueue = DispatchQueue(label: "com.lh.serialQueue")
//        self.concurrentQueue = DispatchQueue(label: "com.lh.concurrentQueue", attributes: .concurrent)
        
        return instance
    }()
    
    class func lrun(success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()){
        LHSocketTool.sharedInstance.run(withSuccess: success, failure: failure)
    }
    
    //登录
    class func sendData(op: GCReqOp,dataString:String,success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()) {

        return LHSocketTool.sharedInstance.sendData(op: op, param: dataString, success: success, failure: failure)
    }
    //op6验证
    class func sendOP6Data(dataString:String,success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()) {

        return LHSocketTool.sharedInstance.sendOP6Data(param: dataString, success: success, failure: failure)
    }
    //非登录
    class func OC_SendData(op: GCReqOp,dataString:String,success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()) {

        return LHSocketTool.sharedInstance.OC_SendData(op: op, param: dataString, success: success, failure: failure)
    }
    
    func run(withSuccess success: @escaping (String) -> Void, failure: @escaping (String) -> Void) {
        if requstRunning {
            return
        }
        
        requstRunning = true
        
        runFuncWithPerformAsyncOperation(success: { result in
            self.requstRunning = false
            self.instanceRun = true
            success(result)
        }, failure: { result in
            self.requstRunning = false
//            failure(result)
            Global_lh_Current_VC.view.showmsg(result)
        })
    }
    
    func sendOP6Data(param: String, success: @escaping (String) -> Void, failure: @escaping (String) -> Void) {
        if !instanceRun {
            if requstRunning {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.sendOP6Data(param: param, success: success, failure: failure)
                }
            } else {
                run(withSuccess: { result in
                    self.sendOP6Data(param: param, success: success, failure: failure)
                }, failure: { _ in })
            }
        } else {
            self.serialQueue.async {
                
                print("LHSocketTool_sendOP6Data : 6-6-6-6-6-6")
                
                let resultCString = ReConn(strdup(param.cString(using: .utf8)!))
                
                if let resultCString = resultCString {
                    let resultString = String(cString: resultCString, encoding: .utf8)
                    
                    let mmmmm:LHSocketModel = LHSocketModel.deserialize(from: resultString) ?? LHSocketModel()
                
                    DispatchQueue.main.async {
                        if mmmmm.code == 200 {
                            
                            if self.kmore_net_msg {
                                print("LHSocketTool_Get_from : 6-6-6-6-6-6-\(mmmmm.code)-\(mmmmm.data)")
                            } else {
                                print("LHSocketTool_Get_from : 6-6-6-6-6-6-\(mmmmm.code)")
                            }
                            
                            success(mmmmm.data)
                            
                        }else{
                            
                            if self.kmore_net_msg {
                                print("LHSocketTool_Get_from : 6-6-6-6-6-6-\(mmmmm.code)-\(mmmmm.msg)")
                            } else {
                                print("LHSocketTool_Get_from : 6-6-6-6-6-6-\(mmmmm.code)")
                            }
                            
                            failure(Str(mmmmm.msg))
                            
                        }
                    }
                    
                } else {
                    DispatchQueue.main.async {
                        failure("LHSocketTool_sendOP6Data error")
                    }
                }
            }
        }
    }
    
    func sendData(op: GCReqOp, param: String, success: @escaping (String) -> Void, failure: @escaping (String) -> Void) {
        if !instanceRun {
            if requstRunning {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.sendData(op: op, param: param, success: success, failure: failure)
                }
            } else {
                run(withSuccess: { result in
                    self.sendData(op: op, param: param, success: success, failure: failure)
                }, failure: { _ in })
            }
        } else {
            self.serialQueue.async {
                
                print("LHSocketTool_SendData : \(op.rawValue)")
                
                let resultCString = SendData(Int32(op.rawValue), strdup(param.cString(using: .utf8)!))
                
                if let resultCString = resultCString {
                    let resultString = String(cString: resultCString, encoding: .utf8)
                    
                    let mmmmm:LHSocketModel = LHSocketModel.deserialize(from: resultString) ?? LHSocketModel()
                    
                    DispatchQueue.main.async {
                        if mmmmm.code == 200 {
                            
                            if self.kmore_net_msg {
                                print("LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)-\(mmmmm.data)")
                            } else {
                                print("LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)")
                            }
                            
                            success(mmmmm.data)
                            
                        }else{
                            
                            if self.kmore_net_msg {
                                print("LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)-\(mmmmm.msg)")
                            } else {
                                print("LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)")
                            }
                            
                            failure(Str(mmmmm.msg))
                            
                        }
                    }
                    
                } else {
                    DispatchQueue.main.async {
                        failure("LHSocketTool_SendData error")
                    }
                }
            }
        }
    }
    
    private func runFuncWithPerformAsyncOperation(success: @escaping (String) -> Void, failure: @escaping (String) -> Void) {
        self.serialQueue.async {
            let input = "{\"domain\":\"106.52.91.242:6666\",\"source\":\"zrl\",\"ver\": 10101}"
            let resultCString = Run(strdup(input.cString(using: .utf8)!))
            
            if let resultCString = resultCString {
                let resultString = String(cString: resultCString, encoding: .utf8)
                print("LHSocketTool_Result from : \(resultString ?? "")")
                DispatchQueue.main.async {
                    if resultString == "success"{
                        success(resultString ?? "")
                    }else{
                        failure(resultString ?? "无数据返回")
                    }
                }
            } else {
                DispatchQueue.main.async {
                    failure("LHSocketTool_failure 错误")
                }
            }
        }
    }
    
    func OC_SendData(op: GCReqOp, param: String, success: @escaping (String) -> Void, failure: @escaping (String) -> Void) {
        if !instanceRun {
            if requstRunning {
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                    self.sendData(op: op, param: param, success: success, failure: failure)
                }
            } else {
                run(withSuccess: { result in
                    self.sendData(op: op, param: param, success: success, failure: failure)
                }, failure: { _ in })
            }
        } else {
            self.serialQueue.async {
                
                print("LHSocketTool_SendData : \(op.rawValue)")
                
                let resultCString = SendData(Int32(op.rawValue), strdup(param.cString(using: .utf8)!))
                
                if let resultCString = resultCString {
                    let resultString = String(cString: resultCString, encoding: .utf8)
                    
                    let mmmmm:LHSocketModel = LHSocketModel.deserialize(from: resultString) ?? LHSocketModel()
                
                    DispatchQueue.main.async {
                        if mmmmm.code == 200 {
                            
                            if self.kmore_net_msg {
                                print("OC_LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)-\(mmmmm.data)")
                            } else {
                                print("OC_LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)")
                            }
                            
//                            success(mmmmm.data)
                            success(resultString ?? "")
                        }else{
                            
                            if self.kmore_net_msg {
                                print("OC_LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)-\(mmmmm.msg)")
                            } else {
                                print("OC_LHSocketTool_Get_from : \(mmmmm.op)-\(mmmmm.code)")
                            }
                            
//                            failure(Str(mmmmm.msg))
                            failure(resultString ?? "")
                        }
                    }
                    
                } else {
                    DispatchQueue.main.async {
                        failure("LHSocketTool_SendData error")
                    }
                }
            }
        }
    }
    
}

extension LHSocketTool {
//            "deviceInfo\":{\"brand\":\"Google\",\"phoneModel\":\"2107119DC\",\"deviceID\":\"GoogleTestPhoneDevice\",\"oaID\":\"64695b10a4642620\",\"androidID\":\"5eec5fef2d2f5428\"
    
    @objc class func deviceInfoFunc()-> DeviceInfo {
        var info:DeviceInfo = DeviceInfo()
        info.brand = "Google"
        info.phoneModel = "2107119DC"
        info.deviceId = "GoogleTestPhoneDevice"
        info.oaId = "64695b10a4642620"
        info.androidId = "5eec5fef2d2f5428"
        return info
    }
}

//extension Message {
//    func customJsonString() -> String {
//        do {
//            
//            var options = JSONEncodingOptions()
//            options.alwaysPrintEnumsAsInts = true // 枚举值打印为字符串
//            options.alwaysPrintInt64sAsNumbers = true
//            let jsonData = try self.jsonString(options: options)
//            
//            return jsonData
//        } catch {
//            return ""
//        }
//    }
//}

