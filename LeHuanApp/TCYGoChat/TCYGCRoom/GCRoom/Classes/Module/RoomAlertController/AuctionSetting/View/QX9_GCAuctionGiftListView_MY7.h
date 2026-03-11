//
//  GCAuctionGiftListView.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// 拍卖出价礼物列表

#import <UIKit/UIKit.h>
#import "QX9_GCAuctionGiftCellItem_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionGiftListView_MY7 : UIView
//数据源
@property (nonatomic, strong) NSMutableArray<QX9_GCAuctionGiftCellItem_MY7 *> *dataSource;
/// 刷新数据
- (void)reloadWithDataSource:(NSMutableArray<QX9_GCAuctionGiftCellItem_MY7 *> *)dataSource;
@end

NS_ASSUME_NONNULL_END
