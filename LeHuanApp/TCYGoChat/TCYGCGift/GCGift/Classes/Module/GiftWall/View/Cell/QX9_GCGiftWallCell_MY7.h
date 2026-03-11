//
//  GCGiftWallCell.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/22.
//

#import <UIKit/UIKit.h>
#import "QX9_GCGiftWallCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftWallCell_MY7 : UICollectionViewCell
//cellItem
@property (nonatomic, strong) QX9_GCGiftWallCellItem_MY7 *item;

/// 通过item刷新cell
- (void)reloadWithItem:(QX9_GCGiftWallCellItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
