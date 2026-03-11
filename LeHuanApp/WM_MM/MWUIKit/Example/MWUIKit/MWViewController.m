//
//  MWViewController.m
//  MWUIKit
//
//  Created by Alfie on 01/05/2022.
//  Copyright (c) 2022 Alfie. All rights reserved.
//

#import "MWViewController.h"
#import "MWTestViewController.h"
#import <MWUIKit/MWTransitionAnimator.h>
#import "MWNavigationViewController.h"

@interface MWViewController ()

/** 转场动画 */
@property (nonatomic, strong) MWTransitionAnimator *transitionAnimator;

@end

@implementation MWViewController

- (void)pushAction {
    MWTestViewController *vc = MWTestViewController.new;
//    MWNavigationViewController *navi = [[MWNavigationViewController alloc] initWithRootViewController:vc];
//    [self presentViewController:navi animated:YES completion:nil];
    [self.navigationController pushViewController:vc animated:YES];
}

- (instancetype)init {
    if (self = [super init]) {
        self.transitionAnimator = MWTransitionAnimator.new;
        self.transitionAnimator.duration = 1.f;
        self.transitionAnimator.interactiveRectEdge = MWTransitionInteractiveOptionsDown;
        self.transitionAnimator.presentedVcCornerRadius = 24.f;
        CGFloat height = 300;
        self.transitionAnimator.presentedVcPresentEndFrame = CGRectMake(0, UIScreen.mainScreen.bounds.size.height - height, UIScreen.mainScreen.bounds.size.width, height);
//        self.transitioningDelegate = self.transitionAnimator;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    CGFloat red = ( arc4random() % 255 / 255.0 );
    CGFloat green = ( arc4random() % 255 / 255.0 );
    CGFloat blue = ( arc4random() % 255 / 255.0 );
    self.view.backgroundColor = [UIColor grayColor];
    self.navigationItem.rightBarButtonItem = [[UIBarButtonItem alloc] initWithTitle:@"push" style:(UIBarButtonItemStylePlain) target:self action:@selector(pushAction)];
}

- (nullable id <UIViewControllerInteractiveTransitioning>)navigationController:(UINavigationController *)navigationController
                                   interactionControllerForAnimationController:(id <UIViewControllerAnimatedTransitioning>) animationController API_AVAILABLE(ios(7.0)) {
    return self.transitionAnimator;
}

- (nullable id <UIViewControllerAnimatedTransitioning>)navigationController:(UINavigationController *)navigationController
                                            animationControllerForOperation:(UINavigationControllerOperation)operation
                                                         fromViewController:(UIViewController *)fromVC
                                                           toViewController:(UIViewController *)toVC  API_AVAILABLE(ios(7.0)) {
    return [self.transitionAnimator animationNavigationControllerOperation:operation];
}



@end
