//
//  FAppTools.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit

@objcMembers
class FAppTools: NSObject {
    @objc class func FnowDateNowTimestamp() -> String{
        let currentTimeStamp = Int(Date().timeIntervalSince1970)
        return String(currentTimeStamp)
    }
    
    @objc class func FnowDateNowTimestampPNG() -> String{
        var currentTimeStamp = Int(Date().timeIntervalSince1970)
        currentTimeStamp = currentTimeStamp*1000+LH_RandomNO0(1000)
        return String(currentTimeStamp)
    }
    
    @objc class func FnowDateToTime(ttime:Int) -> String{
        let timestamp: TimeInterval = TimeInterval(ttime/1000)
        let date = Date(timeIntervalSince1970: timestamp)
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM-dd HH:mm"
        let dateString = dateFormatter.string(from: date)
        return "\(dateString)"
    }
    
    @objc class func ftojson(dictionary:NSDictionary) -> String{
        return getJSONStringFromDictionary(dictionary: dictionary)
    }
}

//json转字符串
public func getJSONStringFromDictionary(dictionary:NSDictionary) -> String {
    if (!JSONSerialization.isValidJSONObject(dictionary)) {
        print("non-JSONString")
        return ""
    }
    let data : NSData! = try? JSONSerialization.data(withJSONObject: dictionary, options: []) as NSData?
    let JSONString = NSString(data:data as Data,encoding: String.Encoding.utf8.rawValue)
    return JSONString! as String
}

public func FnowDateInterval() -> String{
    return "20240528"
}

public func FnowDateNowTimestamp() -> String{
    let now:NSDate = NSDate()
    let tmp = now.timeIntervalSince1970;
    return String(tmp)
}

public func calculateTextHeight(text: String, width: CGFloat, fontSize: CGFloat) -> CGFloat {
    let paragraphStyle = NSMutableParagraphStyle()
    paragraphStyle.lineBreakMode = .byWordWrapping
    
    let attributes = [
        NSAttributedString.Key.font: UIFont.systemFont(ofSize: fontSize),
        NSAttributedString.Key.paragraphStyle: paragraphStyle
    ]
    
    let textRect = NSString(string: text).boundingRect(
        with: CGSize(width: width, height: CGFloat.greatestFiniteMagnitude),
        options: [.usesLineFragmentOrigin, .usesFontLeading],
        attributes: attributes,
        context: nil)
    
    return textRect.height
}
