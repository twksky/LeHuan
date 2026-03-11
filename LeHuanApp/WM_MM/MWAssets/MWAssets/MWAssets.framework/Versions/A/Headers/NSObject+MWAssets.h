//
//  NSObject+MWAssets.h
//  MWAssets
//
//  Created by alfie on 2020/12/2.
//

#import <Foundation/Foundation.h>
#import <UIKit/UIKit.h>
#import "NSString+Localizable.h"

@protocol MWAssetsProtocol <NSObject>

@optional;

/// 返回组件的BundleName，如果没有实现，则默认为类名
+ (NSString *)registerBundleNameForAssets;

/// 返回组件是否使用了UseFrameworks，默认为false
+ (BOOL)registerUseFrameworksForAssets;

@end


@interface NSObject (MWAssets) <MWAssetsProtocol>


/**
 *  @brief 获取组件的 NSBundle
 */
+ (NSBundle *)assetsBundle;


/**
 * @brief 获取组件 图片
 */
+ (UIImage *)imageNamed:(NSString *)imageName;

/**
 * @brief 获取组件  字体
 */
+ (UIFont *)fontWithName:(NSString *)fontName size:(CGFloat)fontSize;


/**
 *  @brief 获取组件的 UINib资源
 */
+ (UINib *)nibWithName:(NSString *)nibName;


/**
 * @brief 获取组件Xib UIView，如果xib中有多个View，默认返回数组的第一个
 */
+ (__kindof UIView *)loadXibView:(Class)aClass;


/**
 * @brief 获取组件Xib UIView数组
 */
+ (NSArray <__kindof UIView *> *)loadXibViews:(Class)aClass;


/**
 * @brief 获取组件Xib 控制器
 */
+ (__kindof UIViewController *)loadXibViewController:(Class)aClass;


/**
 * @brief 获取组件 资源路径
 */
+ (NSString *)pathForResource:(NSString *)name;


@end

