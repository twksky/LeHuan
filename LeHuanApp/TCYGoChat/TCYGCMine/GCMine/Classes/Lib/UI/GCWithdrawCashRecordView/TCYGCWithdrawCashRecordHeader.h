//
//  GCWithdrawCashRecordHeader.h
//  GCMine
//
//  Created by HuanZheng on 2022/6/10.
//
// 提现记录section头部

#import <UIKit/UIKit.h>

/// section header 类型
typedef NS_ENUM(NSUInteger, GCWithdrawCashHeaderType) {
    GCWithdrawCashHeaderTypeSuccess, //提现成功
    GCWithdrawCashHeaderTypeFail,    //提现失败
};

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCWithdrawCashRecordHeader : UITableViewHeaderFooterView
/// 刷新cell
- (void)reloadWithType:(GCWithdrawCashHeaderType)type;

@end

NS_ASSUME_NONNULL_END
