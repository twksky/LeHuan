//
//  GCPushProxy.h
//  GCPublic
//
//  Created by apple on 2022/3/7.
//
//  处理本地推送、应用内推送逻辑

#import <Foundation/Foundation.h>

@class GCMessage;

@interface GCPushProxy : NSObject

/// 收到线上消息，发送本地推送或应用内推送
- (void)pushLocalNotificationWithReceivedMsg:(GCMessage *)msg;

@end




