//
//  GCMessage.h
//  GCPublic
//
//  Created by alfie on 2022/1/17.
//
//  消息模型

#import <Foundation/Foundation.h>
#import "GCMessageContent.h"
#import "GCSystemMessageContent.h"
#import "GCRoomMessageContent.h"
#import "GCTVMessageContent.h"
#import "GCMessageStyle.h"
#import "GCUserModel.h"
#import "GCMessageFactory.h"
#import "GCMessageExt.h"

@interface TCYGCMessage : NSObject {
    int64_t _msgId;
    BOOL _isSender, _isRead, _latestMsgEnable, _displayMsgEnable, _shouldSaveToDatabase;
}


/** 消息Id */
@property (nonatomic, assign) int64_t             msgId;
@property (nonatomic, copy) NSString              *secret;
//@property (nonatomic, assign) int64_t             second;

/** content里的唯一Id（部分消息有，如音视频的房间Id），用于在同一消息类型下进行消息过滤，构造contentId需要区分类型 */
@property (nonatomic, copy) NSString              *contentId;

/** 发送消息的时间，毫秒 */
@property (nonatomic, assign) int64_t             timestamp;

/** 消息类型 */
@property (nonatomic, assign) GCMessageType       msgType;
@property (nonatomic, assign) int64_t       sysId;

/** 系统消息类型 */
@property (nonatomic, assign) GCSystemContentType contentType;

/** 发送方Id */
@property (nonatomic, assign) int64_t             fromId;

/** 接收方Id */
@property (nonatomic, assign) int64_t             toId;

/** 自己是否消息发送方 */
@property (nonatomic, assign) BOOL                isSender;

/** 消息发送方用户信息，从User数据库中懒加载获取 */
@property (nonatomic, strong) GCUserModel         *sender;

/** 消息扩展 */
@property (nonatomic, strong) GCMessageExt        *ext;

/** 单聊中对方的用户信息，从User数据库中懒加载获取 */
@property (nonatomic, strong) GCUserModel         *remoteUser;

/** 所属会话的Id */
@property (nonatomic, assign) int64_t             conversationId;

/** 所属会话的类型 */
@property (nonatomic, assign) GCConversationType  conversationType;

/** 消息角标数（消息接收方才有），代表是否已读对方的消息，如果为0，则代表消息已读 */
@property (nonatomic, assign) int                 badge;

/** 消息是否已读（消息发送方才有），代表我发的消息对方是否已读 */
@property (nonatomic, assign) BOOL                isRead;

/** 是否能成为会话的最新消息，如果为True，则会在会话列表进行展示 */
@property (nonatomic, assign) BOOL                latestMsgEnable;

/** 是否在聊天页面中展示该消息 */
@property (nonatomic, assign) BOOL                displayMsgEnable;

/** 消息发送状态 */
@property (nonatomic, assign) GCMessageStatus     status;

///@ 成员id
@property (nonatomic, copy) NSString *atIds;

///是否浏览过
@property (nonatomic, assign) BOOL isBrowsed;

/** 消息审核状态 */
@property (nonatomic, assign) GCMessageReviewStatus reviewStatus;

/** 金币数 */
@property (nonatomic, assign) int64_t             coinNum;

/** 金币状态 */
@property (nonatomic, assign) GCMessageCoinStatus coinStatus;

///积分数(废弃)
@property (nonatomic, assign) int64_t             pointNum;
/** 金币消息的最多积分数 */
@property (nonatomic, copy) NSString *pointNum2;

/** 回复金币消息后实际获得的积分数（不同时效下回复收益比例不同） */
@property (nonatomic, copy) NSString *realPoint;

/** 回复金币消息的过期时间 */
@property (nonatomic, assign) int64_t pointExpireTime;
@property (nonatomic, assign) int64_t expireTime;

///消息来源
@property (nonatomic, assign) GCMessageSource source;

/// 对方最新的一条消息,(目前只要msgType,msgId,sendTime,source)
@property (nonatomic, strong) GCMessage *previous;

/** 消息Cell的UI样式 */
@property (nonatomic, strong) GCMessageStyle      *style;

/** 控制聊天页面中的消息cell是否显示时间 */
@property (nonatomic, assign) BOOL                showCellTime;

/** 消息是否要插入数据库，默认YES */
@property (nonatomic, assign) BOOL                shouldSaveToDatabase;

/// 消息展示内容（用于展示在会话列表，及消息检索）
@property (nonatomic, copy) NSString              *displayContent;

/** 房间消息展示富文本 */
@property (nonatomic, strong) NSMutableAttributedString *displayRoomContent;

/// 消息是否能撤回
- (BOOL)recallEnable;

/// 当前消息类型回复后能否获得金币
- (BOOL)pointReplyValid;

/// 消息体
- (__kindof GCMessageContent *)content;

/*!
 * @brief 构造消息：基础方法
 *
 * @param conversationType 会话类型
 * @param conversationId   会话Id
 * @param from             消息发送方Id
 * @param to               消息接收方Id
 * @param content          消息体内容
 *
 * @return 返回消息实例 <GCMessage>
 */
+ (instancetype)messageWithConversationType:(GCConversationType)conversationType
                             conversationId:(int64_t)conversationId
                                       from:(int64_t)from
                                         to:(int64_t)to
                                    content:(GCMessageContent *)content;

/*!
 * @brief 构造消息：发送消息方法
 *
 * @param conversationType 会话类型
 * @param conversationId   会话Id
 * @param content          消息体内容
 *
 * @return 返回消息实例 <GCMessage>
 */
+ (instancetype)sendMessageWithConversationType:(GCConversationType)conversationType
                                 conversationId:(int64_t)conversationId
                                        content:(GCMessageContent *)content;

/*!
 * @brief 构造消息：将服务端返回的数据转成GCMessage
 *
 * @param data 服务端返回的会话json数据
 *
 * @return 返回消息实例 <GCMessage>
 */
+ (instancetype)messageFromServiceData:(id)data;


- (NSDictionary *)previousNeedParam;


//// 系统在线通告
+ (instancetype)onlineSystemMessageFromServiceData:(id)data;


// 解析滚动聊天消息
+ (instancetype)rollChatMessageServiceData:(id)data;


// 支付成功通知消息
+ (instancetype)nativePaySuccessMessageServiceData:(id)data;

+ (instancetype)rtcCallTimeMessageData:(id)data;

+ (instancetype)rtcMessageFromCache:(id)data;

@end



