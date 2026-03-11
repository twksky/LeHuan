//
//  GCRechargeTableViewCell.h
//  GCMine
//
//  Created by HuanZheng on 2022/5/10.
//
// 充值cell

#import <UIKit/UIKit.h>

@class GCRechargeItemModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRechargeTableViewCell_MY7 : UITableViewCell

@property (nonatomic, strong) GCRechargeItemModel *item;
/// 刷新cell
- (void)reloadCellWithModel:(GCRechargeItemModel *)model;

@end

NS_ASSUME_NONNULL_END
