//
//  UIView+MWAlerter.h
//  MWAlerter
//
//  Created by alfie on 2022/4/14.
//
//  视图等级

#import <UIKit/UIKit.h>

@interface UIView (MWAlerter)

/*!
 * @property
 * @brief 视图等级
 *
 * @discussion
 * 视图等级越高，在同一个父视图下展示越靠前
 * 前提是开发者使用 addSubview: 方法来添加子视图
 * 如果使用的是其他方法（如insetSubview:atIndex:）则无法保证视图等级的正确
 */
@property (nonatomic, assign) NSUInteger  viewLevel;

@end


