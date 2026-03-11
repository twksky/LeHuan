//
//  MOCrashContainers.h
//  MOCrash
//
//  Created by MOiMac on 2021/7/27.
//

#import <Foundation/Foundation.h>

@class MOCrashError;

@interface MOCrashContainers : NSObject

/**
 swizzle容器类方法

 @param errorHandler 错误回调
 */
+ (void)MOCrashExchangeContainersMethodsWithCatchErrorHandler:(void(^)(MOCrashError * error))errorHandler;

@end
