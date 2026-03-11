//
//  LHZanDB.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import HandyJSON
import Cupcake

let LH_LHZanDB_Key = "LH_LHZanDB_Key"

class LHZanDBModel: NSObject,HandyJSON {
    
    var arr: [LHModel] = []
    
    required override init() {
        
    }
}

class LHZanDB: LHDB {
    var model:LHZanDBModel! = LHZanDBModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHZanDB = {
        let instance = LHZanDB()
        // setup code
        var mmmmmmm:LHZanDBModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {

        }else{
            
        }
        instance.model = mmmmmmm
        return instance
    }()
    
    override func reset() {
        let instance = LHZanDB()
        // setup code
        var mmmmmmm:LHZanDBModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {

        }else{
            
        }
        instance.model = mmmmmmm
    }
    
    private func swift_readuserinfosandbox() -> (LHZanDBModel){
        return LHZanDBModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHZanDB_Key) as? String) ?? LHZanDBModel()
    }
    private func swift_writeuserinfosandbox(_ user:LHZanDBModel?){
        guard user != nil else { print("swift-用户对象为空"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHZanDB_Key)
        UserDefaults.standard.synchronize()
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(String(describing: self.model.arr.last?.lhid))") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
    }
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHZanDB_Key)
        UserDefaults.standard.synchronize()
    }
}
