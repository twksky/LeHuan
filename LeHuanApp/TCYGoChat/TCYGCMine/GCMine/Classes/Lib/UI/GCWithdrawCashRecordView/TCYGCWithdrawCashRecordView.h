//
//  GCWithdrawCashRecordView.h
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//
// 提现记录view

#import <UIKit/UIKit.h>
#import "TCYGCWithdrawCashRecordViewModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCWithdrawCashRecordView : UIView
//viewModel
@property (nonatomic, strong) GCWithdrawCashRecordViewModel *viewModel;
@end

NS_ASSUME_NONNULL_END
