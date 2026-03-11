//
//  GCFamilyRankingAffectionateCell.h
//  Pods
//
//  Created by HuanZheng on 2022/3/3.
//
// 恩爱榜cell

#import <UIKit/UIKit.h>
#import "QX9_GCFamilyRankingAffectionateCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyRankingAffectionateCell_MY7 : UITableViewCell
//cellitem
@property (nonatomic, strong) QX9_GCFamilyRankingAffectionateCellItem_MY7 *item;

/// 刷新cell
- (void)reloadCellWithItem:(QX9_GCFamilyRankingAffectionateCellItem_MY7 *)item;
@end

NS_ASSUME_NONNULL_END
