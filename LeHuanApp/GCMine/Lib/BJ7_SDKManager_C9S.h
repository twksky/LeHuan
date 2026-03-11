//
//  BJ7_SDKManager_C9S.h
//  QxReportSDK
//
//  Created by Apple on 2023/3/16.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

#ifdef DEBUG

#define DebugLog(...) NSLog(__VA_ARGS__)

#else

#define DebugLog(...)

#endif

@interface BJ7_SDKManager_C9S : NSObject

// 初始化操作

+ (NSString *)getReportSdkUid;

@end

NS_ASSUME_NONNULL_END
