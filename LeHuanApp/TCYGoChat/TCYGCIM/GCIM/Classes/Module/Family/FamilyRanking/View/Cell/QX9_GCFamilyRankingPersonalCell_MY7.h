//
//  GCFamilyRankingPersonalCell.h
//  Pods
//
//  Created by HuanZheng on 2022/3/3.
//
// 个人魅力/土豪榜 cell

#import <UIKit/UIKit.h>
#import "QX9_GCFamilyRankingPersonalCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRankingPersonalCell_MY7 : UITableViewCell
//cellitem
@property (nonatomic, strong) QX9_GCFamilyRankingPersonalCellItem_MY7 *item;

/// 刷新
- (void)reloadCellWithItem:(QX9_GCFamilyRankingPersonalCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
