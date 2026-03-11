//
//  GCRtcTransitionAnimator.h
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//
//  音视频转场动画

#import <Foundation/Foundation.h>
#import "GCCallFloatView.h"
#import <AFBrowser/AFPlayer.h>
#import "QX9_GCRtcViewModel_MY7.h"

/// 控制器Dismiss的动画样式
typedef NS_ENUM(NSUInteger, GCDismissStyle) {
    GCDismissStyleFloat, ///< 缩小成浮窗
    GCDismissStyleAlpha, ///< 通话结束Dismiss，淡入淡出
};

/// 控制器Dismiss的动画样式
typedef NS_ENUM(NSUInteger, GCPresentStyle) {
    GCPresentStyleDefault, ///< 通话结束Dismiss，淡入淡出
    GCPresentStyleFromFloat, ///< 缩小成浮窗
};


@interface GCRtcTransitionAnimator : NSObject <UIViewControllerAnimatedTransitioning, UIViewControllerTransitioningDelegate, UIViewControllerInteractiveTransitioning>

/** 是否允许手势交互转场 默认YES */
@property (nonatomic, assign) BOOL               interactiveEnable;

/** 是否使用悬浮窗口的转场动画 */
@property (nonatomic, assign) BOOL               isFloatAnimate;

/** 悬浮窗口 */
@property (nonatomic, weak) GCCallFloatView      *floatView;

/** callVc */
@property (nonatomic, weak) UIViewController     *callVc;

/** ViewModel */
@property (nonatomic, weak) QX9_GCRtcViewModel_MY7       *vm;

/// 展示通话页面
- (void)showCallVc:(UIViewController *)callVc completion:(void (^)(void))completion;

/// 通话结束，关闭页面
- (void)destroy:(void (^)(void))completion;

/// 通话->缩小成浮窗
- (void)animateToFloatView:(void (^)(void))completion;

/// 浮窗->放大通话页面
- (void)animateToCallView;

@end



