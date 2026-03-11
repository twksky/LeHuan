//
//  UINavigationController+MWNavigation.m
//  MWUIKit
//
//  Created by apple on 2022/1/20.
//

#import "UIViewController+MWNavigation.h"
#import <objc/runtime.h>

@implementation UINavigationController (MWNavigation)

/// 初始化配置
- (void)initMWNavigation {
    self.delegate = self;
    self.interactivePopGestureRecognizer.delegate = self;
    self.interactivePopGestureRecognizer.delaysTouchesBegan = false;
 }

- (UIPanGestureRecognizer *)mw_popGestureRecognizer {
    UIPanGestureRecognizer *panGestureRecognizer = objc_getAssociatedObject(self, _cmd);
    if (!panGestureRecognizer) {
        panGestureRecognizer = [[UIPanGestureRecognizer alloc] init];
        panGestureRecognizer.maximumNumberOfTouches = 1;
        NSArray *internalTargets = [self.interactivePopGestureRecognizer valueForKey:@"targets"];
        id internalTarget = [internalTargets.firstObject valueForKey:@"target"];
        SEL handleNavigationTransition = NSSelectorFromString(@"handleNavigationTransition:");
        panGestureRecognizer.delegate = self;
        [panGestureRecognizer addTarget:internalTarget action:handleNavigationTransition];
        objc_setAssociatedObject(self, _cmd, panGestureRecognizer, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        [self.interactivePopGestureRecognizer.view addGestureRecognizer:panGestureRecognizer];
    }
    return panGestureRecognizer;
}

- (BOOL)gestureRecognizerShouldBegin:(UIGestureRecognizer *)gestureRecognizer {
    if (![gestureRecognizer isKindOfClass:UIPanGestureRecognizer.class]) return true;
    if (self.viewControllers.count <= 1) return false; 
    if (self.topViewController.popGestureRecognizerOption == MWPopGestureRecognizerOptionDisable) return false;
    if ([[self.navigationController valueForKey:@"_isTransitioning"] boolValue]) return false;
    // 过滤右滑操作
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (velocity.x < 0) return NO;
    return true;
}

- (void)navigationController:(UINavigationController *)navigationController didShowViewController:(UIViewController *)viewController animated:(BOOL)animated {
    switch (viewController.popGestureRecognizerOption) {
        case MWPopGestureRecognizerOptionFullScreen: {
            self.mw_popGestureRecognizer.enabled = true;
            self.interactivePopGestureRecognizer.enabled = false;
        }
            break;

        case MWPopGestureRecognizerOptionaEdge:
            self.mw_popGestureRecognizer.enabled = false;
            self.interactivePopGestureRecognizer.enabled = true;
            break;

        default:
            self.mw_popGestureRecognizer.enabled = false;
            self.interactivePopGestureRecognizer.enabled = false;
            break;
    }
    if (viewController.removeOtherSameControllers) {
        viewController.removeOtherSameControllers = NO;
        BOOL isChange = NO;
        NSMutableArray *viewControllers = [self.viewControllers mutableCopy];
        for (UIViewController *childVc in self.viewControllers) {
            if (childVc != viewController && [childVc isKindOfClass:viewController.class]) [viewControllers removeObject:childVc];
                isChange = YES;
        }
        if (isChange) self.viewControllers = viewControllers;
    }
}



@end
