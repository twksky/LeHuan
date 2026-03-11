//
//  UIButton+Ext.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/20.
//

#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import "GCDefines_Enum.h"   // 使用 GCPublic 中已有的 GCButtonEdgeInsetsStyle 定义

typedef void (^ActionBlock)(void);

@interface UIButton (Extension)

/**
 *  设置button的titleLabel和imageView的布局样式，及间距
 *
 *  @param style titleLabel和imageView的布局样式
 *  @param space titleLabel和imageView的间距
 */
- (void)layoutButtonWithEdgeInsetsStyle:(GCButtonEdgeInsetsStyle)style
                        imageTitleSpace:(CGFloat)space;

- (void) handleControlEvent:(UIControlEvents)controlEvent withBlock:(ActionBlock)action;

@end

