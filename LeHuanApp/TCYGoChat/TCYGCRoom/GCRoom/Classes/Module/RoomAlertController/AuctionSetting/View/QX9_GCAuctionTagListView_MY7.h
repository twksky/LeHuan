//
//  GCAuctionTagListView.h
//  Pods
//
//  Created by HuanZheng on 2022/6/17.
//
// 拍卖物品、期限选择View

#import <UIKit/UIKit.h>
#import "QX9_GCAuctionTagCellItem_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAuctionTagListView_MY7 : UIView
//数据源
@property (nonatomic, strong) NSMutableArray<QX9_GCAuctionTagCellItem_MY7 *> *dataSource;
/// 刷新数据
- (void)reloadWithDataSource:(NSMutableArray<QX9_GCAuctionTagCellItem_MY7 *> *)dataSource;

/// 刷新
- (void)reload;

@end

NS_ASSUME_NONNULL_END
