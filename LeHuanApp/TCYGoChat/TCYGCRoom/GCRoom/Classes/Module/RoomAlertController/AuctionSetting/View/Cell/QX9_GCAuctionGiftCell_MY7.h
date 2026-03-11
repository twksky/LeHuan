//
//  GCAuctionGiftCell.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// 拍卖礼物cell

#import <UIKit/UIKit.h>
#import "QX9_GCAuctionGiftCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionGiftCell_MY7 : UICollectionViewCell
//item
@property (nonatomic, strong) QX9_GCAuctionGiftCellItem_MY7 *item;

/// 刷新
- (void)reloadCellWithItem:(QX9_GCAuctionGiftCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
