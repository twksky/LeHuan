//
//  LHCollectDB.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import HandyJSON
import Cupcake

let LH_LHCollectDB_Key = "LH_LHCollectDB_Key"

class LHCollectDBModel: NSObject,HandyJSON {
    
    var arr: [LHModel] = []
    
    required override init() {
        
    }
}

class LHCollectDB: LHDB {
    var model:LHCollectDBModel! = LHCollectDBModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHCollectDB = {
        let instance = LHCollectDB()
        // setup code
        var mmmmmmm:LHCollectDBModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {

        }else{
            
        }
        instance.model = mmmmmmm
        return instance
    }()
    
    override func reset() {
        // setup code
        var mmmmmmm:LHCollectDBModel = self.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {

        }else{
            
        }
        self.model = mmmmmmm
    }
    
    private func swift_readuserinfosandbox() -> (LHCollectDBModel){
        return LHCollectDBModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHCollectDB_Key) as? String) ?? LHCollectDBModel()
    }
    private func swift_writeuserinfosandbox(_ user:LHCollectDBModel?){
        guard user != nil else { print("swift-用户对象为空"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHCollectDB_Key)
        UserDefaults.standard.synchronize()
        
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(String(describing: self.model.arr.last?.lhid))") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
    }
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHCollectDB_Key)
        UserDefaults.standard.synchronize()
    }
}
