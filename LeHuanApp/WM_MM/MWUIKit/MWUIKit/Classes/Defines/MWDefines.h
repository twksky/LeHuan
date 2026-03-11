//
//  MWDefines.h
//  Pods
//
//  Created by apple on 2022/2/23.
//

#ifndef MWDefines_h
#define MWDefines_h

#import "UIViewController+MWNavigation.h"
#import "UIView+MWExtension.h"
#import "UILabel+MWExtension.h"
#import "UIImage+MWExtension.h"
#import "UIBlurEffect+MWExtension.h"
#import "NSDictionary+MWExtension.h"
#import "UIButton+MWExtension.h"

#pragma mark - 宏定义

/// 移除View并置空
#define MWRemoveView(view) \
if (view.superview) { \
    [view removeFromSuperview]; \
    view = nil; \
}

/// 构造安全的Url
#define MWURL(urlString) [NSURL URLWithString:urlString ?: @""]

/// 获取属性字符串
#define MWProperty(obj, property) @(((void)obj.property, #property))


#define isRTL() NO


//#define isRTL() \
//({\
//    BOOL rtl = NO;\
//    if (@available(iOS 9.0, *)) {\
//        if ([UIView userInterfaceLayoutDirectionForSemanticContentAttribute:UISemanticContentAttributeUnspecified] == UIUserInterfaceLayoutDirectionRightToLeft) {\
//        rtl = YES;\
//        }\
//    } else {\
//        NSString *preferredLanguage = [NSLocale preferredLanguages].firstObject;\
//        if ([preferredLanguage hasPrefix:@"ar"]) {\
//         rtl = YES;\
//        }\
//    }\
//    (rtl);\
//})\



#endif /* MWDefines_h */
