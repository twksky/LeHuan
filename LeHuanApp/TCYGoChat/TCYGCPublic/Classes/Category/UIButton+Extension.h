//
//  UIButton+Extension.h
//  GCPublic
//
//  Created by yufei on 2022/1/14.
//


#import <UIKit/UIKit.h>
#import <objc/runtime.h>

// 定义一个枚举（包含了四种类型的button）
typedef NS_ENUM(NSUInteger, GCButtonEdgeInsetsStyle) {
    GCButtonEdgeInsetsStyleTop, // image在上，label在下
    GCButtonEdgeInsetsStyleLeft, // image在左，label在右
    GCButtonEdgeInsetsStyleBottom, // image在下，label在上
    GCButtonEdgeInsetsStyleRight // image在右，label在左
};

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
