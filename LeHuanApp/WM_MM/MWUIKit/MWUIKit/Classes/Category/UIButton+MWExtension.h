//
//  UIButton+MWExtension.h
//  MWUIKit
//
//  Created by apple on 2022/2/2.
//

#import <UIKit/UIKit.h>

@interface UIButton (MWExtension)

- (instancetype)makeBackgroundImage:(UIImage *)image;
- (instancetype)makeSelectedBackgroundImage:(UIImage *)image;
- (instancetype)makeDisableBackgroundImage:(UIImage *)image;
- (instancetype)makeImage:(UIImage *)image;
- (instancetype)makeSelectedImage:(UIImage *)image;
- (instancetype)makeDisableImage:(UIImage *)image;
- (instancetype)makeTitle:(NSString *)title;
- (instancetype)makeSelectedTitle:(NSString *)title;
- (instancetype)makeDisableTitle:(NSString *)title;
- (instancetype)makeTitleColor:(UIColor *)color;
- (instancetype)makeSelectedTitleColor:(UIColor *)color;
- (instancetype)makeDisableTitleColor:(UIColor *)color;
- (instancetype)makeTitleFont:(UIFont *)font;


@end


@interface UIButton (MWEnlargeEdge)

/// 设置可点击范围到按钮边缘的距离
-(void)mwui_setEnlargeEdgeWithLen:(CGFloat)size;

/// 设置可点击范围到按钮上、右、下、左的距离
-(void)mwui_setEnlargeEdge:(UIEdgeInsets)edge;

@end

