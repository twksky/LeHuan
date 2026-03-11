//
//  SDCycleScrollView+Addition.m
//  AFBrowser
//
//  Created by Yufei on 2022/3/11.
//

#import "SDCycleScrollView+Addition.h"
#import <Objc/runtime.h>

void SwizzleMethod(Class srcClass,SEL srcSel,SEL swizzledSel) {
    
    Method srcMethod = class_getInstanceMethod(srcClass, srcSel);
    Method swizzledMethod = class_getInstanceMethod(srcClass, swizzledSel);
    if (!srcClass || !srcMethod || !swizzledMethod) return;
    //加一层保护措施，如果添加成功，则表示该方法不存在于本类，而是存在于父类中，不能交换父类的方法,否则父类的对象调用该方法会crash；添加失败则表示本类存在该方法
    BOOL addMethod = class_addMethod(srcClass, srcSel, method_getImplementation(swizzledMethod), method_getTypeEncoding(swizzledMethod));
    if (addMethod)
    {
        //再将原有的实现替换到swizzledMethod方法上，从而实现方法的交换，并且未影响到父类方法的实现
        class_replaceMethod(srcClass, swizzledSel, method_getImplementation(srcMethod), method_getTypeEncoding(srcMethod));
    }else
    {
        method_exchangeImplementations(srcMethod, swizzledMethod);
    }
}

@implementation SDCycleScrollView (Addition)


+ (void)load {
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
      
        SwizzleMethod(self.class, @selector(scrollViewWillBeginDragging:), @selector(cusScrollViewWillBeginDragging:));
        SwizzleMethod(self.class, @selector(scrollViewDidEndDragging:willDecelerate:), @selector(cusScrollViewDidEndDragging:willDecelerate:));
    });
    
    
}

- (void)cusScrollViewWillBeginDragging:(UIScrollView *)scrollView
{
    [self cusScrollViewWillBeginDragging:scrollView];
    if ([self.cusDelegate respondsToSelector:@selector(cusScrollViewWillBeginDragging:)]) {
        [self.cusDelegate cusScrollViewWillBeginDragging:scrollView];
    }
}

- (void)cusScrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate
{
    [self cusScrollViewDidEndDragging:scrollView willDecelerate:decelerate];
    if ([self.cusDelegate respondsToSelector:@selector(cusScrollViewDidEndDragging:willDecelerate:)]) {
        [self.cusDelegate cusScrollViewDidEndDragging:scrollView willDecelerate:decelerate];
    }
}

-  (void)setCusDelegate:(id<SDCycleScrollViewCusDelegate>)cusDelegate {
    objc_setAssociatedObject(self, @selector(cusDelegate), cusDelegate, OBJC_ASSOCIATION_ASSIGN);
}
- (id<SDCycleScrollViewCusDelegate>)cusDelegate {
    return objc_getAssociatedObject(self, @selector(cusDelegate));
}

@end
