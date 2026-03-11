//
//  GCMessageContent.h
//  GCPublic
//
//  Created by apple on 2022/2/12.
//
//  系统消息体

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"

#pragma mark - 🌺🌺Content基类
@class GCGiftModel,TAUserModel,GCGiftMicUser;
@class GCUserRollChatItem;

@interface GCMessageContent : NSObject

/** 类名，需要入库用于正确转化数据 */
@property (nonatomic, copy) NSString            *contentClass;

/** contentId */
@property (nonatomic, copy) NSString            *contentId;

/// 置顶消息
@property (nonatomic, assign) BOOL top;

///是否是新的版本声网通话
@property (nonatomic, assign) BOOL                newAgora;

/// 消息类型
//@property (nonatomic, assign) GCMessageType     msgType;

- (GCMessageType)msgType;

/// 将Body转成接口传输用的json字符串
- (NSString *)modelToDto;

/// 根据会话类型和消息类型，返回对应的content的类型
+ (Class)contentClassForMsgType:(GCMessageType)msgType contentType:(GCSystemContentType)contentType;

/*!
 * @brief 构造文本消息content (emoji表情消息也属于文本消息）
 *
 * @param text 文本内容
 * @return 返回 <GCTextMessageContent> 实例
 */
+ (__kindof GCMessageContent *)contentWithText:(NSString *)text;

/*!
 * @brief 构造 @消息 content
 *
 * @param text 文本内容
 * @param memberIds  用户id 逗号隔开(传空则为普通消息)
 * @return 返回 <GCTextMessageContent> 实例
 */
+ (__kindof GCMessageContent *)contentWithText:(NSString *)text memberIds:(NSString *)memberIds;


/*!
 * @brief 构造语音消息content
 *
 * @param voice    语音地址
 * @param duration 语音时长
 * @return 返回 <GCVoiceMessageContent> 实例
 */
+ (__kindof GCMessageContent  *)contentWithVoice:(NSString *)voice duration:(int)duration;

/*!
 * @brief 构造图片消息content
 *
 * @param image      图片地址
 * @param size       图片尺寸
 * @param fileLength 图片文件大小
 * @param original   是否原图
 * @return 返回 <GCImageMessageContent> 实例
 */
+ (__kindof GCMessageContent  *)contentWithImage:(NSString *)image size:(CGSize)size fileLength:(NSInteger)fileLength original:(BOOL)original;

/*!
 * @brief 构造视频消息content
 *
 * @param video      视频地址
 * @param coverImage 视频封面图
 * @param size       视频尺寸
 * @param fileLength 视频文件大小
 * @param duration   视频时长
 * @return 返回 <MOVideoMessageContent> 实例
 */
+ (__kindof GCMessageContent *)contentWithVideo:(NSString *)video coverImage:(NSString *)coverImage size:(CGSize)size fileLength:(NSInteger)fileLength duration:(int)duration;

/*!
 * @brief 构造音视频通话消息content
 *
 * @param room     房间Id
 * @param type     通话类型
 * @param event    事件类型
 * @param token    声网Token
 * @param callTime 通话时长
 * @param callerId 发起方Id
 * @param cameraEnable 摄像头是否开启
 * @return 返回 <GCRtcMessageContent> 实例
 */
+ (__kindof GCMessageContent *)contentWithRtcCallType:(GCCallType)type event:(GCRtcEvent)event room:(NSString *)room token:(NSString *)token callTime:(int64_t)callTime callerId:(int64_t)callerId cameraEnable:(BOOL)cameraEnable;

/// 构造回复消息content
/// @param reMsgId 被回复msg id
/// @param reType 被回复msg 类型
/// @param reMsgSendId 被回复msg 发送者id
/// @param reTime 被回复msg 时间
/// @param reContent 被回复msg content json
/// @param sendContent 当前消息 message content
+ (instancetype)contentWithReplyMsgID:(int64_t)reMsgId msgType:(GCMessageType)reType msgSendId:(int64_t)reMsgSendId msgTime:(int64_t)reTime msgContent:(NSString *)reContent sendMessageContent:(GCMessageContent *)sendContent;


/// 构造礼物消息content
/// @param gift 礼物model
/// @param rank 礼物排序
/// @param count 礼物数量
/// @param userId 接受者id
/// @param comment 附加文本
/// @param combo 连击数
+ (instancetype)contentWithGiftModel:(GCGiftModel *)gift
                              count:(int32_t)count
                               rank:(int32_t)rank
                             userId:(int64_t)userId
                            comment:(NSString *)comment
                              combo:(int32_t)combo;

@end


#pragma mark - 🌺🌺文本消息

@interface GCTextMessageContent : GCMessageContent

/** 文本内容 */
@property (nonatomic, copy) NSString            *text;

@end


#pragma mark - 🌺🌺文件消息

@interface GCFileMessageContent : GCMessageContent

/** 文件大小 */
@property (nonatomic, assign) CGFloat           fileLength;

/** 服务器路径 */
@property (nonatomic, copy) NSString            *remoteUrl;

/** 本地相对路径 */
@property (nonatomic, copy) NSString            *relativePath;

/** 本地绝对路径 */
@property (nonatomic, copy) NSString            *localUrl;

@end


#pragma mark - 🌺🌺语音消息

@interface GCVoiceMessageContent : GCFileMessageContent

/** 语音时长 */
@property (nonatomic, assign) NSInteger         duration;

@end


#pragma mark - 🌺🌺图片消息

@interface GCImageMessageContent : GCFileMessageContent

/** 是否原图 */
@property (nonatomic, assign) BOOL              original;

/** 宽度 */
@property (nonatomic, assign) CGFloat           width;

/** 高度 */
@property (nonatomic, assign) CGFloat           height;

@end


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

//@property (nonatomic, assign) int32_t       type;

/** 通话内容显示，结束原因、通话时长 */
@property (nonatomic, copy) NSString        *displayContent;

/** 音视频会话列表的内容显示 */
@property (nonatomic, copy) NSString        *displayConversationContent;

// 亲密度
@property (nonatomic, strong) NSString * intimacy;

// 积分
@property (nonatomic, strong) NSString * point;

@property (nonatomic, copy) NSMutableAttributedString  *attributeText;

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
@property (nonatomic, strong) NSArray <TAUserModel *>*inIdsUsers;

@property (nonatomic, strong) TAUserModel *receiver;

@property (nonatomic, strong) GCGiftModel *giftModel;
///收礼用户
@property (nonatomic, strong) NSArray <GCGiftMicUser *>*micUsers;

/** 房间收礼者的麦位Id */
@property (nonatomic, assign) int64_t     micId;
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


#pragma mark - 🌺🌺 @消息
@interface GCATMessageContent : GCMessageContent

/** 文本内容 */
@property (nonatomic, copy) NSString            *text;

/** at 成员id 数组转字符串 */
@property (nonatomic, copy) NSString            *memberId;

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

@end



