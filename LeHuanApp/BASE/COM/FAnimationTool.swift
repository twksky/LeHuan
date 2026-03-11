//
//  FAnimationTool.swift
//  LeHuanApp
//
//  Created by twksky on 2024/12/19.
//

import UIKit
import QuartzCore

class FAnimationTool {
    
    static func fAnimation(
        keyPath: String,
        beginTime: CFTimeInterval? = nil,
        fromValue: Any?,
        toValue: Any?,
        duration: CFTimeInterval,
        removedOnCompletion: Bool = true,
        fillMode: CAMediaTimingFillMode? = nil,
        timingFunction: CAMediaTimingFunction? = nil,
        delegate: CAAnimationDelegate? = nil
    ) -> CABasicAnimation {
        
        let animation = CABasicAnimation(keyPath: keyPath)
        
        if let beginTime = beginTime {
            animation.beginTime = beginTime
        }
        animation.fromValue = fromValue
        animation.toValue = toValue
        animation.duration = duration
        animation.isRemovedOnCompletion = removedOnCompletion
        
        if let fillMode = fillMode {
            animation.fillMode = fillMode
        }
        
        if let timingFunction = timingFunction {
            animation.timingFunction = timingFunction
        }
        
        if let delegate = delegate {
            animation.delegate = delegate
        }
        
        return animation
    }
}
