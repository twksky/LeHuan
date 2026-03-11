//
//  UINavigationController+Extension.m
//  GCPublic
//
//  Created by pst on 2022/2/10.
//

#import "UINavigationController+Extension.h"

@implementation UINavigationController (Extension)

/**
 *  入场动画（push实现present的动画效果）
 */
-(void)lh_customPushAnimationWithToVC:(UIViewController *)toVC{
    CATransition* transition = [CATransition animation];
    transition.duration = 0.2;
    transition.type = kCATransitionMoveIn;
    transition.subtype = kCATransitionFromTop;
    [self.view.layer addAnimation:transition forKey:kCATransition];
    [self pushViewController:toVC animated:NO];
}


/**
 *  出场动画（pop实现dismiss的动画效果）
 */
-(void)gc_customPopAnimation{
    CATransition* transition = [CATransition animation];
    transition.duration = 0.2f;
    transition.type = kCATransitionReveal;
    transition.subtype = kCATransitionFromBottom;
    [self.view.layer addAnimation:transition forKey:kCATransition];
    [self popViewControllerAnimated:NO];
}

@end
