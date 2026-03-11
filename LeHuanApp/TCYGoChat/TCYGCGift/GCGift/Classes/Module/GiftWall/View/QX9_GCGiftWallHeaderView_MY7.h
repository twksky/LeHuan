//
//  GCGiftWallHeaderView.h
//  GCGift
//
//  Created by HuanZheng on 2022/1/22.
//

#import <UIKit/UIKit.h>
#import "QX9_GCGiftWallHeaderItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGiftWallHeaderView_MY7 : UICollectionReusableView
//viewModel
@property (nonatomic, strong) QX9_GCGiftWallHeaderItem_MY7 *item;
/// 刷新数据
- (void)reloadWithItem:(QX9_GCGiftWallHeaderItem_MY7 *)item;

@end

NS_ASSUME_NONNULL_END
