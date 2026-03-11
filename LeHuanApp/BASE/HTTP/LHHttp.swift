//
//  LHHttp.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/25.
//

import UIKit

import HandyJSON

import SwiftyJSON

import Alamofire



@objcMembers
class LHHttp: NSObject {
    private var url: String?//URL
    private var params: [String: Any]?//参数
    private var success: fblock_int_string_v?//成功的回调
    private var failure: fblock_int_string_v?//失败的回调
    private var httpRequest: Request?
    
    ///设置url
    func url(_ url: String?) -> Self {
        self.url = url
        return self
    }
    ///设置参数
    func params(_ params: [String: Any]?) -> Self {
        self.params = params
        return self
    }
    ///成功的回调
    func success(_ handler: @escaping fblock_int_string_v) -> Self {
        self.success = handler
        return self
    }
    ///失败的回调
    func failure(handler: @escaping fblock_int_string_v) -> Self {
        self.failure = handler
        return self
    }
    //桥
    @objc public class func OC_POST(url : String, params : [String : Any]?,success : @escaping  ((Int, String) ->Void), failure : @escaping ((Int, String) ->Void)) {
        LHHttp.POST(url: url, params: params, success: success, failure: failure)
    }
}

extension LHHttp{
    /// POST 请求
    ///
    /// - Parameters:
    ///   - URLString: 请求链接
    ///   - params: 参数
    ///   - success: 成功的回调
    ///   - failture: 失败的回调
    class func POST(url : String?, params : [String : Any]?,success : @escaping  ((Int, String) ->Void), failure : @escaping ((Int, String) ->Void)) {

        LHHttp.request( url ?? "", params: params,success: success, failure: failure)
    }
    
    @objc class func POSTLOG(classString:String?, methodString:String? ,success : @escaping  ((Int, String) ->Void), failure : @escaping ((Int, String) ->Void)) {
        
        let op = ["op":NSNumber(value: 2502),"AppName":"LeHuanApp","channel":"apple_store","ver":"1.1.0","event":"当前类: \(String(describing: classString)), 当前方法: \(String(describing: methodString))"] as [String : Any]
        LHHttp.requestLog( "http://behavior.surelovem.com/behavior", params: op,success: success, failure: failure)
    }
    
    
    /// 请求方法 返回值JSON
    ///
    /// - Parameters:
    ///   - type: 请求类型
    ///   - URLString: 链接
    ///   - params: 参数
    ///   - success: 成功的回调
    ///   - failture: 失败的回调
    class func request(_ url : String , params : [String : Any]?,success : @escaping (Int, String) ->Void, failure : @escaping ((Int, String) ->Void)) {
        // 1.获取请求类型，固定用post
        AF.request(url, method: HTTPMethod.post, parameters:params, encoding: JSONEncoding.default, headers: HTTPHeaders()).responseData { (response) in
            switch response.result {
            case .success(_):
                success(200 ,"s")
            case .failure(_):
                failure(404 ,"f")
            }
        }
    }
    
    class func requestLog(_ url : String , params : [String : Any]?,success : @escaping (Int, String) ->Void, failure : @escaping ((Int, String) ->Void)) {
        // 1.获取请求类型，固定用post
        AF.request(url, method: HTTPMethod.post, parameters:params, encoding: JSONEncoding.default, headers: HTTPHeaders()).responseData { (response) in
            switch response.result {
            case .success(_):
                
//                message.pb.isEmpty
                
//                message.pb.serializedData()
//                message
//                pb
                
                success(200 ,params?["event"] as! String)
            case .failure(_):
                failure(404 ,params?["event"] as! String)
            }
        }
    }
}
