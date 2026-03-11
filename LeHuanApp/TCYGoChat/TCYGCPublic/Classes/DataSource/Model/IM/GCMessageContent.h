//
//  GCMessageContent.h
//  GCPublic
//
//  Created by alfie on 2022/2/12.
//
//  系统消息体

#import <Foundation/Foundation.h>
#import "GCMessageContent.h"   // 使用 Public 侧的统一 IM 消息体定义


#pragma mark - 🌺🌺视频消息

@interface GCVideoMessageContent : GCFileMessageContent

/** 视频时长 */
@property (nonatomic, assign) NSInteger         duration;

/** 宽度 */
@property (nonatomic, assign) CGFloat           width;

/** 高度 */
@property (nonatomic, assign) CGFloat           height;

/** 封面图服务器路径 */
@property (nonatomic, copy) NSString            *remoteCoverUrl;

/** 封面图本地路径 */
@property (nonatomic, copy) NSString            *localCoverUrl;

/** 封面图本地相对路径 */
@property (nonatomic, copy) NSString            *coverRelativePath;

@end


#pragma mark - 🌺🌺问答消息

@interface GCQuestionAnswerMessageContent : GCMessageContent


///问题文本
@property (nonatomic, copy) NSString *desc;
///是否问题
@property (nonatomic, assign) BOOL isQuestion;
///答案数组
@property (nonatomic, strong) NSArray *answers;

///答案index，未回答
@property (nonatomic, assign) int32_t answerIndex;
///问题的msgId ,回答时赋值，更新对应问题
@property (nonatomic, assign) int64_t answerToMsgId;

///回答文本
- (NSString *)answerString;

@end


#pragma mark - 🌺🌺音视频消息

@interface GCRtcMessageContent : GCMessageContent

/** 通话类型 */
@property (nonatomic, assign) GCCallType    callType;

/** 通话发起入口 */
@property (nonatomic, assign) GCRtcEntrance entrance;

/** 发起方Id */
@property (nonatomic, assign) int64_t       callerId;

/** 摄像头状态 */
@property (nonatomic, assign) BOOL          cameraEnable;

/** 房间Id */
@property (nonatomic, copy) NSString        *roomId;

/** 事件类型
 
 相当于type
 */
@property (nonatomic, assign) GCRtcEvent    event;

/** token */
@property (nonatomic, copy) NSString        *token;

/** 通话时长，毫秒 */
@property (nonatomic, assign) int64_t       callTime;

/** 通话时长，兼容安卓那边的time，使用的是秒 */
@property (nonatomic, assign) int64_t       time;

@property (nonatomic, assign) int64_t       serverTime;

/** 通话内容显示，结束原因、通话时长 */
@property (nonatomic, copy) NSString        *displayContent;

/** 音视频会话列表的内容显示 */
@property (nonatomic, copy) NSString        *displayConversationContent;

// 亲密度
@property (nonatomic, strong) NSString * intimacy;

// 积分
@property (nonatomic, strong) NSString * point;

@property (nonatomic, copy) NSMutableAttributedString  *attributeText;

@property (nonatomic, copy) NSString        *message;

- (NSMutableAttributedString *)makeAttribute;

/// 是否语音类型的通话
- (BOOL)isAudio;

/// 自己是否通话发起方
- (BOOL)isCaller;

/// 是否成功接通通话
- (BOOL)isCallSuccess;

/// 是否属于漏接类型
- (BOOL)isMissCall;

- (BOOL)showPointOrIntimacy;




@end


#pragma mark - 🌺🌺 音视频邀请消息
@interface GCRtcInviteMessageContent : GCMessageContent

/** 通话类型 */
@property (nonatomic, assign) GCCallType    callType;

@end


#pragma mark - 🌺🌺回复消息

@interface GCReplyMessageContent : GCMessageContent

//MARK: 被回复（引用）的消息属性
///发送人id
@property (nonatomic, assign) int64_t senderId;
///发送时间
@property (nonatomic, assign) int64_t sendTime;
///被回复消息类型
@property (nonatomic, assign) GCMessageType sendType;
///被回复消息内容 - content json
@property (nonatomic, copy) NSString *sendContent;
///被回复消息ID
@property (nonatomic, assign) int64_t sendMsgId;

//MARK: 回复的消息属性
///回复消息类型
@property (nonatomic, assign) GCMessageType replyType;
///回复消息内容 - content json
@property (nonatomic, copy) NSString *replyContent;
///@id
@property (nonatomic, copy) NSString *atId;

@end


#pragma mark - 🌺🌺礼物消息

@interface GCGiftMessageContent : GCMessageContent

/** 富文本点击事件 */
@property (nonatomic, copy) void(^didSelectedUser)(int64_t userId);

///礼物json
@property (nonatomic, copy) NSDictionary *gift;
//排序值
@property (nonatomic, assign) int32_t rank;
///礼物个数
@property (nonatomic, assign) int32_t num;
///收礼用户ID
@property (nonatomic, assign) int64_t userId;
///连击数
@property (nonatomic, assign) int32_t combo;
///留言
@property (nonatomic, copy) NSString *comment;
///收礼所有用户
@property (nonatomic, strong) NSArray *ids;
/// idsy用户模型
@property (nonatomic, strong) NSArray <GCUserModel *>*inIdsUsers;

@property (nonatomic, strong) GCUserModel *receiver;

@property (nonatomic, strong) GCGiftModel *giftModel;
///收礼用户
@property (nonatomic, strong) NSArray <GCGiftMicUser *>*micUsers;

/** 房间收礼者的麦位Id */
@property (nonatomic, assign) int64_t     micId;

@property (nonatomic, copy) NSString *greeting;

@end


#pragma mark - 🌺🌺红包消息

@interface GCRedPacketMessageContent : GCMessageContent

///红包ID
@property (nonatomic, assign) int64_t rId;
///留言
@property (nonatomic, copy) NSString *attach;
///金币数
@property (nonatomic, assign) int64_t coin;
///红包状态
@property (nonatomic, assign) GCRedPacketStatus status;
///红包发送者ID
@property (nonatomic, assign) int64_t senderId;
///领取的金币数，用来判断群聊中自己是否领取，后端不给状态
@property (nonatomic, assign) int64_t reciveCoin;

@end


#pragma mark - 🌺🌺家族邀请消息

@interface GCFamilyInviteMessageContent : GCMessageContent

/** 家族Id */
@property (nonatomic, assign) int64_t familyId;

/** 家族头像 */
@property (nonatomic, copy) NSString  *avatar;

/** 家族名称 */
@property (nonatomic, copy) NSString  *name;

/** 记录家族是否已解散 */
@property (nonatomic, assign) BOOL    isDissolved;

@end


#pragma mark - 🌺🌺赠送贵族消息

@interface GCPresentNobelMessageContent : GCMessageContent

/** 标题 */
@property (nonatomic, copy) NSString            *title;

/** 图标 */
@property (nonatomic, copy) NSString            *icon;

/** 描述 */
@property (nonatomic, copy) NSString            *desc;

/** 背景色 */
@property (nonatomic, copy) NSString            *color;

/** 贵族等级Id */
@property (nonatomic, assign) GCNobelLevel      nobleId;

@end


#pragma mark - 🌺🌺动态转私信消息
@interface GCMomentMessageContent : GCMessageContent

/** 内容文本 */
@property (nonatomic, copy) NSString            *text;

/** 缩略图 */
@property (nonatomic, copy) NSString            *pic;

/** 动态Id */
@property (nonatomic, assign) int64_t           momentId;

@end


#pragma mark - 🌺🌺空投消息
@interface GCAirDropMessageContent : GCMessageContent

/** 空投事件Id，用于领取空投 */
@property (nonatomic, assign) int64_t            eventId;

/** 空投Id */
@property (nonatomic, assign) int64_t            airDropId;

/** 开始时间 */
@property (nonatomic, assign) int64_t            startTime;

/** 过期时间 */
@property (nonatomic, assign) int64_t            expireTime;

/** 记录状态，该状态不是准确的，请使用getAirDropStatus来获取状态 */
@property (nonatomic, assign) GCAirDropStatus    status;

/** 空投数据，根据Id从本地懒加载 */
@property (nonatomic, strong) GCAirdropItem      *item;

/// 获取空投状态，已领取 > 已抢光 > 已过期 > 未领取
- (GCAirDropStatus)getAirDropStatus;

/// 距离开始空投的剩余时间，毫秒
- (int64_t)remainingTimeStart;

@end


#pragma mark - 🌺🌺 @消息
@interface GCATMessageContent : GCMessageContent

/** 文本内容 */
@property (nonatomic, copy) NSString            *text;

/** at 成员id 数组转字符串 */
@property (nonatomic, copy) NSString            *memberId;

@end


#pragma mark - 🌺🌺 游戏消息 - 骰子
@interface GCDiceMessageContent : GCMessageContent

/** 骰子的值 */
@property (nonatomic, assign) int64_t  value;

@end


#pragma mark - 🌺🌺 游戏消息 - 猜拳
@interface GCFingerGuesssingMessageContent : GCMessageContent

/** 猜拳的值，石头1，剪刀2，布3 */
@property (nonatomic, assign) int64_t  value;

@end

#pragma mark - 🌺🌺 活动助手 活动公告

@interface GCAssistantMessageContent : GCMessageContent
///公告id
@property (nonatomic, assign) int64_t  rId;
///公告类型
@property (nonatomic, assign) GCAssistantType type;
///标题
@property (nonatomic, copy) NSString *title;
///副标题
@property (nonatomic, copy) NSString *subTitle;
///封面
@property (nonatomic, copy) NSString *coverImg;
///跳转类型
@property (nonatomic, assign) GCAssistantLinkType linkType;
///跳转地址
@property (nonatomic, copy) NSString *linkUrl;
///按钮文本
@property (nonatomic, copy) NSString *btnText;
///内容
@property (nonatomic, copy) NSString *content;
///发送时间
@property (nonatomic, assign) int64_t sendTime;
///状态
@property (nonatomic, assign) GCAssistantStatus status;
///携带参数
@property (nonatomic, strong) NSDictionary *param;


@end

#pragma mark - 🌺🌺语聊房邀请消息

@interface GCAudioRoomInviteMessageContent : GCMessageContent

/** 语聊房Id */
@property (nonatomic, assign) int64_t roomId;

/** 语聊房头像 */
@property (nonatomic, copy) NSString  *avatar;

/** 语聊房名称 */
@property (nonatomic, copy) NSString  *name;

///私密模式下可以进入
@property (nonatomic, copy) NSString *token;

/** 记录语聊房是否已解散 */
@property (nonatomic, assign) BOOL    isDissolved;

/** 房间模式 */
@property (nonatomic, assign) GCRoomMode mode;

@end


#pragma mark - 🌺🌺在线通告通知Content

@interface GCSystemOnlineNoticeMessageContent : GCMessageContent

///通告Id
@property (nonatomic, assign) int64_t targetId;

// 停留时长
@property (nonatomic, assign) int32_t stay_duration;

// 滚动次数
@property (nonatomic, assign) int32_t play_count;


// 1.未发送、2.已发送、3.已召回
@property (nonatomic, assign) int32_t status;

// 通告内容
@property (nonatomic, copy)NSString* content;



@end

#pragma mark -- 滚动聊天信息
@interface GCUserRollChatModel : GCMessageContent

// 滚动时间间隔
@property (nonatomic, assign) int32_t interval;

// 时间戳
@property (nonatomic, assign) int64_t timestamp;

// 用户信息
@property (nonatomic, copy) NSArray<GCUserRollChatItem *> *list;


@end


#pragma mark -- 视频语音匹配消息
@interface GCMatchMessageContent : GCRtcMessageContent

// 房间号
@property (nonatomic,copy) NSString *channel;
@property (nonatomic ,copy) NSString *message;
@property (nonatomic ,assign) int32_t kind;

@property (nonatomic, assign) int64_t coin;
@end

#pragma mark --  收到通话结束计时通知
@interface GCRtcCallTimeMessageContent : GCMessageContent


@property (nonatomic ,copy)NSString *channel;


// 通话时长
@property (nonatomic, assign)int32_t duration;


// 自己id
@property (nonatomic, assign)int64_t sender;


// 远端id
@property (nonatomic, assign)int64_t receiver;


@end

