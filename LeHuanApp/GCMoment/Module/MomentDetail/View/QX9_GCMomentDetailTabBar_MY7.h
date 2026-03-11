//
//  GCMomentDetailTabBar.h
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//
// 动态详情tab 标题

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentDetailTabBar_MY7 : UIView
/// 点击回调
@property (nonatomic, copy) void(^tabSelectHandler)(NSUInteger selectIndex);

/// 设置tab title
- (void)setTitle1:(NSString *)title1 title2:(NSString *)title2;

/// 选择tab
- (void)setSelectIndex:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
