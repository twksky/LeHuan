//
//  GCLocationListViewController.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/14.
//

#import "GCBaseTableViewController.h"

@class GCLocationModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCLocationListViewController_MY7 : GCBaseTableViewController

/// 选择位置信息回调
@property (nonatomic, copy) void(^didSelectLocationHandler)(GCLocationModel *model);

@end

NS_ASSUME_NONNULL_END
