//
//  GCMessageTrackHelper.h
//  AFBrowser
//
//  Created by pst on 2022/4/22.
//
//  消息埋点
#import <Foundation/Foundation.h>
@class GCConversation;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMessageTrackHelper_MY7 : NSObject

// 创建会话埋点
+ (void)trackCreateConversation:(GCConversation *)conversation;
@end

NS_ASSUME_NONNULL_END
