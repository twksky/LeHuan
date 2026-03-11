//
//  GCConversation.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//
//  会话模型

#import <Foundation/Foundation.h>
#import "GCMessage.h"
#import "GCUserModel.h"

@interface TCYGCConversation : NSObject {
    GCMessage *_latestMessage;
}

/** 会话类型 */
@property (nonatomic, assign) GCConversationType  type;

/** 会话id */
@property (nonatomic, assign) int64_t             conversationId;

/** 会话未读的消息数量 */
@property (nonatomic, assign) int64_t             unreadMessagesCount;

/** 会话时间（最新一条消息的时间） */
@property (nonatomic, assign) int64_t             timestamp;

/** 记录会话需要拉取离线的起始时间，大于0说明存在离线，等于0则代表已拉取成功 */
@property (nonatomic, assign) int64_t             fetchOfflineTime;

/// 置顶 1 :置顶
@property (nonatomic, assign) int             isTop;

// 是否手动取消过置顶 默认没有
@property (nonatomic ,assign) BOOL manualCancelTop;

// 是否自动置顶过 默认没有
@property (nonatomic, assign) BOOL autoTop;

// 聊天轮数,== 3轮的时候 不再弹框，弹出拨打视频
@property (nonatomic, assign)int32_t chatRound;

// 是否显示主动拨打弹窗，聊天数量达到3次显示一次
@property (nonatomic, assign)BOOL showRtcAlert;

/** 会话对应的User信息 */
@property (nonatomic, strong) GCUserModel     *user;

/** 会话对应famiy信息 */
@property (nonatomic, strong) GCFamilyModel   *family;

/** 会话最新一条消息 */
@property (nonatomic, strong) GCMessage       *latestMessage;

///需要高亮的 msgid
@property (nonatomic, assign) int64_t highLMsgId;
///需要高亮的
@property (nonatomic, strong) GCMessage *hightMessage;

// 在线状态
@property (nonatomic, strong) GCUserOnlineItem *onlineItem;

// 依附的信息
@property (nonatomic, strong)id attachData;




// 是否需要自动置顶
- (BOOL)needAutoTop;

// 取消自动置顶
- (BOOL)cancelAutoTop;

/// 是否官方会话
- (BOOL)isOfficial;

/// 会话的最新一条消息的描述
- (NSMutableAttributedString *)displayAttributeText;

/*!
 * @brief 构造会话
 *
 * @param conversationId 会话Id
 * @param type           会话类型
 *
 * @return 返回会话实例 <GCConversation>
 */
+ (instancetype)conversationWithId:(int64_t)conversationId type:(GCConversationType)type;

/*!
 * @brief 构造会话，将服务端返回的数据转成GCConversation
 *
 * @param data 服务端返回的会话数据
 *
 * @return 返回会话实例 <GCConversation>
 */
+ (instancetype)conversationFromServiceData:(NSDictionary *)data;

/*!
 * @brief 构造会话，将用户转成GCConversation
 *
 * @param user 用户模型
 *
 * @return 返回会话实例 <GCConversation>
 */
+ (instancetype)conversationWithUser:(GCUserModel *)user;

- (BOOL)isSystemConversation;



/// 判断是否满足未读消息
- (BOOL)satisfyUnreadMsg;

- (BOOL)needClearLowIntimacyConversion;
@end



