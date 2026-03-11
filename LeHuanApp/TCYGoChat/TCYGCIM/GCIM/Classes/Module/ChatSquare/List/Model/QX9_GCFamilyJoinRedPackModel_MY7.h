//
//  GCFamilyJoinRedPackModel.h
//  GCIM
//
//  Created by HuanZheng on 2022/5/11.
//
// 加入家族红包model

#import <Foundation/Foundation.h>
#import <GCPublic/GCDefines_Enum.h>

@class GCFamilyJoinReward;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyJoinRedPackModel_MY7 : NSObject
@property (nonatomic, strong) GCFamilyJoinReward *info;
@end


@interface GCReqUpdateFamilyJoinRedPackModel : NSObject
//家族id
@property (nonatomic, assign) int64_t familyId;
//加入可得红包
@property (nonatomic, assign) int64_t onceCoinNum;
//附言
@property (nonatomic, copy) NSString *attach;
//开关
@property (nonatomic, assign)  GCFamilyJoinRewardStatus status;

@end

@interface GCFamilyJoinAddRedPackModel : NSObject
//家族id
@property (nonatomic, assign) int64_t familyId;
//池内总金币
@property (nonatomic, assign) int64_t totalCoinNum;

@end
NS_ASSUME_NONNULL_END
