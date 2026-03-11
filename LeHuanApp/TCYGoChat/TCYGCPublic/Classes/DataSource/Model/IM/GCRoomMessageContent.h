//
//  GCRoomMessageContent.h
//  GCPublic
//
//  Created by alfie on 2022/4/26.
//
//  房间消息Content

#import "GCMessageContent.h"

@class GCAudioRoomRankItem;

/// 房间消息 富文本点击类型
typedef NS_ENUM(NSUInteger, GCRoomMessageAttributeType) {
    GCRoomMessageAttributeTypeNone,  ///< 默认无点击
    GCRoomMessageAttributeTypeShare, ///< 点击分享
    GCRoomMessageAttributeTypeWelcome, ///< 点击欢迎他/她
    GCRoomMessageAttributeTypeUser,///<
};

typedef void(^GCRoomMessageAttributeTapAction)(GCRoomMessageAttributeType type);


#pragma mark - 🌺🌺 GCRoomMessageContent
@interface GCRoomMessageContent : GCMessageContent

/** content类型 */
@property (nonatomic, assign) GCSystemContentType  type;

/** 富文本点击事件 */
@property (nonatomic, copy) GCRoomMessageAttributeTapAction tapAction;

/** 内容文本 */
@property (nonatomic, copy) NSString   *text;

/** 房间类型 */
@property (nonatomic, assign) GCRoomMode  mode;

/** 麦位Id */
@property (nonatomic, assign) int64_t  micId;

/** 用户Id */
@property (nonatomic, assign) int64_t  userId;

/** 目标Id（心动选择用户） */
@property (nonatomic, assign) int64_t  targetId;

/** 热度 */
@property (nonatomic, assign) int64_t  hot;

/** 成员掉线时间戳，用于倒计时 */
@property (nonatomic, assign) int64_t  offlineTimestamp;

/** 家族角色 */
@property (nonatomic, assign) GCFamilyMemberRoleType familyRole;

/** 房间封禁原因 */
@property (nonatomic, copy) NSString     *reason;

#pragma mark - 房间信息更新参数
/** 房间信息更新类型 */
@property (nonatomic, assign) GCRoomInfoType infoType;

/** 房间信息更新值 */
@property (nonatomic, strong) id             infoValue;


#pragma mark - 麦位移动参数
/** 旧麦位Id */
@property (nonatomic, assign) int64_t  oldMicId;

/** 新麦位Id */
@property (nonatomic, assign) int64_t  newMicId;


#pragma mark - 麦位申请参数
/** 未处理的申请数量 */
@property (nonatomic, assign) int64_t  onMicRequestsNum;

///1:同意 2:拒绝
@property (nonatomic, assign) int  op;


#pragma mark - 送礼榜参数
/** 送礼榜前三数据 */
@property (nonatomic, copy) NSArray<GCAudioRoomRankItem *> *topThree;


#pragma mark - 拍拍房相关
///出价
@property (nonatomic, strong) NSArray *bidders;

@property (nonatomic, strong) id bid_user;
///底价
@property (nonatomic, strong) id basePriceGift;

///娱乐房流程
@property (nonatomic, assign) int progress;

@end


#pragma mark - 🌺🌺 GCAudioRoomRankItem
@interface GCAudioRoomRankItem : NSObject

/// 用户id
@property (nonatomic, assign) int64_t userId;

/// 昵称
@property (nonatomic, copy) NSString *nickname;

/// 头像
@property (nonatomic, copy) NSString *avatar;

/// 排名
@property (nonatomic, assign) int32_t rank;

/// 金币
@property (nonatomic, assign) int64_t coin;

/// 性别
@property (nonatomic, assign) GCGenderType gender;

/// 年龄
@property (nonatomic, assign) int32_t age;

/// 魅力等级
@property (nonatomic, assign) int32_t charmLevel;

/// 财富等级
@property (nonatomic, assign) int32_t wealthLevel;

/// 贵族id
@property (nonatomic, assign) int32_t nobleId;

@end



