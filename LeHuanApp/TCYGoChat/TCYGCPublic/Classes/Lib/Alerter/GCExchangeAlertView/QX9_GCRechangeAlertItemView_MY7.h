//
//  GCRechangeAlertItemView.h
//  GCPublic
//
//  Created by Yufei on 2022/2/28.
//
// 充值项view

#import <UIKit/UIKit.h>
#import "GCRechargeModel.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRechangeAlertItemView_MY7 : UIButton

/// 设置数据
/// @param item 数据
- (void)setItemData:(GCRechargeItemModel *)item;

/// 选中
/// @param selected 选中
- (void)setSelected:(BOOL)selected;

@end

NS_ASSUME_NONNULL_END
