//
//  GCIncomeAuthViewController.h
//  GCMine
//
//  Created by Yufei on 2022/2/24.
//
// 提现认证页面

#import "GCBaseTableViewController.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIncomeAuthViewController_MY7 : GCBaseTableViewController

/// 去提现
@property (nonatomic, copy) void(^goExchangeBlk)(void);

@end

NS_ASSUME_NONNULL_END
