//
//  NSMutableString+Extension.m
//  GCPublic
//
//  Created by mac on 2022/8/12.
//

#import "NSMutableString+Extension.h"
#import <objc/runtime.h>

@implementation NSMutableString (Extension)

+ (void)load {
    
    Method oriMethod = class_getInstanceMethod(NSClassFromString(@"__NSCFString"), @selector(appendString:));
    Method swizzledMethod = class_getInstanceMethod(NSClassFromString(@"__NSCFString"), @selector(swizzling_appendString:));
    BOOL success = class_addMethod(NSClassFromString(@"__NSCFString"), @selector(appendString:), method_getImplementation(swizzledMethod), method_getTypeEncoding(swizzledMethod));
    
    if (success) {
        class_replaceMethod(NSClassFromString(@"__NSCFString"), @selector(swizzling_appendString:),method_getImplementation(oriMethod), method_getTypeEncoding(oriMethod));
    }else
    {
        method_exchangeImplementations(class_getInstanceMethod(NSClassFromString(@"__NSCFString"), @selector(appendString:)),
                                       class_getInstanceMethod(NSClassFromString(@"__NSCFString"), @selector(swizzling_appendString:)));
    }
}

- (void)swizzling_appendString:(NSString *)str {
    if (!str || ![str isKindOfClass:NSString.class]) {
        str = @"";
    }
    [self swizzling_appendString:str];
}

@end
