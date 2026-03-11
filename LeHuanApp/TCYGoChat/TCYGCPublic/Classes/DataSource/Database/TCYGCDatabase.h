//
//  GCDatabase.h
//  AFBrowser
//
//  Created by alfie on 2022/1/6.
//
//  用户数据库管理类

#import <Foundation/Foundation.h>
#import <MWApi/MWApi.h>
#import "GCConversation.h"
#import "GCUserModel.h"
#import "MWDataSync+Extension.h"

@interface TCYGCDatabase : NSObject

/// 关闭数据库
+ (void)closeDatabase;

#pragma mark - 🌺🌺会话表

/*!
 * @brief 获取单个会话，同步
 *
 * @param conversationId 会话Id
 * @param type           会话类型
 * @param create         如果会话不存在，是否创建会话
 * @return 会话实例 <GCConversation>
 */
+ (GCConversation *)getConversationWithId:(int64_t)conversationId type:(GCConversationType)type createIfNotExit:(BOOL)create;

/*!
 * @brief 获取所有会话，异步
 *
 * @param completion 完成的回调，response.data为<GCConversation>的数组
 */
+ (void)getAllConversations:(MWResponseBlock)completion;

/*!
 * @brief 获取需要拉取离线的会话列表
 *
 * @return 返回<GCConversation>的实例数组
 */
+ (NSArray <GCConversation *> *)getOfflineConversations;

/*!
 * @brief 获取所有会话的未读数量
 */
+ (int64_t)getUnReadMessageCountForAllConversations;

/*!
 * @brief 插入会话，同步
 *
 * @param conversation 会话实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)insertConversation:(GCConversation *)conversation;

/*!
 * @brief 删除会话，同步
 *
 * @param conversationId    会话ID
 * @param type 会话类型
 * @param isDeleteMessages  是否删除会话中的消息
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)deleteConversation:(int64_t)conversationId
                                   type:(GCConversationType)type
                       isDeleteMessages:(BOOL)isDeleteMessages;



/// 删除会话
/// @param conversations 会话数组
/// @param isDeleteMessages 是否删除会话中的消息
/// @return response.data 为删除失败的会话数组
+ (MWResponseModel *)deleteConversations:(NSArray <GCConversation *>*)conversations
                        isDeleteMessages:(BOOL)isDeleteMessages;


/// 删除某会话类型所有花花
/// @param type 会话类型
/// @param isDeleteMessages 是否删除会话中的消息
+ (MWResponseModel *)deleteConversationType:(GCConversationType)type isDeleteMessages:(BOOL)isDeleteMessages;


/*!
 * @brief 更新会话所有字段
 *
 * @param conversation 会话实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)updateConversation:(GCConversation *)conversation;

/*!
 * @brief 更新会话置顶
 *
 * @param conversationId 会话id
 * @param type 会话类型
 * @param isTop 置顶

 * @return 返回操作结果 <MWResponseModel>
 */
//+ (MWResponseModel *)updateTopConversation:(int64_t)conversationId type:(GCConversationType)type isTop:(BOOL)isTop;


/*!
 * @brief 更新会话置顶
 * 
 * @param conversationId 会话id
 * @param type 会话类型
 * @param intimacyLevel 根据亲密度值来更新top值
 *
 * @return 返回操作结果 <MWResponseModel>
 */


+ (MWResponseModel *)updateTopConversation:(int64_t)conversationId type:(GCConversationType)type withTopIntimacyLevel:(int32_t)intimacyLevel  isTop:(BOOL)isTop;

//+ (MWResponseModel *)updateTopConversation:(int64_t)conversationId type:(GCConversationType)type withTopIntimacyLevel:(int32_t)intimacyLevel;

/*!
 * @brief 更新会话信息指定字段，请使用MWDataSync来更新会话信息
 *
 * @param conversation 要更新的会话实例
 * @param properties   要更新的会话字段
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)updateConversation:(GCConversation *)conversation properties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option;


/// 更新会话信息
+ (MWResponseModel *)updateTopConversation:(GCConversation *)conversation postNotifcaion:(BOOL)postNotifcaion;

#pragma mark - 🌺🌺消息表

+ (GCMessage *)getMessageWithChannel:(NSString *)channel;
/*!
 * @brief 获取一条消息（包含假删的消息）
 *
 * @param msgId 要获取的消息的id
 * @return 返回消息实例 <GCMessage>
 */
+ (GCMessage *)getMessageWithId:(int64_t)msgId;

/*!
 * @brief 获取一条消息（包含假删的消息）
 *
 * @param msgId 要获取的消息的id
 * @param fromId 要获取的消息的fromId
 * @return 返回消息实例 <GCMessage>
 */
+ (GCMessage *)getMessageWithId:(int64_t)msgId fromId:(int64_t)fromId;

/*!
 * @brief 获取一条消息（未删除）
 *
 * @param msgId 要获取的消息的id
 * @return 返回消息实例 <GCMessage>
 */
+ (GCMessage *)getMessageNotDeleteWithId:(int64_t)msgId;

/*!
 * @brief 根据ContentId获取消息（包含假删消息）
 *
 * @param roomId 要获取消息的contentId
 * @return 返回消息实例 <GCMessage>
 */
+ (GCMessage *)getMessageWithContentId:(NSString *)contentId msgType:(GCMessageType)msgType;

/*!
 * @brief 获取会话的最新一条消息
 *
 * @param conversationId 会话ID
 * @param type           会话类型
 * @return 返回消息实例 <GCMessage>
 */
+ (GCMessage *)getLatestMessageWithConversationId:(int64_t)conversationId type:(GCConversationType)type;

/// 获取会话的最早一条消息，同步
+ (GCMessage *)getFirstMessageWithConversationId:(int64_t)conversationId type:(GCConversationType)type;


/*!
 * @brief 获取会话最新的消息数组
 *
 * @param conversationId 会话ID
 * @param type           会话类型
 * @return 返回消息数组 <GCMessage>
 */
+ (NSArray <GCMessage *> *)getLatestMessagesWithConversationId:(int64_t)conversationId type:(GCConversationType)type count:(NSInteger)count;

/*!
 * @brief 获取所有需要标记已读的消息
 *
 * @return 返回消息数组 <GCMessage>
 */ 
+ (NSArray <GCMessage *> *)getAllNeedsMarkReadMsgs;

+ (NSArray <GCMessage *> *)getAllUnReadMsgs ;

/*!
 * @brief 获取所有需要重新发送的消息
 *
 * @return 返回消息数组 <GCMessage>
 */
+ (NSArray <GCMessage *> *)getAllNeedResendMsgs;

/*!
 * @brief 根据会话获取所有可上传举报的消息记录
 *
 * @return 返回消息数组 <GCMessage>
 */
+ (NSArray <GCMessage *> *)getReportMsgsWithConversationId:(int64_t)conversationId type:(GCConversationType)type;

/*!
 * @brief 获取消息的前后各 count 条消息
 *
 * @return 返回消息数组 <GCMessage>，共 (count * 2 + 1) 条消息
 */
+ (NSArray <GCMessage *> *)getMsgsBesideMsg:(GCMessage *)msg count:(int)count;

/*!
 * @brief 从数据库获取会话的消息，取到的消息按时间排序
 *
 * @param conversationId   会话Id
 * @param conversationType 会话类型
 * @param timestamp        指定时间开始检索，如果时间为0或负数，则从最新消息开始获取
 * @param direction        消息的查找方向
 * @param count            获取的条数
 * @param completion       完成的回调，response.data为<GCMessage>的数组
 */
+ (void)getMessagesWithConversationId:(int64_t)conversationId
                     conversationType:(GCConversationType)conversationType
                            timestamp:(int64_t)timestamp
                            direction:(GCSearchDirection)direction
                                count:(int)count
                           completion:(MWResponseBlock)completion;

/// 从数据库获取包含索引消息的会话消息，取到的消息按时间排序
+ (void)getMessagesWithIndexMsg:(GCMessage *)indexMsg completion:(MWResponseBlock)completion;

/// 搜索聊天记录，当前只有单聊、普通文本及回复
/// @param keyword 关键词
+ (MWResponseModel *)getMessagesWithKeyword:(NSString *)keyword;

/// 搜索聊天记录，当前只有单聊、普通文本及回复
/// @param keyword 关键词
/// @param conversationId conversationId
/// @param conversationType conversationType
/// @param completion response
+ (void)getMessagesWithKeyword:(NSString *)keyword conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType completion:(MWResponseBlock)completion;

///获取最早一条未读 @我的消息
+ (GCMessage *)getFirstAtMessageWithConversationId:(int64_t)conversationId type:(GCConversationType)type;

///获取最新一条需要在会话列表需要高亮展示缩略文案的消息
+ (GCMessage *)getLastNeedHightLightInConversationListWithConversationId:(int64_t)conversationId type:(GCConversationType)type;

/// 获取十分钟问答数据
/// @param conversationId conversationId
/// @param conversationType conversationType
+ (MWResponseModel *)getTenMinQAMsgWithConversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType;


/// 获取最后一个礼物消息
/// @param conversationId conversationId
/// @param conversationType conversationType
+ (MWResponseModel *)getLastGiftMsgWithConversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType;


/// 根据红包ID获取红包
/// @param redpacketId 红包id
/// @param conversationId conversationId
/// @param conversationType conversationType
+ (MWResponseModel *)getRedPacketMsgWithID:(int64_t)redpacketId conversationId:(int64_t)conversationId conversationType:(GCConversationType)conversationType;


/// 获取语音继续播放的下一条
/// @param nowMsg 当前播放
+ (GCMessage *)getVoiceMessageToContinuePlayWithMsg:(GCMessage *)nowMsg;

///获取非速配音视频消息
+ (MWResponseModel *)getRtcMsgWithOutMatch;


/// 获取所有的通话记录
+ (MWResponseModel *)getRtcMsg;

/// 获取自己发送的消息是否满足当天同一个单聊会话发了三条，用于新用户男性的视频推荐弹窗的条件判断
+ (void)hasSendThreeMsgsTodayForConversation:(int64_t)conversationId completion:(void (^)(BOOL hasSend))completion;

/*!
 * @brief 插入一条消息，同步
 *
 * @param message 消息实例
 * @param update 是否更新会话
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)insertMessage:(GCMessage *)message updateConversation:(BOOL)update;

+ (MWResponseModel *)insertMessage:(GCMessage *)message delayUpdateConversation:(float)delay;

/// 插入一个会话多条消息，同步
+ (MWResponseModel *)insertConversationMessages:(NSArray <GCMessage *> *)messages;

/*!
 * @brief 删除一条消息，假删
 *
 * @param msg    要删除的消息
 * @param update 是否更新会话
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)deleteMessage:(GCMessage *)msg updateConversation:(BOOL)update;

/// 删除一条消息
/// @param msg 消息
/// @param real 是否真删除
/// @param update 是否更新会话
+ (MWResponseModel *)deleteMessage:(GCMessage *)msg real:(BOOL)real updateConversation:(BOOL)update;

/*!
 * @brief 删除一个会话的所有消息，假删
 *
 * @param conversationId  要删除的会话的id
 * @param type            要删除的会话的类型
 * @param completion      回调
 */
+ (void)deleteAllMessagesWithConversation:(int64_t)conversationId type:(GCConversationType)type completion:(MWResponseBlock)completion;

+ (void)deleteAllMessagesWithConversation:(int64_t)conversationId type:(GCConversationType)type real:(BOOL)real completion:(MWResponseBlock)completion;


/// 删除同一个会话多条消息
/// @param msgs 消息数组
/// @param real 是否真删
/// @param update 是否更新会话
+ (MWResponseModel *)deleteConversationMessages:(NSArray <GCMessage *>*)msgs real:(BOOL)real updateConversation:(BOOL)update;

/*!
 * @brief 更新本地的消息，同步
 *
 * @param message 消息实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)updateMessage:(GCMessage *)message;

/*!
 * @brief 更新消息的发送状态
 *
 * @param message 消息实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)updateMessageStatus:(GCMessage *)message;

/*!
 * @brief 更新空投消息的空投状态
 *
 * @param content 消息content实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)updateAirDropStatus:(GCAirDropMessageContent *)content;

/// 更新消息，更新指定字段
+ (MWResponseModel *)updateMessage:(GCMessage *)message property:(NSString *)property;

/// 更新金币消息的过期时间状态
+ (MWResponseModel *)updatePointMessageIfExpired:(int64_t)conversationId;

/*!
 * @brief 数据库：将一组消息设置为已读（更新 msg.isRead 字段）
 *
 * @param msgIds 要更新的消息Id的集合
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)markMessagesAsRead:(NSArray <NSNumber *> *)msgIds;

/*!
 * @brief 将一个会话收到的所有未读消息设置为已读，（我已读对方发的消息，更新 msg.isRead 字段）
 *
 * @param conversation  要更新的会话
 * @param completion    回调
 *
 * @discussion
 * msg.isRead 不同于 msg.badge
 * 当进入一个会话时，本地会先清空角标（badge），并发送已读通知给对方
 * 如果发送失败，此时不更新isRead字段，等之后再重试发送通知
 * 如果发送成功，则更新isRead字段为true，之后不再重试
 */
+ (void)markReceivedMessagesAsReadWithConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion;

/*!
 * @brief 将一个会话的某个时间之前的发送的所有未读消息设置为已读（对方已读我发的消息，更新 msg.isRead 字段）
 *
 * @param conversation  要更新的会话
 * @param timestamp     已读时间
 * @param completion    回调
 */
+ (void)markSendMessagesAsReadWithConversation:(GCConversation *)conversation timestamp:(int64_t)timestamp completion:(MWResponseBlock)completion;

/*!
 * @brief 将一个会话的角标清空（更新 msg.badge 字段），使用 GCBadgeService 来调用
 *
 * @param conversation  要清空的会话
 * @param completion    回调
 */
+ (void)clearBadgeForConversation:(GCConversation *)conversation completion:(MWResponseBlock)completion;

///清除心动消息的已读
+ (void)setHeartBeatMessageIsBrowserForConversation:(GCConversation *)conversation;

#pragma mark - 🌺🌺用户表
/*!
 * @brief 获取一个用户
 *
 * @param userId 要获取的用户的id
 * @return 返回用户实例 <GCUserModel>
 */
+ (GCUserModel *)getUserWithId:(int64_t)userId;

/// 获取一批用户
+ (NSArray <GCUserModel *>*)getUsersWithIds:(NSArray *)userIds;

/// 根据关键词获取好友
/// @param keyword 昵称、备注名的关键词
+ (MWResponseModel *)getUsersWithNameKeyword:(NSString *)keyword;

/*!
 * @brief 插入一个用户
 *
 * @param user 用户实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)insertUser:(GCUserModel *)user;

/*!
 * @brief 删除一个用户
 *
 * @param userId 用户Id
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)deleteUser:(int64_t)userId;

/*!
 * @brief 更新用户信息
 *
 * @attention 请使用MWDataSync来更新用户信息
 * @param user 用户实例
 * @return 返回操作结果 <MWResponseModel>
 */
+ (MWResponseModel *)updateUser:(GCUserModel *)user properties:(NSArray <NSString *>*)properties option:(MWDataSyncOption)option;


@end


