//
//  LHModel.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/20.
//

import UIKit
import HandyJSON
import Cupcake

//let fdygap:CGFloat = 12

let fdyw:CGFloat = (12+80)

@objcMembers
class LHModel: NSObject,HandyJSON {
    
    var name : String = "Tourists player"
    //feedback
    
    var imageString : String = ""
    
    var image : UIImage?{
        get{
            return Img(imageString)
        }
    }
    
//    var imageString : String = ""
    //自己自定义
    var ftext : String = "music db"
    var fsw : Bool = false
    var furl : String = "music url"
    var ftype : String?
    
    //动态
    /// 附件
    var attachList: [MomentListAttachResponse] = []
//    /// Collection数
//    var collectCount: Int! = 0
    
    var collectCount: Int = 0
    /// 动态内容
    var content: String = "music content"
    /// 发布动态时间戳
    var createTime: Int = 0
    /// 动态id
    var lhid: Int = 0
    /// Like数
    var likeCount: Int = 0
    //---
    /// 动态id
    var momentId: Int = 0
    /// Collectionid
//    var id: Int?
    //-----
    
    var contentHeighConstraint : CGFloat {
        get{
            return 12 + 60 + 12 + calculateTextHeight(text: content ?? "", width: fScreenWidth-12-12, fontSize: 14) + 12
        }
    }
    var picHeighConstraint : CGFloat {
        get{
            return CGFloat((self.attachList.count/3)+((self.attachList.count%3>0) ? 1 : 0))*((fScreenWidth - (2*fdygap+fdyw))/3)
        }
    }
    var dyH : CGFloat {
        get{
            //40和6是下面喜欢Like更多
//            return picHeighConstraint + contentHeighConstraint + (picHeighConstraint > 0 ? 12 : 0) + (40+6)
            return picHeighConstraint + contentHeighConstraint + (40+6)
        }
    }
    var commentHeighConstraint : CGFloat {
        get{
            return calculateTextHeight(text: content ?? "", width: fScreenWidth-62-12, fontSize: 15)
        }
    }
    var dycommentH : CGFloat {
        get{
            //40和6是下面喜欢Like更多
            return 12+20+12+commentHeighConstraint+12
        }
    }
    
    required override init() {
        
    }
    
    //重新初始化***
    init(ftext:String,fsw:Bool,ftype:String) {
        self.ftype = ftype;
        self.ftext = ftext;
        self.fsw = fsw;
    }
    init(lhWebName:String,furl:String) {
        self.name = lhWebName;
        self.furl = furl;
    }
    
    
    // 重新初始化****************************************************************************************************
    //tiezi
    init(id: Int,name: String,ftext :String,imageString: String) {
        self.lhid = id
        self.name = name
        self.ftext = ftext
        self.imageString = imageString
    }
    //dy
    init(id: Int,name: String,ftext :String,imageString: String,attachList: [MomentListAttachResponse],likeCount:Int,collectCount:Int) {
        self.lhid = id
        self.name = name
        self.ftext = ftext
        self.content = ftext
        self.imageString = imageString
        self.attachList = attachList
        self.likeCount = likeCount
        self.collectCount = collectCount
    }
}

/// MomentListAttachResponse
// MARK: - MomentListAttachResponse
class MomentListAttachResponse: NSObject,HandyJSON {
    
    /// 附件id
    var attachId: Int?
    /// 附件类型
    var attachType: String?
    /// 附件url
    var attachUrl: String?
    /// 动态id
    var momentId: Int?
    /// 附件价格
    var price: Int?
    //
    var image : UIImage?{
        get{
            return Img(imageString)
        }
    }
    var imageString : String = ""

    required override init() {
        
    }
    
    init(imageString: String) {
        self.imageString = imageString
    }
    
}


//
@objcMembers
class LHCacheModel: NSObject,HandyJSON {
    var login_toast : Bool = false

    required override init() {
        
    }
    
    init(imageString: String) {
        
    }
}
