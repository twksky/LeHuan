//
//  GCNavigationController.h
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//
//  导航控制器基类

#import <UIKit/UIKit.h>

@class MWTransitionAnimator;

/// 转场类型
typedef NS_ENUM(NSUInteger, GCTransitionType) {
    GCTransitionTypeDefault,    ///< 默认转场
    GCTransitionTypeHalfScreen, ///< 半屏转场，如：群聊的排行榜页面
};

@interface GCNavigationController : UINavigationController

/** 转场动画 */
@property (nonatomic, strong) MWTransitionAnimator *transitionAnimator;

/// 构造方法
+ (instancetype)navigationWithRootViewController:(UIViewController *)rootVc transitionType:(GCTransitionType)transitionType;

@end



