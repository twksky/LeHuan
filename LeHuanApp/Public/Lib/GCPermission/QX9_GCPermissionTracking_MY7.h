//
//  QX9_GCPermissionTracking_MY7.h
//  GCPublic
//
//  Created by xqh on 2022/3/9.
//

#import <Foundation/Foundation.h>
#import <AppTrackingTransparency/AppTrackingTransparency.h>


#ifndef __IPHONE_14_0
    #define __IPHONE_14_0    140000
#endif

@interface QX9_GCPermissionTracking_MY7 : NSObject


+ (BOOL)authorized;

#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0
+ (ATTrackingManagerAuthorizationStatus)authorizationStatus API_AVAILABLE(ios(14.0));
#endif

+ (void)authorizeWithCompletion:(void(^)(BOOL granted ,BOOL firstTime ))completion;



@end

