//
//  GCApi+Message.h
//  GCPublic
//
//  Created by alfie on 2022/2/16.
//
//  消息相关的接口


#import "TCYGCApi.h"


@class GCMessage;


@interface TCYGCApi (Message)




/// 拉取离线会话列表
- (void)getOfflineConversationsWithTimestamp:(int64_t)timestamp size:(int)size;


/*!
 * @brief 拉取指定会话的离线消息，离线消息实际是通过历史消息获取
 *
 * @param conversationId   会话Id
 * @param conversationType 会话类型
 * @param timestamp        指定时间开始检索
 * @param count            获取的条数
 */
- (void)getHistoryMessagesWithConversationId:(int64_t)conversationId
                            conversationType:(GCConversationType)conversationType
                                   timestamp:(int64_t)timestamp
                                       count:(int)count;


/// 发送消息
- (void)sendMessage:(GCMessage *)message progress:(GCProgressBlock)progress completion:(MWResponseBlock)completion;


///// 发送消息
//- (void)sendMessage:(GCMessage *)msg completion:(MWResponseBlock)completion;


+ (void)createWelcome;


/// 撤回消息
- (void)recallMessage:(GCMessage *)message;


/// 消息已读
- (void)markMsgAsReadWithConversationId:(int64_t)conversationId type:(GCConversationType)type msgIds:(NSArray <NSNumber *> *)msgIds;




///获取问答列表
- (void)getMessageQuestionList;


///获取破冰提示语
- (void)getIceBreakList;


/// 创建一条本地系统消息
/// @param text text
+ (void)createAndSendLocalNormalSystemMessageWithText:(NSString *)text conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType;




// 创建一条本地风控消息
// 创建一条本地风控消息
+ (void)createAndSendLocalRiskSystemMessageWithconversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType systemContentType:(GCSystemContentType)contentType;






- (void)send19MessageReceipt:(int32_t)msgType
                       msgId:(int64_t)msgId
                      fromId:(int64_t)fromId
                        type:(int32_t)type;

- (void)send20MessageReceipt:(int64_t)sender
                       msgId:(int64_t)msgId
                      msgids:(NSArray<NSNumber *> *)msgids;

@end
