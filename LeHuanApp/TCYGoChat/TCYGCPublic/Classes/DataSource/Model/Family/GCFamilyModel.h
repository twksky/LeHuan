//
//  GCFamilyModel.h
//  GCIM
//
//  Created by Yufei on 2022/2/9.
//
// 家族信息

#import <Foundation/Foundation.h>
#if __has_include(<GCPublic/GCDefines_Enum.h>)
#import <GCPublic/GCDefines_Enum.h>
#else
#import "GCDefines_Enum.h"
#endif

@class GCFamilyLevelModel,GCFamilyMemberModel,GCFamilyJoinReward;
NS_ASSUME_NONNULL_BEGIN

/// 家族信息
@interface GCFamilyModel : NSObject


/// 在此家族中
@property (nonatomic, assign) BOOL inFamily;

@property (nonatomic,assign) int64_t familyId;     // "0",

/// 家族状态
@property (nonatomic,assign) GCFamilyStatus status;

/// 家族名
@property (nonatomic,copy) NSString * name;

/// 家族账号
@property (nonatomic,copy) NSString * account;
//威望值
@property (nonatomic,assign) int64_t exp;

/// 家族头像
@property (nonatomic,copy) NSString * avatar;
//签名
@property (nonatomic,copy) NSString * signature;
//公告
@property (nonatomic,copy) NSString * announcement;
//所有者,族长
@property (nonatomic,assign) int64_t owner;
/// 创建时间
@property (nonatomic,assign) int64_t createTime;

/// 位置
@property (nonatomic,copy) NSString * location;

/// 家族等级
@property (nonatomic,strong) GCFamilyLevelModel * level;

/// 家族人数
@property (nonatomic, assign) int64_t memberNum;

/// 家族宣言
@property (nonatomic, copy) NSString * manifesto;

///消息免打扰  true: 开启
@property (nonatomic, assign) BOOL notDisturb;
/// 在该家族中的角色
@property (nonatomic, assign) GCFamilyMemberRoleType role;
/// 禁言状态
@property (nonatomic, assign) GCFamilyMemberMuteType muteStatus;

@property (nonatomic, assign) int64_t rmMuteTime;

/// 家族成员,会话中用到
@property (nonatomic, strong) NSArray <GCFamilyMemberModel *> * members;

@end


/// 家族等级信息
@interface GCFamilyLevelModel : NSObject
//等级
@property (nonatomic, assign) int32_t level;
//头像
@property (nonatomic, copy) NSString * icon;
//威望值
@property (nonatomic, assign) int64_t exp;

/// 下一级的经验
@property (nonatomic, assign) int64_t nextLevelExp;

@end

@interface GCFamilyJoinReward : NSObject
// 家族id
@property (nonatomic, assign) int64_t familyId;
// 总金币数
@property (nonatomic, assign) int64_t totalCoinNum;
// 单个红包金币数
@property (nonatomic, assign) int64_t onceCoinNum;
// 附言
@property (nonatomic, copy) NSString *attach;
// 奖池状态
@property (nonatomic, assign) GCFamilyJoinRewardStatus status;
// 领取次数
@property (nonatomic, assign) int64_t receiveNum;
@end

NS_ASSUME_NONNULL_END
