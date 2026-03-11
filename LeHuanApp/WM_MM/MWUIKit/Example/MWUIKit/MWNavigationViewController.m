//
//  MWNavigationViewController.m
//  MWUIKit_Example
//
//  Created by alfie on 2022/3/27.
//  Copyright © 2022 Alfie. All rights reserved.
//

#import "MWNavigationViewController.h"
#import <MWUIKit/MWTransitionAnimator.h>

@interface MWNavigationViewController () <UINavigationControllerDelegate>
@property (nonatomic, strong) MWTransitionAnimator *transitionAnimator;

@end

@implementation MWNavigationViewController

- (instancetype)initWithRootViewController:(UIViewController *)rootViewController {
    if (self = [super initWithRootViewController:rootViewController]) {
        self.transitionAnimator = MWTransitionAnimator.new;
        self.transitionAnimator.interactiveRectEdge = MWTransitionInteractiveOptionsDown | MWTransitionInteractiveOptionsEdgeLeft;
        self.transitionAnimator.presentedVcCornerRadius = 24.f;
        self.transitionAnimator.duration = 1.f;
        CGFloat height = 600;
        self.transitionAnimator.presentedVcPresentEndFrame = CGRectMake(0, UIScreen.mainScreen.bounds.size.height - height, UIScreen.mainScreen.bounds.size.width, height);
//        self.transitioningDelegate = self.transitionAnimator;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.delegate = self;
}


- (nullable id <UIViewControllerInteractiveTransitioning>)navigationController:(UINavigationController *)navigationController
                                   interactionControllerForAnimationController:(id <UIViewControllerAnimatedTransitioning>) animationController API_AVAILABLE(ios(7.0)) {
    MWTransitionAnimator *animator = animationController;
    return animator.percentTransition;
}

- (nullable id <UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)navigationController
                                   animationControllerForOperation:(UINavigationControllerOperation)operation
                                                fromViewController:(UIViewController *)fromVC
                                                           toViewController:(UIViewController *)toVC  API_AVAILABLE(ios(7.0)) {
    UIViewController *vc = operation == UINavigationControllerOperationPush ? toVC : fromVC;
    if ([vc respondsToSelector:@selector(navigationController:animationControllerForOperation:fromViewController:toViewController:)]) {
        return [(<UINavigationControllerDelegate>)vc navigationController:navigationController animationControllerForOperation:operation fromViewController:fromVC toViewController:toVC];
    }
    return nil;
}


@end
