//
//  UIView+SDCorner.m
//  GCPublic
//
//  Created by Apple on 2023/3/23.
//

#import "UIView+SDCorner.h"

@implementation UIView (SDCorner)


- (void)viewCornerRadius:(float)cornerRadius borderColor:(UIColor *)borderColor
{
    CGRect frame = [self bounds];
    if (CGRectGetWidth(frame) <= 0.000001) {
        return;
    }
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame
                                                    cornerRadius:cornerRadius];
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    maskLayer.path = path.CGPath;
    maskLayer.fillColor = [[UIColor whiteColor] CGColor];
    if (borderColor) {
        maskLayer.lineWidth = 0.5;
        maskLayer.borderColor = [borderColor CGColor];
    }

    self.layer.mask = maskLayer;
}


- (void)viewCornerRadius:(float)cornerRadius
               fillColor:(UIColor *)fillColor
             borderColor:(UIColor *)borderColor
{
    CGRect frame = [self bounds];
    if (CGRectGetWidth(frame) < 0.5) {
        frame.size.height = cornerRadius;
    }
    
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame
                                                    cornerRadius:cornerRadius];
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    maskLayer.path = path.CGPath;
    maskLayer.fillColor = [fillColor CGColor];
    if (borderColor) {
        maskLayer.lineWidth = 0.5;
        maskLayer.borderColor = [borderColor CGColor];
    }
    
    self.layer.mask = maskLayer;
}


- (void)viewCornerRadius:(float)cornerRadius borderColor:(UIColor *)borderColor lineWidth:(float)lineWidth
{
    CGRect frame = [self bounds];
    if (CGRectGetWidth(frame) <= 1) {
        return;
    }

    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame
                                                    cornerRadius:cornerRadius];
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    maskLayer.path = path.CGPath;
    maskLayer.fillColor = [[UIColor whiteColor] CGColor];
    if (borderColor) {
        maskLayer.lineWidth = 0.5;
        maskLayer.borderColor = [borderColor CGColor];
    }

    self.layer.mask = maskLayer;
}


/**
 设置View的顶部圆角
 
 @param cornerRadius 角度
 @param borderColor 线条颜色
 */
- (void)viewTopCornerRadius:(float)cornerRadius borderColor:(UIColor *)borderColor
{
    CGRect frame = [self bounds];
    if (CGRectGetWidth(frame) <= 1) {
        return;
    }
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame
                                               byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight
                                                     cornerRadii:CGSizeMake(cornerRadius, cornerRadius)];
    
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    maskLayer.path = path.CGPath;
    maskLayer.fillColor = [[UIColor whiteColor] CGColor];
    if (borderColor) {
        maskLayer.lineWidth = 0.5;
        maskLayer.borderColor = [borderColor CGColor];
    }
    
    self.layer.mask = maskLayer;
}

/**
 设置View的底部圆角
 
 @param cornerRadius 角度
 @param borderColor 线条颜色
 */
- (void)viewBottomCornerRadius:(float)cornerRadius borderColor:(UIColor *)borderColor
{
    CGRect frame = [self bounds];
    if (CGRectGetWidth(frame) <= 1) {
        return;
    }
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame
                                               byRoundingCorners:UIRectCornerBottomLeft | UIRectCornerBottomRight
                                                     cornerRadii:CGSizeMake(cornerRadius, cornerRadius)];
    
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    maskLayer.path = path.CGPath;
    maskLayer.fillColor = [[UIColor whiteColor] CGColor];
    if (borderColor) {
        maskLayer.lineWidth = 0.5;
        maskLayer.borderColor = [borderColor CGColor];
    }
    
    self.layer.mask = maskLayer;
}




/// 设置任意圆角
/// @param rectCorner  方向
/// @param cornerRadius 角度
/// @param borderColor  线条颜色
- (void)viewAnyCorner:(UIRectCorner)rectCorner
               Radius:(float)cornerRadius
          borderColor:(UIColor *)borderColor
{
    CGRect frame = [self bounds];
    if (CGRectGetWidth(frame) <= 1) {
        return;
    }
    UIBezierPath *path = [UIBezierPath bezierPathWithRoundedRect:frame
                                               byRoundingCorners:rectCorner
                                                     cornerRadii:CGSizeMake(cornerRadius, cornerRadius)];
    
    CAShapeLayer *maskLayer = [CAShapeLayer layer];
    maskLayer.path = path.CGPath;
    maskLayer.fillColor = [[UIColor whiteColor] CGColor];
    if (borderColor) {
        maskLayer.lineWidth = 0.5;
        maskLayer.borderColor = [borderColor CGColor];
    }
    
    self.layer.mask = maskLayer;
}

@end
