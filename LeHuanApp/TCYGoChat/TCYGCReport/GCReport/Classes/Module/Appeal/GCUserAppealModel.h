//
//  GCUserAppealModel.h
//  GCReport
//
//  Created by xqh on 2022/3/7.
//
// 申诉状态返回model

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

@class GCAppealInfo,GCBanInfo,GCFreezeInfo;

@interface GCUserAppealModel : NSObject

@property (nonatomic, assign) GCAccountStatus accountStatus;

@property (nonatomic, strong) GCBanInfo *banInfo;

@property (nonatomic, assign) GCAppealStatus appealStatus;

@property (nonatomic, strong) GCAppealInfo *appealInfo;

@end

@interface GCFamilyAppealModel : NSObject

@property (nonatomic, assign) GCFamilyStatus familyStatus;

@property (nonatomic, strong) GCFreezeInfo *freezeInfo;

@property (nonatomic, assign) GCAppealStatus appealStatus;

@property (nonatomic, strong) GCAppealInfo *appealInfo;

@end


@interface GCBanInfo : NSObject

@property (nonatomic, assign) int64_t banId;
///封禁时间
@property (nonatomic, assign) int64_t banTime;
///封禁理由
@property (nonatomic, copy) NSString *banReason;
///封禁结束时间
@property (nonatomic, assign) int64_t banEndTime;
///是否是永久封禁
@property (nonatomic, assign) BOOL isForeverBan;

/// 封禁时长描述
- (NSString *)displayBanDuration;

@end

@interface GCFreezeInfo : NSObject

@property (nonatomic, assign) int64_t freezeId;
///封禁时间
@property (nonatomic, assign) int64_t freezeTime;
///封禁理由
@property (nonatomic, copy) NSString *freezeReason;


@end




@interface GCAppealInfo : NSObject


@property (nonatomic, assign) int64_t appealId;
///申诉类型
@property (nonatomic, assign) GCAppealType type;
///QQ号
@property (nonatomic, copy) NSString *qqAccount;
///真实姓名
@property (nonatomic, copy) NSString *realName;
///手机号
@property (nonatomic, copy) NSString *phone;
///身份证号
@property (nonatomic, copy) NSString *idNumber;
///身份证照片
@property (nonatomic, copy) NSArray <NSString *> *idCardImages;
///申诉原因
@property (nonatomic, copy) NSString *reason;
///申诉时间
@property (nonatomic, assign) int64_t createTime;
///申述状态
@property (nonatomic, assign) GCAppealStatus status;
///申诉失败原因
@property (nonatomic, copy) NSString *failReason;


@end




