//
//  LHUserDB.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit

let LH_LHUserDB_Key = "LH_LHUserDB_Key"


@objcMembers
class LHUserDB: LHDB {
    
    var model:LHModel! = LHModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHUserDB = {
        let instance = LHUserDB()
        // setup code
        var mmmmmmm:LHModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.lhid == 0 {
            mmmmmmm.lhid = LH_RandomNO0(99)
            mmmmmmm.imageString = "mus_\(mmmmmmm.lhid%6+1)"
        }
        instance.model = mmmmmmm
        return instance
    }()
    
    override func reset() {
        var mmmmmmm:LHModel = self.swift_readuserinfosandbox()
        if mmmmmmm.lhid == 0 {
            mmmmmmm.lhid = LH_RandomNO0(99)
            mmmmmmm.imageString = "mus_\(mmmmmmm.lhid%6+1)"
        }
        self.model = mmmmmmm
    }
    
    private func swift_readuserinfosandbox() -> (LHModel){
        return LHModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHUserDB_Key) as? String) ?? LHModel()
    }
    private func swift_writeuserinfosandbox(_ user:LHModel?){
        guard user != nil else { print("swift-用户对象为空"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHUserDB_Key)
        UserDefaults.standard.synchronize()
        
    }
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHUserDB_Key)
        UserDefaults.standard.synchronize()
    }
}
