//
//  GCNavigationController.m
//  GCPublic
//
//  Created by alfie on 2022/1/12.
//

#import "GCNavigationController.h"
#import "GCDefines_UI.h"
#import <GCPublic/GCPublic.h>
#import <MWUIKit/MWTransitionAnimator.h>

@interface GCNavigationController () <UIGestureRecognizerDelegate,UINavigationControllerDelegate>

/** 记录push */
@property (nonatomic, assign) BOOL  isPushing;

/** 记录上次push的控制器 */
@property (nonatomic, weak) UIViewController   *pushVc;

@end

@implementation GCNavigationController


#pragma mark - 生命周期
/// 构造方法
+ (instancetype)navigationWithRootViewController:(UIViewController *)rootVc transitionType:(GCTransitionType)transitionType {
    GCNavigationController *navi = [[self alloc] initWithRootViewController:rootVc];
    switch (transitionType) {
            // 半屏转场
        case GCTransitionTypeHalfScreen: {
            navi.transitionAnimator = MWTransitionAnimator.new;
            navi.transitionAnimator.interactiveRectEdge = MWTransitionInteractiveOptionsDown;
            navi.transitionAnimator.presentedVcCornerRadius = 16.f;
            CGFloat height = (Screen_H - StatusBar_H) / 2.0;
            navi.transitionAnimator.presentedVcPresentEndFrame = CGRectMake(0, Screen_H - height, Screen_W, height);
            navi.transitioningDelegate = navi.transitionAnimator;
        }
            break;
            
        default:
            break;
    }
    return navi;
}


- (void)viewDidLoad {
    [super viewDidLoad];
    [self initMWNavigation];
    self.navigationBar.translucent = YES;
    self.navigationBar.tintColor = GCColor_Text1;
    self.navigationBar.barTintColor = UIColor.whiteColor;
    [self.navigationBar setTitleTextAttributes:@{NSForegroundColorAttributeName : GCColor_Text1, NSFontAttributeName : GCFont_Semibold(18)}];
    [self.navigationBar setBackgroundImage:UIImage.new forBarMetrics:(UIBarMetricsDefault)];
    [self.navigationBar setShadowImage:UIImage.new];
    self.modalPresentationStyle = UIModalPresentationFullScreen;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    return [super gestureRecognizerShouldBegin:gestureRecognizer];
}

- (void)pushViewController:(GCBaseViewController *)viewController animated:(BOOL)animated {
    if (self.isPushing == YES && self.childViewControllers.count > 1) return;
    self.pushVc = viewController;
    self.isPushing = YES;
    // 在一些特殊的跳转处理中，可能不走didShowViewController，导致isPushing无法还源
    // 为了避免这种情况发生，进行延迟检查
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(UINavigationControllerHideShowBarDuration * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        if (self.isPushing && self.pushVc == viewController) {
            self.isPushing = NO;
        }
    });
    if (self.childViewControllers.count > 0) {
        viewController.hidesBottomBarWhenPushed = YES;
        viewController.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(popViewControllerAnimated:)];
    }
    [super pushViewController:viewController animated:animated];
}


#pragma mark - UINavigationControllerDelegate
- (void)navigationController:(UINavigationController *)navigationController didShowViewController:(UIViewController *)viewController animated:(BOOL)animated {
    self.isPushing = NO;
    [super navigationController:navigationController didShowViewController:viewController animated:animated];
}

- (nullable id <UIViewControllerInteractiveTransitioning>)navigationController:(UINavigationController *)navigationController
                                   interactionControllerForAnimationController:(id <UIViewControllerAnimatedTransitioning>) animationController API_AVAILABLE(ios(7.0)) {
    MWTransitionAnimator *animator = (MWTransitionAnimator *)animationController;
    if ([animator isKindOfClass:MWTransitionAnimator.class]) {
        return animator.percentTransition;
    }
    return nil;
}

- (nullable id <UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)navigationController
                                   animationControllerForOperation:(UINavigationControllerOperation)operation
                                                fromViewController:(UIViewController *)fromVC
                                                           toViewController:(UIViewController *)toVC  API_AVAILABLE(ios(7.0)) {
    UIViewController *vc = operation == UINavigationControllerOperationPush ? toVC : fromVC;
    return [vc.transitionAnimator animationNavigationControllerOperation:operation];
}


#pragma mark -- 旋转控制
- (BOOL)shouldAutorotate {
    return self.viewControllers.lastObject.shouldAutorotate;
}

- (UIInterfaceOrientationMask)supportedInterfaceOrientations {
    return self.viewControllers.lastObject.supportedInterfaceOrientations;
}

- (UIInterfaceOrientation)preferredInterfaceOrientationForPresentation {
    return self.viewControllers.lastObject.preferredInterfaceOrientationForPresentation;
}


@end
