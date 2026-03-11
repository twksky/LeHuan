//
//  GCUserDetailModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/1/25.
//
// 用户详情

#import <Foundation/Foundation.h>
#if __has_include(<GCPublic/GCDefines_Enum.h>)
#import <GCPublic/GCDefines_Enum.h>
#else
#import "GCDefines_Enum.h"
#endif
#import "GCUserModel.h"
#import "GCFamilyModel.h"

@class GCGuardianModel;
@class GCGuardianLevelModel;
@class GCPrivacySetting;
@class GCGuardAngelModel;


NS_ASSUME_NONNULL_BEGIN


@interface GCUserDetailModel : NSObject

@property (nonatomic, strong) GCUserModel * user; //用户信息
///对方与自己的距离,单位: km
@property (nonatomic,assign) CGFloat distance;

//家族信息
@property (nonatomic, strong) GCFamilyModel * family;
//收到的礼物列表,目前为占位字段
@property (nonatomic, strong) NSArray * gifts;


/// 是否关注
@property (nonatomic, assign) BOOL follow;
/// 是否关注了我
@property (nonatomic, assign) BOOL followMe;

/// 守护信息
@property (nonatomic, strong) GCGuardianModel * guardian;

/** 亲密度  */
@property (nonatomic, assign) int64_t intimacy;

@property (nonatomic, strong) GCUserLevelModel *intiLevel;

///  是否已拉黑
@property (nonatomic, assign) BOOL block;


/// 隐私权限
@property (nonatomic, strong) GCPrivacySetting * privacy;

// 最新守护天使数据

@property (nonatomic, strong) GCGuardAngelModel *angel;

// 图片
@property (nonatomic, strong) NSArray *pictures;

// 视频播放链接
@property (nonatomic, strong) NSString *videoLink;
// 视频封面
@property (nonatomic, strong) NSString *videoPhoto;

// 每分钟视频金币数量
@property (nonatomic ,assign) int32_t videoCoin;

// 是否修改过年龄
@property (nonatomic, assign) BOOL changeAge;

@end



/// 守护信息
@interface GCGuardianModel : NSObject

@property (nonatomic, strong) GCUserModel * user;
@property (nonatomic, strong) GCGuardianLevelModel * level;

// 已守护天数
@property (nonatomic, assign) int32_t days;
//  亲密度
@property (nonatomic, assign) int64_t intimacy;
// 是否守护过
@property (nonatomic, assign) BOOL hasGuard;
// 是否守护
@property (nonatomic, assign) BOOL inGuard;
//  成为守护天使需要的金币
@property (nonatomic, assign) int64_t becomeCondition;
//  差距,还差多少成为守护天使
@property (nonatomic, assign) int64_t gap;
//  成为守护天使的阈值
@property (nonatomic, assign) int64_t threshold;
// 是否匿名守护
@property (nonatomic, assign) BOOL anonymous;


@end

/// 守护等级
@interface GCGuardianLevelModel : NSObject
//等级(终身守护 level = 11)
@property (nonatomic, assign) int32_t level;
//头像
@property (nonatomic, copy) NSString * icon;
//经验
@property (nonatomic, assign) int64_t exp;
//下一级经验值
@property (nonatomic, assign) int64_t nextLevelExp;

//名称
@property (nonatomic, copy) NSString * name;

@end

/// 成为守护天使条件
@interface GCGuardianBecomeConditionModel : NSObject

// 需要金币
@property (nonatomic, assign) int64_t coin;
/* 守护等级 */
@property(nonatomic,strong)GCGuardianLevelModel *lv;

@end


#pragma mark - 新版守护信息


@interface GCGuardAngelModel : NSObject

@property (nonatomic, assign)BOOL have; // 是否有守护天使

@property (nonatomic, strong) GCUserModel * user; // 守护人员信息

@property (nonatomic, assign) BOOL hide; // 是否隐藏守护天使

@property (nonatomic, assign) int64_t gold; //守护天使消耗金币数

@property (nonatomic, assign) int64_t need; //最低守护花费

@property (nonatomic, assign) BOOL blur; // 是否毛玻璃

@end

NS_ASSUME_NONNULL_END
