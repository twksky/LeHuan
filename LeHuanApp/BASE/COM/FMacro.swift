//
//  FMacro.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import Foundation

//swift block 申明
typealias fblock_v_v = (() -> Void)
typealias fblock_int_string_v = ((_ code:Int?,_ msg:String) ->Void)
typealias fblock_string_v = (_ Str:String)->()
typealias fblock_int_strArr_v = ((_ code:Int?,_ arr:[String]) ->Void)

let fVersion = (UIDevice.current.systemVersion as NSString).floatValue
//      屏幕宽度
let fScreenWidth = UIScreen.main.bounds.width
//屏幕高度
let fScreenHeight = UIScreen.main.bounds.height

func SafeAreaTopHeight() -> CGFloat {
    let h = UIDevice.ofSafeAreaTopHeight()
    return h
}
func SafeAreaTop() -> CGFloat {
    let h = UIDevice.ofSafeAreaTop()
    return h
}

func SafeAreaBottom() -> CGFloat {
    let h = UIDevice.ofSafeAreaBottomHeight()
    return h
}

public func LH_Random(_ x:Int) -> Int {
    return Int(arc4random()) % (x)
}
public func LH_RandomNO0(_ x:Int) -> Int {
    return Int(arc4random()) % (x) + 1
}
