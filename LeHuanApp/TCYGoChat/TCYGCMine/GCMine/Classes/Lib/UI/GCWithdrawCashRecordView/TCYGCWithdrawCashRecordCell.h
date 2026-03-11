//
//  GCWithdrawCashRecordCell.h
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//
// 提现记录cell

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCWithdrawCashRecordCell : UITableViewCell

/// 刷新cell
- (void)reloadCellWithOrderNum:(NSString *)orderNum
                         value:(NSString *)value
                          time:(NSString *)time
                        isLast:(BOOL)isLast;

@end

NS_ASSUME_NONNULL_END
