//
//  GCRtcTransitionAnimator.m
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//

#import "GCRtcTransitionAnimator.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCCallViewController_MY7.h"

@interface GCRtcTransitionAnimator () <QX9_GCCallFloatViewDelegate_MY7>

/** 是否处于手势交互状态 */
@property (nonatomic, assign) BOOL               isInteractive;

/** YES：prensent -- NO：dismiss */
@property (nonatomic, assign) BOOL               isPresenting;

/** presentedVc */
@property (nonatomic, weak) UIViewController     *presentedVc;

/** 百分比控制 */
@property (nonatomic, strong) UIPercentDrivenInteractiveTransition  *percentTransition;

/** 是否处于动画中 */
@property (nonatomic, assign) BOOL               isAnimating;

@end


@implementation GCRtcTransitionAnimator

- (void)dealloc {
    MWLog(@"-------------------------- GCRtcTransitionAnimator 释放 --------------------------");
}

// 动画时间
- (NSTimeInterval)transitionDuration:(id<UIViewControllerContextTransitioning>)transitionContext {
    return 0.4;
}


//自定义动画过程
- (void)animateTransition:(id<UIViewControllerContextTransitioning>)transitionContext {
    
    //转场过渡的容器view
    UIView *containerView = [transitionContext containerView];
//    containerView.backgroundColor = UIColor.whiteColor;
    UIViewController *fromVC = [transitionContext viewControllerForKey:UITransitionContextFromViewControllerKey];
    UIView *fromView = fromVC.view;
    UIViewController *toVC = [transitionContext viewControllerForKey:UITransitionContextToViewControllerKey];
    UIView *toView = toVC.view;

    // present
    if (self.isPresenting) {
        self.presentedVc = toVC;
        
        if (self.isFloatAnimate) {
            self.isFloatAnimate = false;
            UIView *snapView = [fromView snapshotViewAfterScreenUpdates:YES];
            snapView.frame = fromView.bounds;
            [containerView addSubview:snapView];
            [containerView addSubview:toView];
            toView.frame = self.floatView.frame;
            toView.alpha = 0;
            if (self.vm.isAudio) {
                self.floatView.alpha = 0.5;
            } else {
                [containerView addSubview:self.floatView];
            }
            [UIView animateWithDuration:[self transitionDuration:transitionContext] delay:0 usingSpringWithDamping:1 initialSpringVelocity:1 options:0 animations:^{
                toView.frame = CGRectMake(0, 0, Screen_W, Screen_H);
                toView.alpha = 1;
                if (self.vm.isAudio) self.floatView.alpha = 0;
            } completion:^(BOOL finished) {
                if (self.vm.isAudio) {
                    [self.floatView removeFromSuperview];
                } else {
                    [self.keyWindow addSubview:self.floatView];
                }
                [snapView removeFromSuperview];
                [transitionContext completeTransition:![transitionContext transitionWasCancelled]];
            }];
            
        } else {
            [containerView addSubview:toView];
            toView.frame = CGRectMake(0, -Screen_H, Screen_W, Screen_H);
            [UIView animateWithDuration:[self transitionDuration:transitionContext] delay:0 usingSpringWithDamping:1 initialSpringVelocity:1 options:0 animations:^{
                toView.frame = CGRectMake(0, 0, Screen_W, Screen_H);
            } completion:^(BOOL finished) {
                if (!self.vm.isAudio) {
                    [self.keyWindow addSubview:self.floatView];
                }
                [transitionContext completeTransition:![transitionContext transitionWasCancelled]];
            }];
        }
    }
    
    // dismiss
    else {
        if (@available(iOS 13.0, *)) {
            UIView *snapView = [toView snapshotViewAfterScreenUpdates:YES];
            snapView.frame = toView.bounds;
            [containerView addSubview:snapView];
        } else {
            [containerView addSubview:toView];
        }
        [containerView addSubview:fromView];
        [containerView addSubview:self.floatView];

        if (self.isFloatAnimate) {
            self.isFloatAnimate = false;
            [self.keyWindow addSubview:self.floatView];
            [UIView animateWithDuration:0.25 delay:0 options:0 animations:^{
                fromView.frame = self.floatView.frame;
                fromView.alpha = 0.2;
                if (self.vm.isAudio) self.floatView.alpha = 0.8;
            } completion:^(BOOL finished) {
                fromView.alpha = 0;
                if (self.vm.isAudio) self.floatView.alpha = 1;
                [transitionContext completeTransition:![transitionContext transitionWasCancelled]];
            }];
        } else {
            fromView.alpha = 1;
            [UIView animateWithDuration:[self transitionDuration:transitionContext] delay:0 options:(UIViewAnimationOptionCurveLinear) animations:^{
                fromView.alpha = 0;
            } completion:^(BOOL finished) {
                [transitionContext completeTransition:![transitionContext transitionWasCancelled]];
            }];
        }
    }
}


#pragma mark -- UIViewControllerTransitioningDelegate
-(id<UIViewControllerAnimatedTransitioning>)animationControllerForPresentedController:(UIViewController *)presented presentingController:(UIViewController *)presenting sourceController:(UIViewController *)source {
    self.isPresenting = YES;
    self.presentedVc = presented;
    return self;
}

- (id<UIViewControllerAnimatedTransitioning>)animationControllerForDismissedController:(UIViewController *)dismissed {
    self.isPresenting = NO;
    self.presentedVc = dismissed;
    return self;
}

- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForPresentation:(id <UIViewControllerAnimatedTransitioning>)animator {
    return self.percentTransition;
}

- (nullable id <UIViewControllerInteractiveTransitioning>)interactionControllerForDismissal:(id <UIViewControllerAnimatedTransitioning>)animator {
    return self.percentTransition;
}


#pragma mark - 百分比手势的监听方法
- (void)panAction:(UIScreenEdgePanGestureRecognizer *)pan {
    CGFloat progress = fabs([pan translationInView:[UIApplication sharedApplication].keyWindow].x / [UIApplication sharedApplication].keyWindow.bounds.size.width);

    switch (pan.state) {
        case UIGestureRecognizerStateBegan:
            self.isInteractive = YES;
            self.percentTransition = [[UIPercentDrivenInteractiveTransition alloc] init];
            [self.presentedVc dismissViewControllerAnimated:YES completion:nil];
            break;
            
        case UIGestureRecognizerStateChanged:
            [self.percentTransition updateInteractiveTransition:progress/2];
            break;
            
        case UIGestureRecognizerStateCancelled:
        case UIGestureRecognizerStateEnded:
            if(progress > 0.5){
                self.isFloatAnimate = true;
                [self.percentTransition finishInteractiveTransition];
            } else{
                [self.percentTransition cancelInteractiveTransition];
            }
            self.percentTransition = nil;
            self.isInteractive = NO;
        default:
            break;
    }
}


- (void)startInteractiveTransition:(nonnull id<UIViewControllerContextTransitioning>)transitionContext {
}


#pragma mark - Getter
- (UIWindow *)keyWindow {
    return UIApplication.sharedApplication.delegate.window;
}


#pragma mark - 缩小窗口
- (void)animateToFloatView:(void (^)(void))completion {
    self.isFloatAnimate = true;
    self.vm.isFloating = YES;
    self.floatView.hidden = NO;
    [self.keyWindow addSubview:self.floatView];

    [self.callVc dismissViewControllerAnimated:YES completion:completion];
//    [NSNotificationCenter.defaultCenter postNotificationName:@"MORtcWillAnimateToFloatView" object:nil];
//    [UIView animateWithDuration:0.25 animations:^{
//        MOCallWindow.shareWindow.frame = self.floatView.frame;
//        MOCallWindow.shareWindow.alpha = 0;
//        self.floatView.alpha = 1;
//    } completion:nil];
}


#pragma mark - 放大窗口
- (void)animateToCallView {
    UIViewController *currentVc = GoChat.currentVc;
    if (currentVc == self.callVc) return;
    [currentVc.view endEditing:YES]; // 防止页面被键盘遮挡
    self.isFloatAnimate = true;
    self.vm.isFloating = NO;
//    [NSNotificationCenter.defaultCenter postNotificationName:@"MORtcWillAnimateToCallView" object:nil];
//    [[UIDevice currentDevice] setValue:@(UIDeviceOrientationPortrait) forKey:@"orientation"];

    if (!self.vm.isAudio) {
        if (self.vm.status == GCCallStatusCalling) {
            [self.keyWindow addSubview:self.floatView];
            // 通话中，需要恢复正确的状态
//            self.vm.localViewState = self.vm.lastLocalViewState;
        } else if (self.vm.status < GCCallStatusCalling) {
            // 如果通话属于未接通的情况，需要切换本地视图到全屏显示
//            self.vm.localViewState = GCVideoViewStateFullScreen;
        }
        [currentVc presentViewController:self.callVc animated:YES completion:nil];
//        [UIView animateWithDuration:0.25 animations:^{
//            MOCallWindow.shareWindow.frame = CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height);
//            MOCallWindow.shareWindow.alpha = 1;
//        } completion:^(BOOL finished) {
//            if (self.vm.status == MWCallStatusCalling) {
//                [MOCallWindow.shareWindow addSubview:self.floatView];
//            }
//        }];
    } else {
        self.floatView.alpha = 0.5;
        [currentVc presentViewController:self.callVc animated:YES completion:nil];

//        [self.keyWindow addSubview:MOCallWindow.shareWindow];
//        [UIView animateWithDuration:0.25 animations:^{
//            MOCallWindow.shareWindow.frame = CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height);
//    //        self.callWindow.frame = CGRectMake(0, 0, width, height);
//            MOCallWindow.shareWindow.alpha = 1;
//            self.floatView.alpha = 0;
//        } completion:^(BOOL finished) {
//            [self.floatView removeFromSuperview];
//        }];
    }
}


#pragma mark - 隐藏/销毁CallVc
- (void)destroy:(void (^)(void))completion {
////    self.callVc
//    NSLog(@"-------------------------- 进入destroy：%@ --------------------------", self.callVc);
////    MWLogCategory(MOLogCategoryRtc, @"进入destroy：%@", self.callVc);
//    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//
//        if (self.callVc && MOCallWindow.shareWindow.rootViewController && self.callVc != MOCallWindow.shareWindow.rootViewController) {
//            NSLog(@"-------------------------- callVc已经切换了！！！ --------------------------");
////            MWLogCategory(MOLogCategoryRtc, @"callVc已经切换了！！！");
//            return;
//        }
//        if (self.isAnimating) {
//            NSLog(@"-------------------------- 正在动画！！！ --------------------------");
////            MWLogCategory(MOLogCategoryRtc, @"正在动画");
//            return;
//        }
//        self.isAnimating = YES;
//        [UIView animateWithDuration:0.4 animations:^{
//            MOCallWindow.shareWindow.alpha = 0;
//            self.floatView.alpha = 0;
//        } completion:^(BOOL finished) {
////            MWLogCategory(MOLogCategoryRtc, @"销毁CallVc：%@\n%@", self.callVc, MOCallWindow.shareWindow.rootViewController);
//            MOCallWindow.shareWindow.rootViewController = nil;
//            [MOCallWindow.shareWindow removeFromSuperview];
//            MOCallWindow.shareWindow.hidden = YES;
//            [self.floatView removeFromSuperview];
//            self.isAnimating = NO;
//            completion();
//        }];
//        if (AVAudioSession.sharedInstance.otherAudioPlaying && [MORouter.currentVc isKindOfClass:NSClassFromString(@"AFBrowserViewController")]) {
//            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:nil];
//            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayback error:nil];
//            [AVAudioSession.sharedInstance setActive:YES error:nil];
//        } else {
//            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayback withOptions:AVAudioSessionCategoryOptionMixWithOthers error:nil];
//            [AVAudioSession.sharedInstance setActive:YES error:nil];
//        }
//        [AFPlayer resumeAllPlayer];
//        [[NSNotificationCenter defaultCenter] postNotificationName:@"MORtcEngineEndCall" object:nil];
//    });
}


#pragma mark - 显示CallVc
- (void)showCallVc:(UIViewController *)callVc completion:(void (^)(void))completion {

//    if (self.isAnimating) {
////        MWLogCategory(MOLogCategoryRtc, @"正在动画，延迟进入ShowCallVc");
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//            [self showCallVc:callVc completion:completion];
//        });
//        return;
//    }
////    MWLogCategory(MOLogCategoryRtc, @"进入ShowCallVc:%@", callVc);
//    self.callVc  = callVc;
//    if (MOCallWindow.shareWindow.rootViewController && MOCallWindow.shareWindow.rootViewController != callVc) {
//        MOCallWindow.shareWindow.rootViewController = nil;
//    }
//    MOCallWindow.shareWindow.rootViewController = callVc;
//    MOCallWindow.shareWindow.alpha = 1;
//    MOCallWindow.shareWindow.hidden = NO;
//    MOCallWindow.shareWindow.frame = CGRectMake(0, -UIScreen.mainScreen.bounds.size.height, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height);
//    [self.keyWindow addSubview:MOCallWindow.shareWindow];
//    self.isAnimating = YES;
//    [UIView animateWithDuration:0.4 animations:^{
//        MOCallWindow.shareWindow.frame = CGRectMake(0, 0, UIScreen.mainScreen.bounds.size.width, UIScreen.mainScreen.bounds.size.height);
//    } completion:^(BOOL finished) {
//        if (completion) {
//            completion();
//        }
//        self.isAnimating = NO;
////        MWLogCategory(MOLogCategoryRtc, @"显示完成");
//    }];
}



@end
