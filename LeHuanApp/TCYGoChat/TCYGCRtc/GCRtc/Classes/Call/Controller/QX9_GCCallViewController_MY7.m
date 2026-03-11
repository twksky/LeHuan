//
//  GCCallViewController.m
//  GCRtc
//
//  Created by alfie on 2022/2/1.
//

#import "QX9_GCCallViewController_MY7.h"
#import "QX9_GCRtcViewModel_MY7.h"
#import "GCCallFloatView.h"
#import "GCRtcTransitionAnimator.h"

@interface QX9_GCCallViewController_MY7 () <QX9_GCCallViewDelegate_MY7, QX9_GCCallFloatViewDelegate_MY7>

/** 视图模型 */
@property (nonatomic, strong) QX9_GCRtcViewModel_MY7    *vm;

/** 代理 */
@property (nonatomic, weak) id <QX9_GCCallViewDelegate_MY7, QX9_GCCallFloatViewDelegate_MY7> delegate;

/** 转场动画代理 */
@property (nonatomic, strong) GCRtcTransitionAnimator *transitionAnimator;

@end


@implementation QX9_GCCallViewController_MY7
#pragma mark - 生命周期
+ (instancetype)callWithViewModel:(QX9_GCRtcViewModel_MY7 *)viewModel delegate:(id <QX9_GCCallViewDelegate_MY7, QX9_GCCallFloatViewDelegate_MY7>)delegate {
 
    GCRtcTransitionAnimator *animator = GCRtcTransitionAnimator.new;
    animator.vm = viewModel;
    QX9_GCCallViewController_MY7 *callVc = QX9_GCCallViewController_MY7.new;
    callVc.vm = viewModel;
    callVc.transitionAnimator = animator;
    callVc.transitioningDelegate = animator;
    callVc.delegate = delegate;
    animator.callVc = callVc;
//    MWLogCategory(MOLogCategoryRtc, @"构造CallVc:%@\n%@", callVc, callVc.transitionAnimator);
    return callVc;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    UIApplication.sharedApplication.idleTimerDisabled = YES;
    [self configSubViews];
//    if ([self.delegate respondsToSelector:@selector(callViewControllerDidLoad:)]) {
//        [self.delegate callViewControllerDidLoad:self];
//    }
}

- (void)dealloc {
    
    UIApplication.sharedApplication.idleTimerDisabled = NO;
}


#pragma mark - 配置UI
- (void)configSubViews {
    
    self.view.clipsToBounds = YES;
    
    self.callView = GCCallView.new;
    self.callView.delegate = self.delegate;
    [self.callView attachViewModel:self.vm];
    self.callView.floatView.delegate = self.delegate;
    self.transitionAnimator.floatView = self.callView.floatView;
    [self.view addSubview:self.callView];
}


#pragma mark - 转场
/// present
- (void)present:(GCPresentStyle)presentStyle completion:(void (^)(void))completion {
    switch (presentStyle) {
        case GCPresentStyleDefault: {
            UIViewController *currentVc = GoChat.currentVc;
            while (currentVc.parentViewController) {
                currentVc = currentVc.parentViewController;
            }
            while (currentVc.presentingViewController && currentVc.isBeingDismissed) {
                currentVc = currentVc.presentingViewController;
            }
            [currentVc presentViewController:self animated:YES completion:completion];
        }
            break;
            
        case GCPresentStyleFromFloat: {
            [self.transitionAnimator animateToCallView];
        }
            break;
            
        default:
            break;
    }
//    if (presentStyle == GCPresentStyleFromFloat) {
//        self.transitionAnimator.isFloatAnimate = YES;
//    }
//    [GoChat.currentVc presentViewController:self animated:YES completion:completion];
//    self.transitionAnimator.isFloatAnimate = NO;
}


/// dismiss
- (void)dismiss:(GCDismissStyle)dismissStyle completion:(void (^)(void))completion {
    switch (dismissStyle) {
        case GCDismissStyleFloat: {
            [self.transitionAnimator animateToFloatView:completion];
        }
            break;
            
        case GCDismissStyleAlpha: {
            
            UIView *floatView = self.callView.floatView;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            
                    [UIView animateWithDuration:0.4 animations:^{
            
                        floatView.alpha = 0;
                    } completion:^(BOOL finished) {
                        if (floatView.superview) {
                            [floatView removeFromSuperview];
                        }
//                        self.isAnimating = NO;
//                        completion();
                    }];
//                    if (AVAudioSession.sharedInstance.otherAudioPlaying && [MORouter.currentVc isKindOfClass:NSClassFromString(@"AFBrowserViewController")]) {
//                        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:nil];
//                        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayback error:nil];
//                        [AVAudioSession.sharedInstance setActive:YES error:nil];
//                    } else {
//                        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayback withOptions:AVAudioSessionCategoryOptionMixWithOthers error:nil];
//                        [AVAudioSession.sharedInstance setActive:YES error:nil];
//                    }
//                    [AFPlayer resumeAllPlayer];
//                    [[NSNotificationCenter defaultCenter] postNotificationName:@"MORtcEngineEndCall" object:nil];
                });
            [self dismissViewControllerAnimated:YES completion:completion];
        }
            break;
            
        default:
            break;
    }
}


@end


