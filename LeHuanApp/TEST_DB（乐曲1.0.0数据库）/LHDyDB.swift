//
//  LHDyDB.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/23.
//

import UIKit
import HandyJSON
import Cupcake

let LH_LHDyDB_Key = "LH_LHDyDB_Key"

class LHDyDBModel: NSObject,HandyJSON {
    
    var arr: [LHModel] = []
    
    required override init() {
        
    }
}

class LHDyDB: LHDB {
    var model:LHDyDBModel! = LHDyDBModel(){
        willSet{
            if let fno = newValue {
                guard newValue != nil else{return}
                swift_writeuserinfosandbox(fno)
            }else{
                swift_removeuser()
            }
        }
    }
    
    static var shared: LHDyDB = {
        let instance = LHDyDB()
        // setup code
        var mmmmmmm:LHDyDBModel = instance.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {
            let m1:LHModel = LHModel(id: 1, name: "动态一".localized(), ftext: "动态一的内容".localized(),imageString:"mus_1", attachList: [MomentListAttachResponse(imageString:"dy_1")], likeCount: 0, collectCount: 0)
            let m2:LHModel = LHModel(id: 2, name: "动态二".localized(), ftext: "动态二的内容".localized(), imageString:"mus_2", attachList: [MomentListAttachResponse(imageString:"dy_2"),MomentListAttachResponse(imageString:"dy_3"),MomentListAttachResponse(imageString:"dy_4"),MomentListAttachResponse(imageString:"dy_5")], likeCount: 0, collectCount: 0)
            let m3:LHModel = LHModel(id: 3, name: "动态三".localized(), ftext: "动态三的内容".localized(), imageString:"mus_3", attachList: [MomentListAttachResponse(imageString:"dy_6"),MomentListAttachResponse(imageString:"dy_7")], likeCount: 0, collectCount: 0)
            let m4:LHModel = LHModel(id: 4, name: "动态四".localized(), ftext: "动态四的内容".localized(), imageString:"mus_4", attachList: [], likeCount: 0, collectCount: 0)
            let m5:LHModel = LHModel(id: 5, name: "动态五".localized(), ftext: "动态五的内容".localized(), imageString:"mus_5", attachList: [MomentListAttachResponse(imageString:"dy_8")], likeCount: 0, collectCount: 0)
            mmmmmmm.arr.append(contentsOf: [m1,m2,m3,m4,m5])
        }else{
            
        }
        instance.model = mmmmmmm
        return instance
    }()
    
    override func reset() {
        var mmmmmmm:LHDyDBModel = self.swift_readuserinfosandbox()
        if mmmmmmm.arr.count == 0 {
            let m1:LHModel = LHModel(id: 1, name: "动态一".localized(), ftext: "动态一的内容".localized(),imageString:"mus_1", attachList: [MomentListAttachResponse(imageString:"dy_1")], likeCount: 0, collectCount: 0)
            let m2:LHModel = LHModel(id: 2, name: "动态二".localized(), ftext: "动态二的内容".localized(), imageString:"mus_2", attachList: [MomentListAttachResponse(imageString:"dy_2"),MomentListAttachResponse(imageString:"dy_3"),MomentListAttachResponse(imageString:"dy_4"),MomentListAttachResponse(imageString:"dy_5")], likeCount: 0, collectCount: 0)
            let m3:LHModel = LHModel(id: 3, name: "动态三".localized(), ftext: "动态三的内容".localized(), imageString:"mus_3", attachList: [MomentListAttachResponse(imageString:"dy_6"),MomentListAttachResponse(imageString:"dy_7")], likeCount: 0, collectCount: 0)
            let m4:LHModel = LHModel(id: 4, name: "动态四".localized(), ftext: "动态四的内容".localized(), imageString:"mus_4", attachList: [], likeCount: 0, collectCount: 0)
            let m5:LHModel = LHModel(id: 5, name: "动态五".localized(), ftext: "动态五的内容".localized(), imageString:"mus_5", attachList: [MomentListAttachResponse(imageString:"dy_8")], likeCount: 0, collectCount: 0)
            mmmmmmm.arr.append(contentsOf: [m1,m2,m3,m4,m5])
        }else{
            
        }
        self.model = mmmmmmm
    }
    
    private func swift_readuserinfosandbox() -> (LHDyDBModel){
        return LHDyDBModel.deserialize(from:UserDefaults.standard.value(forKey: LH_LHDyDB_Key) as? String) ?? LHDyDBModel()
    }
    private func swift_writeuserinfosandbox(_ user:LHDyDBModel?){
        guard user != nil else { print("swift-user-null"); return }
        let data:String = user!.toJSONString(prettyPrint: true) ?? ""
        UserDefaults.standard.set(data, forKey: LH_LHDyDB_Key)
        UserDefaults.standard.synchronize()
    }
    private func swift_removeuser(){
        UserDefaults.standard.removeObject(forKey: LH_LHDyDB_Key)
        UserDefaults.standard.synchronize()
    }
}
