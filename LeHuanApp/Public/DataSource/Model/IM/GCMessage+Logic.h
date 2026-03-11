//
//  GCMessage+Logic.h
//  GCPublic
//
//  Created by apple on 2022/4/20.
//
//  消息逻辑处理

#import "GCMessage.h"

@interface GCMessage (Logic)

/// 处理消息初始化配置
- (void)_init;

/// 监听金币消息的过期事件
- (void)observePointExpiredIfNeeded;

@end



