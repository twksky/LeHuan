//
//  GCAuctionTagCell.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// 拍卖物品cell

#import <UIKit/UIKit.h>
#import "QX9_GCAuctionTagCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionTagCell_MY7 : UICollectionViewCell
//item
@property (nonatomic, strong) QX9_GCAuctionTagCellItem_MY7 *item;

/// 刷新cell
- (void)reloadCellWithItem:(QX9_GCAuctionTagCellItem_MY7 *)item;
@end

NS_ASSUME_NONNULL_END
