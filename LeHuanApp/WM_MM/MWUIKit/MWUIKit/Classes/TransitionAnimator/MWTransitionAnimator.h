//
//  MWTransitionAnimator.h
//  MWUIKit
//
//  Created by apple on 2022/3/3.
//

#import <Foundation/Foundation.h>

/// 转场操作
typedef NS_ENUM(NSUInteger, MWTransitionOperation) {
    MWTransitionOperationNone,
    MWTransitionOperationPush,
    MWTransitionOperationPop,
    MWTransitionOperationPresent,
    MWTransitionOperationDismiss,
};

// 手势转场的交互方向
typedef NS_OPTIONS(NSUInteger, MWTransitionInteractiveOptions) {
    MWTransitionInteractiveOptionsNone     = 0, ///< 无交互
    MWTransitionInteractiveOptionsEdgeLeft = 1 << 0, ///< 左侧侧滑返回
    MWTransitionInteractiveOptionsDown     = 1 << 1, ///< 下拉返回
};

@interface MWTransitionAnimator : NSObject <UIViewControllerAnimatedTransitioning, UIViewControllerTransitioningDelegate, UIViewControllerInteractiveTransitioning>

/** 是否使用自定义转场 */
@property (nonatomic, assign) BOOL       enable;

/** 是否使用截屏转场，默认NO */
@property (nonatomic, assign) BOOL       usingSnapView;

/** 背景颜色，默认没有背景 */
@property (nonatomic, strong) UIColor    *backgroundColor;
 
/** 时间 */
@property (nonatomic, assign) CGFloat    duration;

/** 手势交互方向，默认无交互（UIRectEdgeNone），目前仅支持侧滑返回和下拉返回 */
@property (nonatomic, assign) MWTransitionInteractiveOptions interactiveRectEdge;

/** 源控制器present的缩放比 */
@property (nonatomic, assign) CGAffineTransform  sourceVcTransform;

/** 源控制器的圆角，默认0 */
@property (nonatomic, assign) CGFloat sourceVcCornerRadius;

/** 源控制器present的结束frame */
@property (nonatomic, assign) CGRect  sourceVcPresentEndFrame;

/** 推出控制器present的起始frame */
@property (nonatomic, assign) CGRect  presentedVcPresentStartFrame;

/** 推出控制器present的结束frame */
@property (nonatomic, assign) CGRect  presentedVcPresentEndFrame;

/** 推出控制器dismiss的结束frame */
@property (nonatomic, assign) CGRect  presentedVcDismissEndFrame;

/** 推出控制器的圆角，默认0 */
@property (nonatomic, assign) CGFloat presentedVcCornerRadius;

/** 点击背景是否dismiss，默认YES */
@property (nonatomic, assign) BOOL    dismissWhenTouchBackground;

/** 转场操作 */
@property (nonatomic, assign) MWTransitionOperation   operation;

/** 交互控制 */
@property (nonatomic, strong) UIPercentDrivenInteractiveTransition  *percentTransition;

/// 导航控制器转场
- (instancetype)animationNavigationControllerOperation:(UINavigationControllerOperation)operation;

@end



@interface UIViewController (MWTransitionAnimator)

/** 转场动画 */
@property (nonatomic, strong) MWTransitionAnimator *transitionAnimator;

@end
