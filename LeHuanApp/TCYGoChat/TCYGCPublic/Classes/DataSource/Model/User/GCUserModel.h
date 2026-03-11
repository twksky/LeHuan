//
//  GCUserModel.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  用户信息模型

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"
#import "GCUserLevelModel.h"
#import "GCFamilyModel.h"


@class GCNobleModel,GCUserLocationModel, GCUserLevelModel,GCPrivacySetting,GCUserVipModel,GCUserDressUp;

//红名设置
#define GCSetRedUserName(user,lab) \
if ([user getRedNameRights]) { \
    if ([lab isKindOfClass:[UILabel class]]) { \
        ((UILabel *)lab).textColor = GCColor_Red; \
    } else if ([lab isKindOfClass:[UIButton class]]) { \
        [((UIButton *)lab) setTitleColor:GCColor_Red forState:UIControlStateNormal]; \
    } \
} \


@interface GCUserModel : NSObject

/** 记录此次App启动是否成功获取过配置 */
@property (nonatomic, assign) BOOL  isUpdateSuccess;

/** 用户Id */
@property (nonatomic, assign) int64_t       userId;

/** 用户类型 */
@property (nonatomic, assign) GCUserType    ut;

/** 用户GoChat号 */
@property(nonatomic, copy) NSString         *account;

/** 手机号 */
@property (nonatomic, assign) int64_t       phone;

/** 昵称 */
@property(nonatomic, copy) NSString         *nickname;

/** 头像 */
@property(nonatomic, copy) NSString         *avatar;

/** 高质量
 */
@property(nonatomic, assign) BOOL         highQuality;

/** 性别 */
@property(nonatomic, assign) GCGenderType   gender;

/** 生日，毫秒时间戳 */
@property (nonatomic, assign) int64_t       birthDay;

/** 身高 */
@property (nonatomic, assign) int           height;

/** 体重 */
@property (nonatomic, assign) int           weight;

/** 学校 */
@property (nonatomic, copy) NSString        *school;

/** 位置 弃用 */
//@property (nonatomic, copy) NSString        *location;

/** 位置 信息 */
@property (nonatomic, strong) GCUserLocationModel * loc;


///对方与自己的距离,单位: m
@property (nonatomic,assign) CGFloat distance;

/** 标签，数组使用逗号分割 */
@property (nonatomic, copy) NSString        *label;

/** 自我介绍 */
@property (nonatomic, copy) NSString        *introduction;

/** 签名 */
@property (nonatomic, copy) NSString        *signature;

/** 语音签名 */
@property (nonatomic, copy) NSString        *voiceSignature;

/// 语音时长
@property (nonatomic, assign) int32_t voiceLen;

/** 职业 */
@property (nonatomic, copy) NSString        *profession;

/** 家乡 */
@property (nonatomic, copy) NSString        *hometown;

/** 账号封禁状态 */
@property (nonatomic, assign) GCAccountStatus     status;

/** 账号风控状态 保留字段 */
@property (nonatomic, assign) GCAccountRiskStatus ristStatus;

/** 账号禁言状态 */
@property (nonatomic, assign) GCAccountMuteStatus muteStatus;

/** 账号注销状态 */
@property (nonatomic, assign) GCAccountRevokedStatus revoked;



/** 感情状态 */
@property (nonatomic, assign) GCEmotionStatus     emotionStatus;

/** 学历 */
@property (nonatomic, assign) GCEducationType     educationType;

/** 收益级别 */
@property (nonatomic, assign) GCIncomeLevel       incomeLevel;

/** 住房情况 */
@property (nonatomic, assign) GCHousingType       housingType;

/** 购房情况 */
@property (nonatomic, assign) GCOwnHouseType      houseType;

/** 购车情况 */
@property (nonatomic, assign) GCPersonCarType     carType;

/** 是否新人 */
@property (nonatomic, assign) BOOL isNew;
///新人过期时间
@property (nonatomic, assign) int64_t noNew;


/** 资料是否完善 */
@property (nonatomic, assign) BOOL isPerfectInfo;

/** 备注名 */
@property (nonatomic, copy) NSString * remarkName;

/** 被心动数 */
@property (nonatomic, assign) int32_t beLikeNum;

/** 是否设置密码 */
@property (nonatomic, assign) BOOL setPwd;

/** 是否设置邀请码 */
@property (nonatomic, assign) BOOL setInviteCode;

/** 注册时间 */
@property (nonatomic, assign) int64_t registerTime;
/** 被点赞数 */
@property (nonatomic, assign) int32_t beThumbsUp;

///真人认证
@property (nonatomic,assign) BOOL realAuth;
///手机认证
@property (nonatomic,assign) BOOL phoneAuth;
///身份证实名认证
@property (nonatomic,assign) BOOL idAuth;
///是否已心动(搭讪)
@property (nonatomic,assign) BOOL liked;

//MARK: 关系

///是否 关注
@property (nonatomic, assign) BOOL isAttention;
///是否 粉丝
@property (nonatomic, assign) BOOL isFans;

/// 财富等级
@property (nonatomic, strong) GCUserLevelModel *wealth;

/// 魅力等级
@property (nonatomic, strong) GCUserLevelModel *charm;

/// 贵族
@property (nonatomic, strong) GCNobleModel * noble;

///家族信息 外部赋值
@property (nonatomic, strong) GCFamilyModel * family;

/** 是否好友 ： isAttention && isFans */
@property (nonatomic, assign) BOOL isFriend;

/** 亲密度  */
@property (nonatomic, assign) int64_t intimacy;
///亲密度等级
@property (nonatomic, strong) GCUserLevelModel *intiLevel;

/// 隐私权限 detail赋值
@property (nonatomic, strong) GCPrivacySetting * privacy;

/** 麦位Id 当前只有发红包用，不存储 */
@property (nonatomic, assign) int64_t         micId;

/** vip信息 */
@property (nonatomic, strong)GCUserVipModel *vip;

// 气泡装扮
@property (nonatomic ,strong)GCUserDressUp *bubbleFrame;

// 头像装扮
@property (nonatomic ,strong)GCUserDressUp *avatarFrame;

// 视频链接
@property (nonatomic, copy)NSString *videoLink;

@property (nonatomic, copy)NSString *videoPhoto;

// 自己的邀请码
@property (nonatomic ,copy)NSString *inviteCode;

// 女性用户旧的等级
@property (nonatomic, assign)int32_t girlGradeOld;

// 女性用户新的等级
@property (nonatomic, assign)int32_t girlGradeNew;

// 男性用户等级
@property (nonatomic ,assign)int32_t maleGrade;

// 两个值 1是新new，2是旧old 只有男有，如果userKind=1  女grade 传 new;
@property (nonatomic, assign)int32_t userKind;


@property (nonatomic, assign)int32_t grade;

- (BOOL)hasVideoShow;


/// 视频推荐弹窗里判断是否老用户，大于一天
- (BOOL)isOldForRecommend;

///备注名称 -> 昵称
- (NSString *)disPlayName;

/// 是否被封禁
- (BOOL)isBanned;

/// 是否星级团队长或星级团队下属
- (BOOL)isStar;

/// 亲密度是否达到发送图片
- (BOOL)intimacyEnableImageMsg;

/// 亲密度是否达到发送视频
- (BOOL)intimacyEnableVideoMsg;

/// 亲密度是否达到音视频聊天
- (BOOL)intimacyEnableRtcMsg;

/// 是否为家族成员
/// @param familyId 家族id
- (BOOL)isFamilyMember:(int64_t)familyId;

- (BOOL)isMale;
- (BOOL)isFemale;

#pragma mark- 类型获取对应的字符串
/// 通过类型获取字符串 性别
- (NSString *)getGenderStr;

/// 通过类型获取字符串 情感状态
- (NSString *)getEmotionStr;

/// 通过类型获取字符串 学历
- (NSString *)getEduStr;

/// 通过类型获取字符串 收入等级
- (NSString *)getIncomeStr;

/// 通过类型获取字符串 住房情况
- (NSString *)getHousingStr;
/// 通过类型获取字符串 是否购房
- (NSString *)getHouseStr;

/// 通过类型获取字符串 购车情况
- (NSString *)getCarStr;

/// 获取职业描述
- (NSString *)displayProfession;

#pragma mark -- 获取对应类型的枚举值
/// 通过字符串获取 情感状态
- (GCEmotionStatus)getEmotionTypeWithString:(NSString *)string;
/// 通过字符串获取 学历
- (GCEducationType)getEduTypeWithString:(NSString *)string;
/// 通过字符串获取 年收入
- (GCIncomeLevel)getIncomeTypeWithString:(NSString *)string;
/// 通过字符串获取 住房情况
- (GCHousingType)getHousingTypeWithString:(NSString *)string;
/// 通过字符串获取 是否购房
- (GCOwnHouseType)getHouseTypeWithString:(NSString *)string;
/// 通过字符串获取 购车情况
- (GCPersonCarType)getCarTypeWithString:(NSString *)string;

#pragma mark-
// 红名权益
-(BOOL)getRedNameRights;

#pragma mark - 是否官方号
- (BOOL)isOfficeAccount;

- (int32_t)getTargetLevel:(int32_t)useKind;

// 更新用户亲密度等级时间
- (void)updateUseLevelTime;

@end

@interface GCLoginReplyModel : NSObject
/** authKey */
@property (nonatomic, assign) int64_t       authKey;
/** isRegister */
@property (nonatomic, assign) BOOL isRegister;
/** 用户model */
@property (nonatomic, strong) GCUserModel *user;
/// 上次离线时间（毫秒时间戳）
@property (nonatomic, assign) int64_t       offlineTime;
@end


/// 贵族权益
@interface GCNobleAuthorityModel : NSObject
//id
@property (nonatomic, assign) int32_t aId;
//标题
@property (nonatomic, copy) NSString *title;
//描述
@property (nonatomic, copy) NSString *desc;
//图标
@property (nonatomic, copy) NSString *icon;
//激活图标
@property (nonatomic, copy) NSString *activeIcon;
//详情图
@property (nonatomic, copy) NSString *detailSrc;
//详情描述
@property (nonatomic, copy) NSString *detailDesc;

@end

/// 贵族商品信息
@interface GCNobleProductModel : NSObject
//商品id
@property (nonatomic, assign) int32_t productId;
//对应贵族id
@property (nonatomic, assign) int32_t nobleId;
//月数
@property (nonatomic, assign) int32_t days;
//人民币价格(单位:分)
@property (nonatomic, assign) int32_t price;
//iap人民币价格(单位:分)
@property (nonatomic, assign) int32_t iapPrice;
//赠送金币
@property (nonatomic, assign) int64_t giveCoin;
//排序
@property (nonatomic, assign) int32_t rank;
//iap商品id
@property (nonatomic, copy) NSString *iapId;
//显示时长
@property (nonatomic, copy) NSString *showDuration;


@end


/// 贵族信息
@interface GCNobleModel : NSObject
//  伯爵 3
@property (nonatomic, assign) int64_t nobleId;

/// 名称
@property (nonatomic, copy) NSString * name;

/// 图标
@property (nonatomic, copy) NSString * icon;

/// 拥有的权限列表(id)
@property (nonatomic, strong) NSArray * authorities;

///过期时间（毫秒）
@property (nonatomic, assign) int64_t expiredAt;
/// 可选订单
@property (nonatomic, copy) NSArray<GCNobleProductModel *> *products;


@end



///  用户定位信息
@interface GCUserLocationModel : NSObject
/// 定位省份（数据已经剔除 “省”）
@property (nonatomic, copy) NSString * province;
/// 定位的城市（数据已经剔除 “市”）
@property (nonatomic, copy) NSString * city;
@end


/// 隐私权限
@interface GCPrivacySetting : NSObject

@property (nonatomic, assign) BOOL hideGuardAngel; //隐藏守护天使
@property (nonatomic, assign) BOOL hideGuardUser; //隐藏守护者
@property (nonatomic, assign) BOOL hideWealth; //隐藏土豪与魅力值
@property (nonatomic, assign) BOOL hideMedal; // 隐藏勋章
@property (nonatomic, assign) BOOL hideGift;  //隐藏礼物墙

@end


// 视频推荐用户信息
@interface GCVideoRecUserModel : NSObject
/** 生日，毫秒时间戳 */
@property (nonatomic, assign) int64_t       birthDay;

@property (nonatomic, copy) NSString * icon;

@property (nonatomic, copy) NSString * name;

@property (nonatomic, copy) NSString * charge;

@property (nonatomic, assign) int64_t       userID;

/** 身高 */
@property (nonatomic, assign) int           height;

@property (nonatomic, copy) NSString        *sign;

/** 职业 */
@property (nonatomic, copy) NSString        *job;

@property (nonatomic, copy) NSString *videoUrl;

@property (nonatomic, copy) NSString *videoPic;



@end


#pragma mark -- vip  信息

@interface GCUserVipModel : NSObject

// vip 状态 true: vip false:非vip
@property (nonatomic, assign) BOOL  status;

@property (nonatomic, assign) int64_t expire;

- (BOOL)isVip;

@end


#pragma mark - 头像装扮

@interface GCUserDressUp : NSObject

// 到期时间
@property (nonatomic, assign)int64_t expire;

// 头像方形图
@property (nonatomic, strong)NSString *squareIcon;

// 头像圆形
@property (nonatomic, strong)NSString *circularIcon;

// 消息气泡背景
@property (nonatomic, strong)NSString *msgBubbleIcon;

- (BOOL)hasSquareIcon;
- (BOOL)hasCircularIcon;
- (BOOL)hasBubbleIcon;

@end


#pragma mark -- 滚动聊天信息

@interface GCUserRollChatItem : NSObject

@property (nonatomic, assign) int64_t userID;

@property (nonatomic, copy) NSString *nickName ;

@property (nonatomic, copy) NSString *iconUrl;

// 搭讪语
@property (nonatomic, copy) NSString *content;


@end



#pragma mark -- 用户在线信息
@interface GCUserOnlineItem : NSObject

@property (nonatomic, assign) int64_t userId;

// 服务器时间
@property (nonatomic, assign) int64_t serverTimestamp ;

// 当前用户时间戳
@property (nonatomic, assign) int64_t timestamp;

// 是否隐身 1.正常   2，隐身 男号才可用
@property (nonatomic,assign)int32_t  onlineInvisibility;

// 搭讪语
@property (nonatomic, copy) NSString *content;

- (BOOL)isOnline;


//+ (GCUserOnlineItem *)generateOnlineItem:(int64_t)userId map:(NSDictionary *)map;
+ (GCUserOnlineItem *)generateOnlineItem:(int64_t)userId
                                     map:(NSDictionary *)map
                              stimestamp:(int64_t)stimestamp;

@end

