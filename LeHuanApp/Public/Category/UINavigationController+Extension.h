//
//  UINavigationController+Extension.h
//  GCPublic
//
//  Created by pst on 2022/2/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface UINavigationController (Extension)
/**
 *  入场动画（push实现present的动画效果）
 */
-(void)lh_customPushAnimationWithToVC:(UIViewController *)toVC;


/**
 *  出场动画（pop实现dismiss的动画效果）
 */
-(void)gc_customPopAnimation;
@end

NS_ASSUME_NONNULL_END
