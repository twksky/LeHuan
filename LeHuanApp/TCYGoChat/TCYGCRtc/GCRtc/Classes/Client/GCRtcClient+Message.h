//
//  GCRtcClient+Message.h
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//
//  处理音视频消息收发相关逻辑

#import "GCRtcClient.h"

@class GCMessage;

@interface GCRtcClient (Message)

/// 发送消息给当前的通话对象
- (void)sendMessageWithEvent:(GCRtcEvent)event;

/// 回复消息给 当前收到消息的发送方
- (void)replyMessageWithEvent:(GCRtcEvent)event receivedMsg:(GCMessage *)receivedMsg;

/// 收到消息处理
- (BOOL)didReceivedRtcMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 拉取完离线，开始处理队列里的消息
- (void)didFinishedFetchOfflineMsgs;

@end



