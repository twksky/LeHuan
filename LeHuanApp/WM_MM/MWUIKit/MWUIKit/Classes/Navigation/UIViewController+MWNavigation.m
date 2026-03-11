//
//  UIViewController+MWNavigation.m
//  MWUIKit
//
//  Created by apple on 2022/1/12.
//

#import "UIViewController+MWNavigation.h"
#import <objc/runtime.h>

@implementation UIViewController (MWNavigation)

static const char *MWNavigationViewKey        = "MWNavigationViewKey";
static const char *MWNavigationTintColorKey   = "MWNavigationTintColorKey";
static const char *MWStatusBarStyleKey        = "MWStatusBarStyleKey";
static const char *MWNavigationPopOptionKey   = "MWNavigationPopOptionKey";
static const char *MWHidesNavigationBarKey    = "MWHidesNavigationBarKey";
static const char *MWKeyboardOffsetKey        = "MWKeyboardOffsetKey";
static const char *MWKeyboardShouldObserveKey = "MWKeyboardShouldObserveKey";
static const char *MWRemoveOtherSameControllersKey = "MWRemoveOtherSameControllersKey";
static const char *MWIsChildVcKey = "MWIsChildVcKey";

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"

+ (void)load {
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        {
            Method original = class_getInstanceMethod(UIViewController.class, @selector(viewWillAppear:));
            Method swizzled = class_getInstanceMethod(UIViewController.class, @selector(mwnavi_viewWillAppear:));
            method_exchangeImplementations(original, swizzled);
        }
        {
            Method original = class_getInstanceMethod(UIViewController.class, @selector(viewDidAppear:));
            Method swizzled = class_getInstanceMethod(UIViewController.class, @selector(mwnavi_viewDidAppear:));
            method_exchangeImplementations(original, swizzled);
        }
        {
            Method original = class_getInstanceMethod(UIViewController.class, @selector(viewWillDisappear:));
            Method swizzled = class_getInstanceMethod(UIViewController.class, @selector(mwnavi_viewWillDisappear:));
            method_exchangeImplementations(original, swizzled);
        }
    });
}

- (void)mw_updateTintColor:(UIColor *)tintColor {
    self.navigationController.navigationBar.tintColor = self.navigationTintColor;
    NSMutableDictionary *titleTextAttributes = [self.navigationController.navigationBar.titleTextAttributes mutableCopy];
    if (!titleTextAttributes) titleTextAttributes = NSMutableDictionary.dictionary;
    [titleTextAttributes setValue:self.navigationTintColor forKey:NSForegroundColorAttributeName];
    [self.navigationController.navigationBar setTitleTextAttributes:titleTextAttributes];
}


#pragma mark - 生命周期
- (void)mwnavi_viewWillAppear:(BOOL)animated {
    [self mwnavi_viewWillAppear:animated];
    if (self.isChildVc) return;
    if (objc_getAssociatedObject(self, MWHidesNavigationBarKey)) {
        [self.navigationController setNavigationBarHidden:self.hidesNavigationBar animated:animated];
    }
    if (self.navigationTintColor) {
        [self mw_updateTintColor:self.navigationTintColor];
    }
    switch (self.statusBarStyle) {
        case MWStatusBarStyleDarkContent:
            UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleDefault;
            break;
            
        case MWStatusBarStyleLightContent:
            UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleLightContent;
            break;
            
        default:
            break;
    }
}

- (void)mwnavi_viewDidAppear:(BOOL)animated {
    [self mwnavi_viewDidAppear:animated];
    if (self.isChildVc) return;
    if (objc_getAssociatedObject(self, MWHidesNavigationBarKey)) {
        [self.navigationController setNavigationBarHidden:self.hidesNavigationBar animated:NO];
    }
    if (self.navigationTintColor) {
        [self mw_updateTintColor:self.navigationTintColor];
    }
    switch (self.statusBarStyle) {
        case MWStatusBarStyleDarkContent:
            UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleDefault;
            break;
            
        case MWStatusBarStyleLightContent:
            UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleLightContent;
            break;
            
        default:
            break;
    }
}

- (void)mwnavi_viewWillDisappear:(BOOL)animated {
    [self mwnavi_viewWillDisappear:animated];
    if (self.isChildVc) return;
//    if (objc_getAssociatedObject(self, MWHidesNavigationBarKey)) {
//        [self.navigationController setNavigationBarHidden:self.hidesNavigationBar animated:animated];
//    }
//    if (self.hidesNavigationBar) {
//        [self.navigationController setNavigationBarHidden:self.hidesNavigationBar animated:animated];
//    }
}


#pragma mark - 属性
- (void)setIsChildVc:(BOOL)isChildVc {
    objc_setAssociatedObject(self, MWIsChildVcKey, @(isChildVc), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (BOOL)isChildVc {
    NSNumber *isChild = objc_getAssociatedObject(self, MWIsChildVcKey);
    if (!isChild) {
        if (self.parentViewController) {
            isChild = @(![self.parentViewController isKindOfClass:UINavigationController.class] && ![self.parentViewController isKindOfClass:UITabBarController.class]);
        } else {
            BOOL isChildVc = ![self isKindOfClass:UINavigationController.class] && ![self isKindOfClass:UITabBarController.class];
            // 没有父视图，则不对isChild赋值，每次都重新判断
            if (!self.view.superview) return isChildVc;
            isChild = @(isChildVc);
        }
        objc_setAssociatedObject(self, MWIsChildVcKey, isChild, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
    return [isChild boolValue];
}

- (void)setRemoveOtherSameControllers:(BOOL)removeOtherSameControllers {
    objc_setAssociatedObject(self, MWRemoveOtherSameControllersKey, @(removeOtherSameControllers), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (BOOL)removeOtherSameControllers {
    return [objc_getAssociatedObject(self, MWRemoveOtherSameControllersKey) boolValue];
}

- (void)setHidesNavigationBar:(BOOL)hidesNavigationBar {
    if (!self.isChildVc) {
        [self.navigationController setNavigationBarHidden:hidesNavigationBar animated:NO];
    }
    objc_setAssociatedObject(self, MWHidesNavigationBarKey, @(hidesNavigationBar), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (BOOL)hidesNavigationBar {
    return [objc_getAssociatedObject(self, MWHidesNavigationBarKey) boolValue];
}

- (void)setPopGestureRecognizerOption:(MWPopGestureRecognizerOption)popGestureRecognizerOption {
    objc_setAssociatedObject(self, MWNavigationPopOptionKey, @(popGestureRecognizerOption), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (MWPopGestureRecognizerOption)popGestureRecognizerOption {
    NSNumber *option = objc_getAssociatedObject(self, MWNavigationPopOptionKey);
    if (!option) {
        objc_setAssociatedObject(self, MWNavigationPopOptionKey, @(MWPopGestureRecognizerOptionaEdge), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
        return MWPopGestureRecognizerOptionaEdge;
    }
    return option.intValue;
}

- (void)setNavigationView:(MWNavigationView *)navigationView {
    objc_setAssociatedObject(self, MWNavigationViewKey, navigationView, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (MWNavigationView *)navigationView {
    return objc_getAssociatedObject(self, MWNavigationViewKey);
}

- (void)setKeyboardOffset:(CGFloat)keyboardOffset {
    NSNumber *number = [NSNumber numberWithFloat:keyboardOffset];
    objc_setAssociatedObject(self, MWKeyboardOffsetKey, number, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}
- (CGFloat)keyboardOffset {
    NSNumber *number = objc_getAssociatedObject(self, MWKeyboardOffsetKey);
    CGFloat offset = number.floatValue <= 0.0 ? 10.0 : number.floatValue;
    return offset;
}

- (void)setObserveKeyboardEnable:(BOOL)observeKeyboardEnable {
    if (observeKeyboardEnable != self.observeKeyboardEnable) {
        if (observeKeyboardEnable) {
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
        } else {
            [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillShowNotification object:nil];
            [[NSNotificationCenter defaultCenter] removeObserver:self name:UIKeyboardWillHideNotification object:nil];
        }
        objc_setAssociatedObject(self, MWKeyboardShouldObserveKey, @(observeKeyboardEnable), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    }
}
- (BOOL)observeKeyboardEnable {
    return [objc_getAssociatedObject(self, MWKeyboardShouldObserveKey) boolValue];
}

- (void)setStatusBarStyle:(MWStatusBarStyle)statusBarStyle {
    if (self.statusBarStyle == statusBarStyle) return;
    objc_setAssociatedObject(self, MWStatusBarStyleKey, @(statusBarStyle), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (self.isChildVc) return;
    switch (statusBarStyle) {
        case MWStatusBarStyleDarkContent:
            UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleDefault;
            break;
            
        case MWStatusBarStyleLightContent:
            UIApplication.sharedApplication.statusBarStyle = UIStatusBarStyleLightContent;
            break;
            
        default:
            break;
    }
}
- (MWStatusBarStyle)statusBarStyle {
    return [objc_getAssociatedObject(self, MWStatusBarStyleKey) intValue];
}

- (void)setNavigationTintColor:(UIColor *)navigationTintColor {
    objc_setAssociatedObject(self, MWNavigationTintColorKey, navigationTintColor, OBJC_ASSOCIATION_RETAIN_NONATOMIC);
    if (!self.navigationController) return;
    if (self.isChildVc) return;
    [self mw_updateTintColor:navigationTintColor];
}

- (UIColor *)navigationTintColor {
    return objc_getAssociatedObject(self, MWNavigationTintColorKey);
}


#pragma mark - 键盘监听
- (void)keyboardWillShow:(NSNotification *)noti {
    
    UIView *responseView = [self firstResponderWithView:self.view];
    CGRect responseFrame = [self.view convertRect:responseView.frame fromView:responseView.superview];
    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
    double animationTimes = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    CGFloat offY = keyboardFrame.origin.y - (responseFrame.origin.y + responseFrame.size.height + self.keyboardOffset);
    if (offY > 0) offY = 0;
    
    UIView *frontView = self.view.subviews.lastObject;
    if (frontView != self.navigationView) {
        [self.view addSubview:self.navigationView];
    }
    [UIView animateWithDuration:animationTimes animations:^{
        CGRect frame = self.view.frame;
        frame.origin.y = offY;
        CGRect naviFrame = self.navigationView.frame;
        naviFrame.origin.y = offY;
        self.navigationView.frame = naviFrame;
        self.view.frame = frame;
    }];
}


- (void)keyboardWillHide:(NSNotification *)noti {
    
    double animationTimes = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    [UIView animateWithDuration:animationTimes animations:^{
        CGRect frame = self.view.frame;
        frame.origin.y = 0;
        self.view.frame = frame;
        CGRect naviFrame = self.navigationView.frame;
        naviFrame.origin.y = 0;
        self.navigationView.frame = naviFrame;
    }];
}


- (UIView *)firstResponderWithView:(UIView *)view {
    
    if(view.isFirstResponder) return view;
    for (UIView *subView in view.subviews) {
        UIView *firstResponder = [self firstResponderWithView:subView];
        if(firstResponder) return firstResponder;
    }
    return nil;
}

@end


#pragma clang diagnostic pop
