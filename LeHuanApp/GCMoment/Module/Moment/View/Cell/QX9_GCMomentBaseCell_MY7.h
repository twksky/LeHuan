//
//  GCMomentBaseCell.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态-列表-基础cell

#import <UIKit/UIKit.h>
#import "GCMomentBaseCellItem.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentBaseCell_MY7 : UITableViewCell
//cellItem
@property (nonatomic, strong) GCMomentBaseCellItem *item;
//子类布局此处
@property (nonatomic, strong) UIView *bodyView;

@property (nonatomic, strong) UIView *cornerView;

- (UIView *)getTopLikeView;

/// 通过item加载cell
- (void)reloadWithItem:(GCMomentBaseCellItem *)item;

@end

NS_ASSUME_NONNULL_END
