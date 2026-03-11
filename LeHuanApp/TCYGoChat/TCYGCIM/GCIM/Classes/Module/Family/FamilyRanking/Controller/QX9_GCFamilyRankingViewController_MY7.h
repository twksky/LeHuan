//
//  GCFamilyRankingViewController.h
//  GCIM
//
//  Created by HuanZheng on 2022/3/3.
//
// 家族排行榜

#import "GCBaseViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRankingViewController_MY7 : GCBaseViewController
//家族id
@property (nonatomic, assign) int64_t familyId;
//跳转
@property (nonatomic, copy) void(^jump2ViewControllerHandler)(UIViewController *ctl);

@end

NS_ASSUME_NONNULL_END
