//
//  GCEventUploadUtil.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/14.
//  事件上报

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>



NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEventUploadUtil_MY7 : NSObject

/// 事件上报
/// @param event 事件
/// @param targetId 用户id
- (void)uploadEvent:(GCEventType)event targetId:(int64_t)targetId;

@end

NS_ASSUME_NONNULL_END
