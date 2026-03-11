//
//  GCHomeFilterViewController.h
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//
//  首页筛选 控制器

#import "GCBaseTableViewController.h"

/** 操作类型 */
typedef NS_ENUM(NSUInteger, GCHomeFilterViewControllerType) {
    GCHomeFilterViewControllerTypeNone = 0,// 未曾处理过
    GCHomeFilterViewControllerTypeReset,// 点击重置
    GCHomeFilterViewControllerTypeFinish,// 点击完成
};

@interface QX9_GCHomeFilterViewController_MY7 : GCBaseTableViewController

/** 点击回调 */
@property (nonatomic, copy) void(^didActionHomeFilterVCHandle)(GCHomeFilterViewControllerType opType);

@end




