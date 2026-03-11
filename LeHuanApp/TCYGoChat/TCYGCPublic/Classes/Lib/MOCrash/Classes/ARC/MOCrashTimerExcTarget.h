//
//  MOCrashTimerExcTarget.h
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import <Foundation/Foundation.h>

@class MOCrashError;
@interface MOCrashTimerExcTarget : NSObject

/**
 MOCrashTimerExcTarget初始化方法

 @param ti ti
 @param aTarget aTarget
 @param aSelector aSelector
 @param userInfo userInfo
 @param yesOrNo yesOrNo
 @param errorHandler 错误回调
 @return subTarget实例
 */
+ (instancetype)targetWithTimeInterval:(NSTimeInterval)ti target:(id)aTarget selector:(SEL)aSelector userInfo:(id)userInfo repeats:(BOOL)yesOrNo catchErrorHandler:(void(^)(MOCrashError * error))errorHandler;

@end

