//
//  TAUserModel.h
//  GCPublic
//
//  Created by apple on 2022/1/12.
//
//  用户信息模型

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"
#import "GCUserLevelModel.h"
#import "GCUserModel.h"

@class GCUserLocationModel, GCUserLevelModel,GCPrivacySetting;

//红名设置
//牛逼

@interface TAUserModel : NSObject

+ (TAUserModel *)currentModel;

+ (void)setEmpty;

///数据本地化
- (void)sysncData;

/** 记录此次App启动是否成功获取过配置 */
@property (nonatomic, assign) BOOL  isUpdateSuccess;

/** 用户Id */
@property (nonatomic, assign) int64_t       userId;

/** 用户GoChat号 */
@property(nonatomic, copy) NSString         *account;

/** 手机号 */
@property (nonatomic, assign) int64_t       phone;

/** 昵称 */
@property(nonatomic, copy) NSString         *nickname;

/** 头像 */
@property(nonatomic, copy) NSString         *avatar;

/** 性别 */
@property(nonatomic, assign) GCGenderType   gender;

/** 生日，毫秒时间戳 */
@property (nonatomic, assign) int64_t       birthDay;

/** 身高 */
@property (nonatomic, assign) int           height;

/** 体重 */
@property (nonatomic, assign) int           weight;

//
@property (nonatomic, assign) int           review;

@property (nonatomic, assign) int           specIndo;

- (BOOL)isKai;

+ (BOOL)isKai_chushihua;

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

//* 是否新人 
//@property (nonatomic, assign) BOOL isNew;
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

/// 亲密度是否达到发送图片
- (BOOL)intimacyEnableImageMsg;

/// 亲密度是否达到发送视频
- (BOOL)intimacyEnableVideoMsg;

/// 亲密度是否达到音视频聊天
- (BOOL)intimacyEnableRtcMsg;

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

#pragma mark - 是否官方号
- (BOOL)isOfficeAccount;

- (int32_t)getTargetLevel:(int32_t)useKind;

// 更新用户亲密度等级时间
- (void)updateUseLevelTime;

@end

// GCLoginReplyModel 的定义已经在 GCUserModel.h 中提供，这里不再重复声明
