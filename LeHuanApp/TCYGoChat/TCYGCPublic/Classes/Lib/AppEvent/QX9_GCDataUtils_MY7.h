//
//  QX9_GCDataUtils_MY7.h
//  GCPublic
//
//  Created by Apple on 2023/6/3.
//

#import <Foundation/Foundation.h>
#import "GCAppEventDefine.h"
#import "QX9_GCPlistInfo_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCDataUtils_MY7 : NSObject


/// 事件打点
/// - Parameters:
///   - event: 事件操作
///   - targetId:用户目标Id
+ (void)reportEvent:(GCEvent)event targetId:(int64_t)targetId;


+ (void)reportEvent:(GCEvent)event;



+ (void)reportEvent:(GCEvent)event rtcExt:(NSDictionary *)rtcExt targetId:(int64_t)targetId;

+ (GCRtcExt)videoCallTimeType:(int64_t)time;

@end

NS_ASSUME_NONNULL_END
