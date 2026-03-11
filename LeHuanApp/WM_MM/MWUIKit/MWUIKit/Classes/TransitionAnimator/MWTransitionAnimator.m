//
//  MWTransitionAnimator.m
//  MWUIKit
//
//  Created by apple on 2022/3/3.
//

#import "MWTransitionAnimator.h"
#import <objc/runtime.h>

@interface MWTransitionAnimator () <UIGestureRecognizerDelegate>

/** 是否手势交互 */
@property (nonatomic, assign) BOOL            isInteractive;

@property (nonatomic, weak) UIViewController          *sourceVc;

@property (nonatomic, weak) UIViewController          *presentedVc;

@property (nonatomic, weak) UIViewController          *fromVc;

@property (nonatomic, weak) UIViewController          *toVc;

/** 推出控制器present的结束frame */
@property (nonatomic, assign) CGRect   fromVcFrame;

/** 快照 */
@property (nonatomic, weak) UIView            *snapView;

/** 背景 */
@property (nonatomic, weak) UIView            *backgroundView;

/** 同时响应手势的scrollView */
@property (nonatomic, weak) UIScrollView      *simultaneouslyPanScrollView;

@end

@implementation MWTransitionAnimator
static CGFloat top = 44.f;
static NSInteger SnapViewTag = 2;
static NSInteger BackgroundViewTag = 3;

- (void)dealloc {
    if (_snapView.superview) {
        [_snapView removeFromSuperview];
        _snapView = nil;
    }
    if (_backgroundView.superview) {
        [_backgroundView removeFromSuperview];
        _backgroundView = nil;
    }
}


#pragma mark -- 构造
- (instancetype)init {
    self = [super init];
    if (self) {
        self.backgroundColor = UIColor.clearColor;
        self.dismissWhenTouchBackground = YES;
        self.duration = UINavigationControllerHideShowBarDuration;
        self.sourceVcTransform = CGAffineTransformMakeScale(1, 1);
        self.presentedVcPresentStartFrame = CGRectMake(0, UIScreen.mainScreen.bounds.size.height, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height - UIApplication.sharedApplication.statusBarFrame.size.height - top);
        self.presentedVcPresentEndFrame = CGRectMake(0, UIApplication.sharedApplication.statusBarFrame.size.height + top, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height - UIApplication.sharedApplication.statusBarFrame.size.height - top);
        self.presentedVcDismissEndFrame = self.presentedVcPresentStartFrame;
    }
    return self;
}


#pragma mark - UIViewControllerAnimatedTransitioning
/// 动画时长
- (NSTimeInterval)transitionDuration:(id<UIViewControllerContextTransitioning>)transitionContext {
    return self.duration;
}

/// 转场过程
- (void)animateTransition:(id<UIViewControllerContextTransitioning>)transitionContext {
    
    // 转场过渡的容器view
    UIView *containerView = [transitionContext containerView];
    containerView.backgroundColor = self.backgroundColor;
    
    // fromVC
    UIViewController *fromVC = [transitionContext viewControllerForKey:UITransitionContextFromViewControllerKey];
    UIView *fromView = fromVC.view;
    
    // toVC
    UIViewController *toVC = [transitionContext viewControllerForKey:UITransitionContextToViewControllerKey];
    UIView *toView = toVC.view;

    if (self.operation == MWTransitionOperationPush || self.operation == MWTransitionOperationPresent) {
        // 加入交互手势
        if (self.interactiveRectEdge & MWTransitionInteractiveOptionsEdgeLeft) {
            UIScreenEdgePanGestureRecognizer *pan = [[UIScreenEdgePanGestureRecognizer alloc] initWithTarget:self action:@selector(panAction:)];
            pan.edges = UIRectEdgeLeft;
            if ([toVC isKindOfClass:[UINavigationController class]]) {
                [[[(UINavigationController *)toVC viewControllers].firstObject view] addGestureRecognizer:pan];
            } else {
                [toView addGestureRecognizer:pan];
            }
        }
        if (self.interactiveRectEdge & MWTransitionInteractiveOptionsDown) {
            UIPanGestureRecognizer *pan = [[UIPanGestureRecognizer alloc] initWithTarget:self action:@selector(panAction:)];
            pan.delegate = self;
            if ([toVC isKindOfClass:[UINavigationController class]]) {
                [[[(UINavigationController *)toVC viewControllers].firstObject view] addGestureRecognizer:pan];
            } else {
                [toView addGestureRecognizer:pan];
            }
        }
        if (self.operation == MWTransitionOperationPush) {
            // push
            self.fromVc = fromVC;
            self.toVc = toVC;
            self.fromVcFrame = fromView.frame;
            [self pushTransition:transitionContext containerView:containerView fromView:fromView toView:toView];
        } else {
            // present
            self.sourceVc = fromVC;
            self.presentedVc = toVC;
            [self presentTransition:transitionContext containerView:containerView fromView:fromView toView:toView];
        }
    } else {
        if (self.operation == MWTransitionOperationPop) {
            [self popTransition:transitionContext containerView:containerView fromView:fromView toView:toView];
        } else {
            [self dismissTransition:transitionContext containerView:containerView fromView:fromView toView:toView];
        }
    }
}


#pragma mark -- UIViewControllerTransitioningDelegate
-(id<UIViewControllerAnimatedTransitioning>)animationControllerForPresentedController:(UIViewController *)presented presentingController:(UIViewController *)presenting sourceController:(UIViewController *)source{
    self.operation = MWTransitionOperationPresent;
    self.sourceVc = source;
    self.presentedVc = presented;
    return self;
}

- (id<UIViewControllerAnimatedTransitioning>)animationControllerForDismissedController:(UIViewController *)dismissed {
    self.operation = MWTransitionOperationDismiss;
    self.presentedVc = dismissed;
    return self;
}

- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForPresentation:(id <UIViewControllerAnimatedTransitioning>)animator {
    return self.percentTransition;
}

- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForDismissal:(id <UIViewControllerAnimatedTransitioning>)animator {
    return self.percentTransition;
}

- (void)startInteractiveTransition:(nonnull id<UIViewControllerContextTransitioning>)transitionContext {
    NSLog(@"-------------------------- 来了 --------------------------");
}


#pragma mark - Present
/// present转场
- (void)presentTransition:(id<UIViewControllerContextTransitioning>)transitionContext containerView:(UIView *)containerView fromView:(UIView *)fromView toView:(UIView *)toView {
    
    UIView *snapView = [fromView snapshotViewAfterScreenUpdates:NO];
    snapView.frame = fromView.frame;
    snapView.tag = SnapViewTag;
    [containerView addSubview:snapView];
    fromView.hidden = YES;
    
    // 背景
    UIView *backgroundView = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    if (self.dismissWhenTouchBackground) {
        [backgroundView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(dismiss)]];
    }
    backgroundView.backgroundColor = self.backgroundColor;
    backgroundView.alpha = 0;
    backgroundView.tag = BackgroundViewTag;
    [containerView addSubview:backgroundView];
    [containerView addSubview:toView];
    toView.frame = self.presentedVcPresentStartFrame;
    
    [UIView animateWithDuration:self.duration animations:^{
        
        if (!CGRectEqualToRect(self.sourceVcPresentEndFrame, CGRectZero)) {
            snapView.frame = self.sourceVcPresentEndFrame;
        }
        snapView.transform = self.sourceVcTransform;
        if (self.sourceVcCornerRadius > 0) {
            snapView.layer.cornerRadius = self.sourceVcCornerRadius;
            snapView.layer.masksToBounds = YES;
        }
        if (self.presentedVcCornerRadius > 0) {
            toView.layer.cornerRadius = self.presentedVcCornerRadius;
            toView.layer.masksToBounds = YES;
        }
        toView.frame   = self.presentedVcPresentEndFrame;
        backgroundView.alpha = 1;
        
    } completion:^(BOOL finished) {

        [transitionContext completeTransition:!transitionContext.transitionWasCancelled];
        if (transitionContext.transitionWasCancelled) {
            [backgroundView removeFromSuperview];
            [snapView removeFromSuperview];
        }
    }];
}


#pragma mark - dismiss
- (void)dismiss {
    if (self.presentedVc) {
        [self.presentedVc dismissViewControllerAnimated:YES completion:nil];
    }
}

/// dismiss转场
- (void)dismissTransition:(id<UIViewControllerContextTransitioning>)transitionContext containerView:(UIView *)containerView fromView:(UIView *)fromView toView:(UIView *)toView {
    
    UIView *snapView = [containerView viewWithTag:SnapViewTag];
    UIView *backgroundView = [containerView viewWithTag:BackgroundViewTag];
    
    [UIView animateWithDuration:self.duration animations:^{
        
        fromView.frame = self.presentedVcDismissEndFrame;
        snapView.frame = toView.frame;
        snapView.transform = CGAffineTransformIdentity;
        backgroundView.alpha = 0;
        if (self.sourceVcCornerRadius > 0) {
            snapView.layer.cornerRadius = 0;
            snapView.layer.masksToBounds = YES;
        }
        
    } completion:^(BOOL finished) {

        [transitionContext completeTransition:!transitionContext.transitionWasCancelled];
        if (!transitionContext.transitionWasCancelled) {
            toView.hidden = NO;
            [backgroundView removeFromSuperview];
            [snapView removeFromSuperview];
        }
    }];
}


#pragma mark - Push
- (void)pushTransition:(id<UIViewControllerContextTransitioning>)transitionContext containerView:(UIView *)containerView fromView:(UIView *)fromView toView:(UIView *)toView {
    
    UIView *snapView;
    if (self.usingSnapView) {
        snapView = [fromView snapshotViewAfterScreenUpdates:NO];
        self.snapView = snapView;
        snapView.frame = fromView.frame;
        snapView.tag = SnapViewTag;
        [containerView addSubview:snapView];
        fromView.hidden = YES;
    }
    
    // 背景
    UIView *backgroundView = [[UIView alloc] initWithFrame:UIScreen.mainScreen.bounds];
    self.backgroundView = backgroundView;
    if (self.dismissWhenTouchBackground) {
        [backgroundView addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(pop)]];
    }
    backgroundView.backgroundColor = self.backgroundColor;
    backgroundView.alpha = 0;
    backgroundView.tag = BackgroundViewTag;
    [containerView addSubview:backgroundView];
    [containerView addSubview:toView];
    toView.frame = self.presentedVcPresentStartFrame;
    
    [UIView animateWithDuration:self.duration animations:^{
        
        if (!CGRectEqualToRect(self.sourceVcPresentEndFrame, CGRectZero)) {
            snapView.frame = self.sourceVcPresentEndFrame;
        }
        snapView.transform = self.sourceVcTransform;
        if (self.sourceVcCornerRadius > 0) {
            snapView.layer.cornerRadius = self.sourceVcCornerRadius;
            snapView.layer.masksToBounds = YES;
        }
        if (self.presentedVcCornerRadius > 0) {
            toView.layer.cornerRadius = self.presentedVcCornerRadius;
            toView.layer.masksToBounds = YES;
        }
        toView.frame   = self.presentedVcPresentEndFrame;
        backgroundView.alpha = 1;
        
    } completion:^(BOOL finished) {

        [transitionContext completeTransition:!transitionContext.transitionWasCancelled];
        [backgroundView.superview insertSubview:fromView aboveSubview:backgroundView];
        if (transitionContext.transitionWasCancelled) {
            [backgroundView removeFromSuperview];
            [snapView removeFromSuperview];
        }
        toView.frame = self.presentedVcPresentEndFrame;
    }];
}


#pragma mark - Pop
- (void)pop {
    [self.fromVc.navigationController popViewControllerAnimated:YES];
}
/// pop转场
- (void)popTransition:(id<UIViewControllerContextTransitioning>)transitionContext containerView:(UIView *)containerView fromView:(UIView *)fromView toView:(UIView *)toView {
    
    UIViewController *toVC = [transitionContext viewControllerForKey:UITransitionContextToViewControllerKey];
    // 如果返回的控制器不是push过来的控制器，需要移除快照和背景
    if (toVC != self.fromVc) {
        if (self.snapView.superview) {
            [self.snapView removeFromSuperview];
            self.snapView = nil;
        }
    }
    UIView *backgroundView = self.backgroundView;
    UIView *snapView = self.snapView;
    [UIView animateWithDuration:self.duration animations:^{
        
        if (toVC == self.fromVc) {
            toView.frame = snapView.frame = self.fromVcFrame;
            snapView.transform = CGAffineTransformIdentity;
            if (self.sourceVcCornerRadius > 0) {
                snapView.layer.cornerRadius = 0;
                snapView.layer.masksToBounds = YES;
            }
        }
        fromView.frame = self.presentedVcDismissEndFrame;
        backgroundView.alpha = 0;
        
    } completion:^(BOOL finished) {

        [transitionContext completeTransition:!transitionContext.transitionWasCancelled];
        if (!transitionContext.transitionWasCancelled) {
            toView.hidden = NO;
            [backgroundView.superview addSubview:toView];
            if (toVC == self.fromVc) {
                toView.frame = self.fromVcFrame;
            } else {
                //            toView.frame = self.presentedVcPresentEndFrame;
            }
            [backgroundView removeFromSuperview];
            self.backgroundView = nil;
            [snapView removeFromSuperview];
            self.snapView = nil;
        } else {
            fromView.frame = self.presentedVcPresentEndFrame;
        }
    }];
}


#pragma mark - 手势交互
- (void)panAction:(UIPanGestureRecognizer *)pan {
    
    CGFloat progress;
    if ([pan isKindOfClass:UIScreenEdgePanGestureRecognizer.class]) {
        // 侧滑返回
        progress = fabs([pan translationInView:UIApplication.sharedApplication.keyWindow].x / UIApplication.sharedApplication.keyWindow.bounds.size.width);
    } else {
        // 下拉返回
        CGFloat y = [pan translationInView:UIApplication.sharedApplication.keyWindow].y;
        if (y < 0) y = 0;
        progress = y / UIApplication.sharedApplication.keyWindow.bounds.size.width;
    }
    if (progress > 1) progress = 1;

    switch (pan.state) {
        case UIGestureRecognizerStateBegan: {
            if (self.simultaneouslyPanScrollView) {
                CGFloat inset = self.simultaneouslyPanScrollView.contentInset.top;
                if (@available(iOS 11.0, *)) {
                    inset += self.simultaneouslyPanScrollView.adjustedContentInset.top;
                }
                self.simultaneouslyPanScrollView.scrollEnabled = NO;
                self.simultaneouslyPanScrollView.contentOffset = CGPointMake(self.simultaneouslyPanScrollView.contentOffset.x, -inset);
                self.simultaneouslyPanScrollView.scrollEnabled = YES;
            }
            self.isInteractive = YES;
            self.percentTransition = [[UIPercentDrivenInteractiveTransition alloc] init];
            if (self.operation == MWTransitionOperationDismiss || self.operation == MWTransitionOperationPresent) {
                [self.presentedVc dismissViewControllerAnimated:YES completion:nil];
            } else {
                [self.toVc.navigationController popViewControllerAnimated:YES];
            }
        }
            break;
            
        case UIGestureRecognizerStateChanged:
            [self.percentTransition updateInteractiveTransition:progress];
            break;
            
        case UIGestureRecognizerStateCancelled:
        case UIGestureRecognizerStateEnded:
            self.simultaneouslyPanScrollView = nil;
            if(progress > 0.5){
                [self.percentTransition finishInteractiveTransition];
            }else{
                [self.percentTransition cancelInteractiveTransition];
            }
            self.percentTransition = nil;
            self.isInteractive = NO;
        default:
            break;
    }
}


#pragma mark - UIGestureRecognizerDelegate
- (BOOL)gestureRecognizerShouldBegin:(UIPanGestureRecognizer *)gestureRecognizer {
    CGPoint velocity = [gestureRecognizer velocityInView:gestureRecognizer.view];
    if (velocity.y < 0) {
        self.simultaneouslyPanScrollView = nil;
        return NO;
    }
    if (velocity.x == 0 || fabs(velocity.y / velocity.x) > 1.4) return YES;
    self.simultaneouslyPanScrollView = nil;
    return NO;
}

- (BOOL)gestureRecognizer:(UIPanGestureRecognizer *)gestureRecognizer shouldRecognizeSimultaneouslyWithGestureRecognizer:(UIPanGestureRecognizer *)otherGestureRecognizer {
    if (![otherGestureRecognizer isKindOfClass:UIPanGestureRecognizer.class]) return NO;
    if (![otherGestureRecognizer.view isKindOfClass:UIScrollView.class]) return NO;
    UIScrollView *scrollView = (UIScrollView *)otherGestureRecognizer.view;
    if (scrollView.contentOffset.y > 0) return NO;
    self.simultaneouslyPanScrollView = scrollView;
    return YES;
}


#pragma mark - 导航控制器转场
- (instancetype)animationNavigationControllerOperation:(UINavigationControllerOperation)operation {
    switch (operation) {
        case UINavigationControllerOperationPush:
            self.operation = MWTransitionOperationPush;
            return self;
        case UINavigationControllerOperationPop:
            self.operation = MWTransitionOperationPop;
            return self;
        default:
            return nil;
    }
}

@end


@implementation UIViewController (MWTransitionAnimator)

static const char *MWTransitionAnimatorKey = "MWTransitionAnimatorKey";

- (void)setTransitionAnimator:(MWTransitionAnimator *)transitionAnimator {
    objc_setAssociatedObject(self, MWTransitionAnimatorKey, transitionAnimator, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (MWTransitionAnimator *)transitionAnimator {
    MWTransitionAnimator *animator = objc_getAssociatedObject(self, MWTransitionAnimatorKey);
//    if (!animator) {
//        animator = MWTransitionAnimator.new;
//        objc_setAssociatedObject(self, MWTransitionAnimatorKey, animator, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
//    }
    return animator;
}

@end
