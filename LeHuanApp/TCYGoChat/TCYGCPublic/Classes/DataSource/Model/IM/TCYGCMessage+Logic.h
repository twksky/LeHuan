//
//  GCMessage+Logic.h
//  GCPublic
//
//  Created by alfie on 2022/4/20.
//
//  消息逻辑处理

#import "TCYGCMessage.h"

@interface TCYGCMessage (Logic)

/// 处理消息初始化配置
- (void)_init;

/// 构造房间消息的富文本
- (NSMutableAttributedString *)makeRoomAttributeString;

/// 监听金币消息的过期事件
- (void)observePointExpiredIfNeeded;

- (void)observeExpiredIfNeeded;

@end



