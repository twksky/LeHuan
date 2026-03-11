//
//  LHSocketProxy.swift
//  LeHuanApp
//
//  Created by twksky on 2025/1/13.
//

import UIKit

class LHSocketProxy: NSObject {
    class func lreadData(){
        LHSocketTool.sharedInstance.mqttQueue.async {
            let resultCString = ReadData()
            
            if let resultCString = resultCString {
                let resultString = String(cString: resultCString, encoding: .utf8)
                
                LHSocketProxy.lreadData()
                print("LHSocketProxy ----  \(resultString)")
                
                
            }else{
                
                LHSocketProxy.lreadData()
                print("LHSocketProxy ----  nodata")
            }

        }
        
    }
}
