//
//  UIApplication+MWNavigation.m
//  MWUIKit
//
//  Created by apple on 2022/3/4.
//

#import "UIApplication+MWNavigation.h"
#import <objc/runtime.h>

@implementation UIApplication (MWNavigation)

#ifdef __IPHONE_13_0
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wunguarded-availability-new"
+ (void)load {
    if ([[NSBundle.mainBundle.infoDictionary valueForKey:@"UIUserInterfaceStyle"] isEqualToString:@"UIUserInterfaceStyleLight"] || [[NSBundle.mainBundle.infoDictionary valueForKey:@"UIUserInterfaceStyle"] isEqualToString:@"Light"]) {
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            Method originMethod = class_getInstanceMethod(UIApplication.class, @selector(setStatusBarStyle:));
            Method swizzleMethod = class_getInstanceMethod(UIApplication.class, @selector(mw_setStatusBarStyle:));
            method_exchangeImplementations(originMethod, swizzleMethod);
        });
    }
}

- (void)mw_setStatusBarStyle:(UIStatusBarStyle)statusBarStyle {
    [self mw_setStatusBarStyle:statusBarStyle == UIStatusBarStyleDefault ? UIStatusBarStyleDarkContent : statusBarStyle];
}
#pragma clang diagnostic pop
#endif

@end
