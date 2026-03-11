//
//  GCSignInTaskListModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/24.
//
// 签到模型

#import <Foundation/Foundation.h>
@class GCSignInTaskItem;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCSignInTaskListModel_MY7 : NSObject

/// 奖励列表
@property (nonatomic, strong) NSArray <GCSignInTaskItem *> * rewards;

/// 已签到天数
@property (nonatomic, assign) int32_t days;
/// 是否已签到
@property (nonatomic, assign) BOOL today;


///自定义字段非接口返回（循环7天的签到对应天数 如8 -》1 ，9-》2）
@property (nonatomic, assign, readonly) int32_t signDays;

@end


/// 签到奖励项
@interface GCSignInTaskItem : NSObject


/// 奖励id
@property (nonatomic, assign) int32_t rewardId;

/// 天数 1开始
@property (nonatomic, assign) int32_t day;

///  奖励图片
@property (nonatomic, copy) NSString * pic;

/// 奖励名称
@property (nonatomic, copy) NSString * name;

/// 数量
@property (nonatomic, assign) int32_t num;

/// 奖励类型 1：金币 2：贵族 3：礼物 4：积分  5 .会员奖励  6.宝箱
@property (nonatomic, assign) int32_t rewardType;

@end

NS_ASSUME_NONNULL_END
