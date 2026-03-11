//
//  LoginTool.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/6.
//

import UIKit

class OCSocketTool: NSObject {

    //op =24
    @objc class func send24(dataString:String,success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()) {
        
//        LHSocketTool.sendData(op: Pb_Op.accountExist, dataString: dataString, success: success, failure: failure)
        LHSocketTool.sendData(op: GCReqOp.reqOp_AccountExist, dataString: dataString, success: success, failure: failure)
    
    }
    
    @objc class func send3(dataString:String,success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()) {
        
//        LHSocketTool.sendData(op: Pb_Op.sendCode, dataString: dataString, success: success, failure: failure)
        LHSocketTool.sendData(op: GCReqOp.reqOp_SendVerificationCode, dataString: dataString, success: success, failure: failure)
    
    }
    
    @objc class func send4(dataString:String,success : @escaping (_ result : String)->(), failure : @escaping (_ result : String)->()) {
        
//        LHSocketTool.sendData(op: Pb_Op.loginOrRegister, dataString: dataString, success: success, failure: failure)
        LHSocketTool.sendData(op: GCReqOp.reqOp_LoginAndRegister, dataString: dataString, success: success, failure: failure)
    
    }
}
