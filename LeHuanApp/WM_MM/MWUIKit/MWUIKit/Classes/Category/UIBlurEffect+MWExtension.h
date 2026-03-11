//
//  UIBlurEffect+Extension.h
//  GCPublic
//
//  Created by xqh on 2022/1/18.
//

#import <UIKit/UIKit.h>


@interface UIBlurEffect (MWExtension)


/**
 获取当前 UIBlurEffect 的 style，前提是该 UIBlurEffect 对象是通过 effectWithStyle: 方式创建的。如果是通过指定 radius 方式创建的，则 mwui_style 会返回一个无意义的值。
 */
@property(nonatomic, assign, readonly) UIBlurEffectStyle mwui_style;

/**
 创建一个指定模糊半径的磨砂效果，注意这种方式创建的磨砂对象的 style 属性是无意义的（可以理解为系统的磨砂有两个维度：style、radius）。
 */
+ (instancetype)mwui_effectWithBlurRadius:(CGFloat)radius;


@end

