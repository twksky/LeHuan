//
//  UIView+SDCorner.h
//  GCPublic
//
//  Created by Apple on 2023/3/23.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UIView (SDCorner)

- (void)viewCornerRadius:(float)cornerRadius
             borderColor:(nullable UIColor *)borderColor;

- (void)viewCornerRadius:(float)cornerRadius
               fillColor:(nullable UIColor *)fillColor
             borderColor:(nullable UIColor *)borderColor;

- (void)viewCornerRadius:(float)cornerRadius
             borderColor:(nullable UIColor *)borderColor
               lineWidth:(float)lineWidth;


- (void)viewTopCornerRadius:(float)cornerRadius borderColor:(nullable UIColor *)borderColor;

- (void)viewBottomCornerRadius:(float)cornerRadius borderColor:(nullable UIColor *)borderColor;


/// 设置任意圆角
/// @param rectCorner  方向
/// @param cornerRadius 角度
/// @param borderColor  线条颜色
- (void)viewAnyCorner:(UIRectCorner)rectCorner
               Radius:(float)cornerRadius
          borderColor:(nullable UIColor * )borderColor;

@end

NS_ASSUME_NONNULL_END
