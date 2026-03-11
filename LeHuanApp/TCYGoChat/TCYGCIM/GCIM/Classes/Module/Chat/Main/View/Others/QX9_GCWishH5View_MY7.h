//
//  QX9_GCWishH5View_MY7.h
//  GCIM
//
//  Created by Auto on 2024/01/01.
//
//  全屏透明背景的 H5 view 封装类

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCWishH5View_MY7 : UIView

/**
 * 显示全屏透明背景的 H5 页面
 * @param url H5 地址
 * @param superView 父视图（通常是 viewController.view）
 */
+ (void)showWithUrl:(NSString *)url inView:(UIView *)superView;

/**
 * 关闭 H5 页面
 */
- (void)dismiss;

@end

NS_ASSUME_NONNULL_END










