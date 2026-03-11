//
//  LHTieDB.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import HandyJSON
import Cupcake

let LH_LHTieDB_Key = "LH_LHTieDB_Key"

class LHTieDBModel: NSObject,HandyJSON {
    
    var arr: [LHModel] = []
    
    required override init() {
        
    }
}

@objcMembers
class LHTieDB: LHDB {
    var model:LHTieDBModel! = LHTieDBModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHTieDB = {
        let instance = LHTieDB()
        // setup code
        var mmmmmmm:LHTieDBModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {
            let m1:LHModel = LHModel(id: 1, name: "帖子一".localized(), ftext: "帖子一的内容".localized(), imageString:"lh_tiezi_cover_1")
            let m2:LHModel = LHModel(id: 2, name: "帖子二".localized(), ftext: "帖子二的内容".localized(), imageString:"lh_tiezi_cover_2")
            let m3:LHModel = LHModel(id: 3, name: "帖子三".localized(), ftext: "帖子三的内容".localized(), imageString:"lh_tiezi_cover_3")
            let m4:LHModel = LHModel(id: 4, name: "帖子四".localized(), ftext: "帖子四的内容".localized(), imageString:"lh_tiezi_cover_4")
            let m5:LHModel = LHModel(id: 5, name: "帖子五".localized(), ftext: "帖子五的内容".localized(), imageString:"lh_tiezi_cover_5")
            mmmmmmm.arr.append(contentsOf: [m1,m2,m3,m4,m5])
        }else{
            
        }
        instance.model = mmmmmmm
        return instance
    }()
    
    override func reset() {
        var mmmmmmm:LHTieDBModel = self.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {
            let m1:LHModel = LHModel(id: 1, name: "帖子一".localized(), ftext: "帖子一的内容".localized(), imageString:"lh_tiezi_cover_1")
            let m2:LHModel = LHModel(id: 2, name: "帖子二".localized(), ftext: "帖子二的内容".localized(), imageString:"lh_tiezi_cover_2")
            let m3:LHModel = LHModel(id: 3, name: "帖子三".localized(), ftext: "帖子三的内容".localized(), imageString:"lh_tiezi_cover_3")
            let m4:LHModel = LHModel(id: 4, name: "帖子四".localized(), ftext: "帖子四的内容".localized(), imageString:"lh_tiezi_cover_4")
            let m5:LHModel = LHModel(id: 5, name: "帖子五".localized(), ftext: "帖子五的内容".localized(), imageString:"lh_tiezi_cover_5")
            mmmmmmm.arr.append(contentsOf: [m1,m2,m3,m4,m5])
        }else{
            
        }
        self.model = mmmmmmm
    }
    
    private func swift_readuserinfosandbox() -> (LHTieDBModel){
        return LHTieDBModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHTieDB_Key) as? String) ?? LHTieDBModel()
    }
    private func swift_writeuserinfosandbox(_ user:LHTieDBModel?){
        guard user != nil else { print("swift-用户对象为空"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHTieDB_Key)
        UserDefaults.standard.synchronize()
    }
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHTieDB_Key)
        UserDefaults.standard.synchronize()
    }
}
