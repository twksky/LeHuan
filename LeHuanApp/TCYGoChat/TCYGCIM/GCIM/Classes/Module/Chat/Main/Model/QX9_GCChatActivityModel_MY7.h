//
//  GCChatActivityModel.h
//  GCIM
//
//  Created by HuanZheng on 2022/3/30.
//
// 活动模型

#import <Foundation/Foundation.h>
#import "GCDefines_Enum.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCChatActivityModel_MY7 : NSObject
//id
@property (nonatomic, assign) int64_t aId;
//跳转类型
@property (nonatomic, assign) GCActivityJumpType jumpType;
//跳转地址
@property (nonatomic, copy) NSString *jumpUrl;
//活动id
@property (nonatomic, assign) int64_t activityId;
//活动图
@property (nonatomic, copy) NSString *pic;
//活动icon (chatbar显示使用)
@property (nonatomic, copy) NSString *icon;
//活动开始时间
@property (nonatomic, assign) int64_t startTime;
//活动结束时间
@property (nonatomic, assign) int64_t endTime;
//排序
@property (nonatomic, assign) int32_t rank;
//要求的家族等级
@property (nonatomic, assign) int32_t requiredFamilyLevel;
//活动名
@property (nonatomic, copy) NSString *activityName;

@end

@interface GCChatActivityListModel : NSObject

/** 记录是否成功获取到数据 */
@property (nonatomic, assign) BOOL            isUpdateSuccess;

//活动列表
@property (nonatomic, copy) NSArray<QX9_GCChatActivityModel_MY7 *> *items;

/// 获取某个jumpType类型的活动表
- (NSArray *)getActivityListWithJumpType:(GCActivityJumpType)jumpType;
@end

@interface GCChatFamilyPrestigeModel : NSObject
//威望等级
@property (nonatomic, assign) int32_t level;
@end

NS_ASSUME_NONNULL_END
