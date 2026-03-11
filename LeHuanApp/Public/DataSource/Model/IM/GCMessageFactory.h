//
//  GCMessageFactory.h
//  GCPublic
//
//  Created by apple on 2022/3/23.
//
//  消息工厂类

#import <Foundation/Foundation.h>
#import "GCMessage.h"

@interface GCMessageFactory : NSObject

/// 发送被对方拉黑的tips提示消息
/// blockFromLocal：ture-自己将对方拉黑，false-对方将我拉黑
+ (void)sendBlockTipsMessageToUser:(int64_t)userId blockFromLocal:(BOOL)blockFromLocal;

/// 音视频通话，对方设置免打扰，发送（先送个礼物吧）tips提示消息
+ (void)sendRtcMuteTipsMessageToRemoteUser:(int64_t)remoteUserId;

@end



