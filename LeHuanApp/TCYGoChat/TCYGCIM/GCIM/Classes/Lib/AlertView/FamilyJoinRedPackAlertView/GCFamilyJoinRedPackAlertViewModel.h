//
//  GCFamilyJoinRedPackAlertViewModel.h
//  GCIM
//
//  Created by HuanZheng on 2022/5/10.
//

#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface GCFamilyJoinRedPackAlertViewModel : NSObject
//家族id
@property (nonatomic, assign) int64_t familyId;
//家族头像
@property (nonatomic, copy) NSString *familyIcon;
//家族名称
@property (nonatomic, copy) NSString *familyName;
//红包口号
@property (nonatomic, copy) NSString *familySlogan;
//已经领取红包加入人数
@property (nonatomic, assign) int64_t joinNum;
//关闭回调
@property (nonatomic, copy) void(^closeHandler)(void);
//点击加入回调
@property (nonatomic, copy) void(^joinHandler)(BOOL canGetRedPackAfterJoin, NSString *_Nullable error);

/// 获取标题文案
- (NSString *)getTitle;

/// 获取已加入文案
- (NSString *)getJoinStr;

/// 校验红包信息
- (void)checkRedPackValid;

@end

NS_ASSUME_NONNULL_END
