//
//  GCChatPresenter+Message.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理消息业务逻辑

#import "GCChatPresenter.h"

@interface GCChatPresenter (Message)

/// 清空角标
- (void)clearBadge:(MWResponseBlock)completion;

/// 将会话所有消息置为已读
- (void)markAllMessagesAsRead;

/// 指定消息置为已读，避免太频繁调用接口，做了延迟处理
- (void)markMsgAsReadIfPossible:(GCMessage *)msg;

/// 加载本地消息
- (void)getLocalMessageWithDirection:(GCSearchDirection)direction;

/// 收到离线消息（拉取完离线的通知）
- (void)finishedFetchOffline:(NSNotification *)notification;

/// 收到线上消息
- (void)didReceivedMessage:(NSNotification *)notification;

/// 收到消息变化的通知
- (void)didReceivedMessageChange:(NSNotification *)notification;

///tableview 添加消息
- (void)addMessage:(GCMessage *)message;

/// 删除消息
- (void)deleteMessage:(GCMessage *)message;

/// 撤回消息
- (void)recallMessage:(GCMessage *)message;

/// 收到对方撤回消息的通知
- (void)didReceivedRecallMessage:(NSNotification *)notification;

- (void)deleteAllConversationMessage:(NSNotification *)notification;

/// 举报消息
- (void)reportMessage:(GCMessage *)message;

/// 重发消息
- (void)resendMessage:(GCMessage *)message progress:(void (^)(float progress))progress;
/// 发送消息
- (void)sendMessage:(GCMessage *)model progress:(void (^)(float progress))progress;

/// 发送文本消息
- (void)sendTextMessage:(NSString *)text;

/// 发送语音消息
- (void)sendVoiceMessage:(NSString *)path duration:(int)duration;

/// 发送图片消息
- (void)sendImageMessage:(NSString *)path size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)originall;
/// 发送fen图片消息
- (void)sendImageFenMessage:(NSString *)path size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)originall;

/// 发送视频消息
- (void)sendVideoMessage:(NSString *)path coverUrl:(NSString *)coverUrl size:(CGSize)size fileLength:(NSInteger)fileLength duration:(int)duration;


///发送自己领取红包的提示
- (void)sendRedPacketSystemWithSenderId:(int64_t)senderId senderName:(NSString *)senderName coin:(int64_t)coin;

///发送问答消息-问题
- (void)sendQAQuestionMessage;

///发送问答消息-答案
/// @param msg 问题的msg
/// @param answerIdx 答案index
- (void)sendQAAnswerMessage:(GCMessage *)msg answerIndex:(int32_t)answerIdx;

/// 发送骰子消息
- (void)sendDiceMessage:(int)value;

/// 发送猜拳消息
- (void)sendFingerGuessingMessage:(int)value;

/// 发送音视频邀请消息
- (void)sendRtcInviteMessage:(GCCallType)callType;

- (void)didReceivedServerRtcCallTime:(NSNotification *)notification;

- (void)fenLookUpdateExpired:(NSNotification *)notification;

@end



