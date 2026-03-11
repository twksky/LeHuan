//
//  LHHisDB.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import HandyJSON
import Cupcake

let LH_LHHisDB_Key = "LH_LHHisDB_Key"

class LHHisDBModel: NSObject,HandyJSON {
    
    var arr: [LHModel] = []
    
    required override init() {
        
    }
}

class LHHisDB: LHDB {
    var model:LHHisDBModel! = LHHisDBModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHHisDB = {
        let instance = LHHisDB()
        // setup code
        var mmmmmmm:LHHisDBModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {

        }else{
            
        }
        instance.model = mmmmmmm
        return instance
    }()
    
    override func reset() {
        var mmmmmmm:LHHisDBModel = self.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {

        }else{
            
        }
        self.model = mmmmmmm
    }
    
    private func swift_readuserinfosandbox() -> (LHHisDBModel){
        return LHHisDBModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHHisDB_Key) as? String) ?? LHHisDBModel()
    }
    private func swift_writeuserinfosandbox(_ user:LHHisDBModel?){
        guard user != nil else { print("swift-用户对象为空"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHHisDB_Key)
        UserDefaults.standard.synchronize()
        
        LHHttp.POSTLOG(classString: String(describing: type(of: self)), methodString: "\(String(describing: self.model.arr.first?.lhid))") { code, msg in
            print("++\(msg)")
        } failure: { code, msg in
            print("--\(msg)")
        }
        
    }
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHHisDB_Key)
        UserDefaults.standard.synchronize()
    }
}
