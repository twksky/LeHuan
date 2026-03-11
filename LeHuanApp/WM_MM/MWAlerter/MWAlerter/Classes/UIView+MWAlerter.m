//
//  UIView+MWAlerter.m
//  MWAlerter
//
//  Created by apple on 2022/4/14.
//

#import "UIView+MWAlerter.h"
#import <objc/runtime.h>

@implementation UIView (MWAlerter)
static void *const MWAlerterViewLevelKey = (void *)&MWAlerterViewLevelKey;

#pragma mark - 交换方法
+ (void)load {
    if (@available(iOS 10.0, *)) {
        static dispatch_once_t onceToken;
        dispatch_once(&onceToken, ^{
            Method originMethod = class_getInstanceMethod(UIView.class, @selector(addSubview:));
            Method swizzleMethod = class_getInstanceMethod(UIView.class, @selector(MWAlerter_addSubview:));
            method_exchangeImplementations(originMethod, swizzleMethod);
        });
    }
}

- (void)MWAlerter_addSubview:(UIView *)view {
    
//    dispatch_async(dispatch_get_main_queue(), ^{
        if (self.subviews.lastObject.viewLevel <= 0) {
            [self MWAlerter_addSubview:view];
            return;
        }
        for (int i = (int)(self.subviews.count - 1); i >= 0; i--) {
            UIView *currentView = self.subviews[i];
            if (view.viewLevel >= currentView.viewLevel) {
                [self insertSubview:view atIndex:i + 1];
                return;
            }
        }
        [self insertSubview:view atIndex:0];
//    });
    
   
}


#pragma mark - 属性
- (void)setViewLevel:(NSUInteger)viewLevel {
    objc_setAssociatedObject(self, MWAlerterViewLevelKey, @(viewLevel), OBJC_ASSOCIATION_RETAIN_NONATOMIC);
}

- (NSUInteger)viewLevel {
    return [objc_getAssociatedObject(self, MWAlerterViewLevelKey) unsignedIntegerValue];
}

@end
