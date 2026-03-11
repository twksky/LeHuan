//
//  UINavigationController+MWNavigation.h
//  MWUIKit
//
//  Created by apple on 2022/1/20.
//

#import <UIKit/UIKit.h>

@interface UINavigationController (MWNavigation) <UIGestureRecognizerDelegate, UINavigationControllerDelegate>

/// 初始化配置
- (void)initMWNavigation;

@end



