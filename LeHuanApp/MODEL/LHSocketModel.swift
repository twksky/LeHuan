//
//  LHSocketModel.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/4.
//

import UIKit
import HandyJSON

class LHSocketModel: NSObject,HandyJSON {
    
    /// op
    var op: Int64 = 0
    var code: Int64 = 0
    
    /// data
    var data: String = ""
    
    var msg: String = ""

    required override init() {
        
    }
    
//    func mapping(mapper: HelpingMapper) {
//        mapper <<< self.op <-- "op"
//        mapper <<< self.code <-- "code"
//        mapper <<< self.data <-- "data"
//    }
//    
}

