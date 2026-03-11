//
//  QX9_GCFirstRechargeCell_MY7.h
//  GCPublic
//
//  Created by Apple on 2023/6/27.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class GCRechargeItemModel;

@interface QX9_GCFirstRechargeCell_MY7 : UITableViewCell
@property (nonatomic, strong) GCRechargeItemModel *item;
/// 刷新cell
- (void)reloadCellWithModel:(GCRechargeItemModel *)model;
@end

NS_ASSUME_NONNULL_END
