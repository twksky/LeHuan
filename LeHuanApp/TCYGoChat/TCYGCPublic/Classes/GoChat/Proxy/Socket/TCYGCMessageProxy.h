//
//  GCMessageProxy.h
//  GCPublic
//
//  Created by alfie on 2022/2/16.
//
//  收到消息的处理

#import <Foundation/Foundation.h>

@class GCMessage;

@interface TCYGCMessageProxy : NSObject

/// 收到聊天消息
- (void)didReceivedChatMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到撤回消息的通知
- (void)didReceivedRecallMessage:(GCMessage *)message;

/// 收到对方已读消息的回调
- (void)didReceivedMessageRead:(GCMessage *)msg;

/// 收到亲密度变化
- (void)didReceivedMessageUpdateIntimacy:(GCMessage *)msg;

/// 收到动态相关通知
- (void)didReceivedMomentMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到看过我的红点相关通知
- (void)didReceivedMineLookMeMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到魅力排行榜发生变化
- (void)didReceivedCharmRankingListChangeMessage:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到消息审核通过
- (void)didReceivedMsgReviewApprove:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到消息审核不通过
- (void)didReceivedMsgReviewDisapprove:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到空投被领取完的通知
- (void)didReceivedAirDropDone:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到回复金币消息的收益通知
- (void)didReceivedReplyCoinMessageIncomeMsg:(GCMessage *)msg isOffline:(BOOL)isOffline;

/// 收到被拉黑的通知
- (void)didReceivedBlockNotify:(GCMessage *)msg;

/// 收到亲密度弹窗消息
- (void)didReceivedSystem10002Message:(GCMessage *)msg isOffline:(BOOL)isOffline;


@end



