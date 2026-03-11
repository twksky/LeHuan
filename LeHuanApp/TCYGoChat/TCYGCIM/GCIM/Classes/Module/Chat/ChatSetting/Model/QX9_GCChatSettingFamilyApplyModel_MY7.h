//
//  GCChatSettingFamilyApplyModel.h
//  GCIM
//
//  Created by xqh on 2022/2/23.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCDefines_Enum.h>


NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatSettingFamilyApplyModel_MY7 : NSObject

///用于分页
@property (nonatomic, assign) int64_t applyId;
///用户
@property (nonatomic, strong) GCUserModel *user;
///申请时间
@property (nonatomic, assign) int64_t applyTime;
///申请状态
@property (nonatomic, assign) GCFamilyApplyStatus applyStatus;
///申请理由
@property (nonatomic, copy) NSString *reason;
///加入奖励金币数
@property (nonatomic, assign) int64_t rewardCoinNum;

///退出家族时间
@property (nonatomic, assign) int64_t exitTime;

@property (nonatomic, assign) BOOL isSelect;


@end



@interface GCChatSettingFamilyApplyList : NSObject

@property (nonatomic, strong) NSArray *records;

@property (nonatomic, assign) BOOL hasNext;

@property (nonatomic, assign) int64_t nextPos;

@property (nonatomic, assign) int64_t unread;

@end

NS_ASSUME_NONNULL_END
