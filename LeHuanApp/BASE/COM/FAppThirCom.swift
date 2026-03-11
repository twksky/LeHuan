//
//  FAppThirCom.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit
import Toast_Swift

@objcMembers

class FAppThirCom: NSObject {
    
    @objc class func Fhiddenmsg(v:UIView) {
        v.hideAllToasts()
    }
    
    @objc class func Fshowmsg(v:UIView,str:String) {
        v.hideAllToasts()
        v.makeToast(str,position:.center)
    }
    
    @objc class func Fshowmsginsist(v:UIView,str:String) {
        v.hideAllToasts()
        v.makeToast(str,duration: Double(MAXFLOAT),position:.center){ dt in
            if dt {
                print("completion dt")
            } else {
                print("completion no tap")
            }
        }
    }
    
    @objc class func Fshowwaiting(v:UIView) {
        v.hideAllToasts()
        v.makeToastActivity(.center)
    }
}
