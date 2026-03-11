//
//  GCAudioRoomPresenter+Message.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  消息相关逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Message)

/// 拉取历史消息
- (void)getHistoryMsg;

/// 添加本地消息
- (void)addLocalMsgs;

/// 收到房间消息的通知
- (void)didReceivedRoomMsgNotification:(NSNotification *)notification;

/// 发送消息
- (void)sendMessage:(GCMessage *)model progress:(void (^)(float progress))progress;

/// 发送文本消息
- (void)sendTextMessage:(NSString *)text;

/// 发送分享房间消息
- (void)sendShareRoomMessage:(int64_t)conversationId conversationType:(GCConversationType)conversationType;

/// 插入系统文本消息
- (void)insertSystemTipMessage:(NSString *)text;

@end


