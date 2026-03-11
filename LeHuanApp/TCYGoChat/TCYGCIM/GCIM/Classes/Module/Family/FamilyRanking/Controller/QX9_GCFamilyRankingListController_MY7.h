//
//  GCFamilyRankingListController.h
//  Pods
//
//  Created by HuanZheng on 2022/3/3.
//

#import "GCBaseTableViewController.h"
/// 家族排行榜类型
typedef NS_ENUM(NSUInteger, GCFamilyRankingType) {
    GCFamilyRankingTypeNone,
    GCFamilyRankingTypeCharm,  //魅力
    GCFamilyRankingTypeWealth, //土豪
    GCFamilyRankingTypeLove,   //恩爱
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRankingListController_MY7 : GCBaseTableViewController
//排行榜类型
@property (nonatomic, assign) GCFamilyRankingType rankType;
//家族id
@property (nonatomic, assign) int64_t familyId;
//跳转
@property (nonatomic, copy) void(^jump2ViewControllerHandler)(UIViewController *ctl);

@end

NS_ASSUME_NONNULL_END
