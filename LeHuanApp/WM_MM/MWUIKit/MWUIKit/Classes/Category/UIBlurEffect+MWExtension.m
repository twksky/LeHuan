//
//  UIBlurEffect+Extension.m
//  GCPublic
//
//  Created by xqh on 2022/1/18.
//

#import "UIBlurEffect+MWExtension.h"
#import "NSObject+MWExtension.h"

@implementation UIBlurEffect (MWExtension)

+ (instancetype)mwui_effectWithBlurRadius:(CGFloat)radius {
    // -[UIBlurEffect effectWithBlurRadius:]
    UIBlurEffect *effect = [self mwui_performSelector:NSSelectorFromString(@"effectWithBlurRadius:") withArguments:&radius, nil];
    return effect;
}

- (UIBlurEffectStyle)mwui_style {
    UIBlurEffectStyle style;
//    // -[UIBlurEffect _style]
    [self mwui_performSelector:NSSelectorFromString(@"_style") withPrimitiveReturnValue:&style];
    return style;
}

@end
