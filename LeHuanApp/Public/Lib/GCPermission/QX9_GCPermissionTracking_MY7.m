//
//  QX9_GCPermissionTracking_MY7.m
//  GCPublic
//
//  Created by xqh on 2022/3/9.
//

#import "QX9_GCPermissionTracking_MY7.h"
#import <AdSupport/AdSupport.h>

@implementation QX9_GCPermissionTracking_MY7


+ (BOOL)authorized
{
    if (@available(iOS 14.0, *)) {
        
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0
        ATTrackingManagerAuthorizationStatus status = [ATTrackingManager trackingAuthorizationStatus];
        return status == ATTrackingManagerAuthorizationStatusAuthorized;
#endif
    }
    else{
        
        if ([[ASIdentifierManager sharedManager] isAdvertisingTrackingEnabled]) {
            return YES;
        }
    }
    return NO;
}

#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0
+ (ATTrackingManagerAuthorizationStatus)authorizationStatus
{
    return [ATTrackingManager trackingAuthorizationStatus];
}
#endif

+ (void)saveIDFA:(NSString *)IDFA{
    [[NSUserDefaults standardUserDefaults]setValue:IDFA forKey:@"appIDFAStr"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)authorizeWithCompletion:(void(^)(BOOL granted,BOOL firstTime))completion
{
    
    if (@available(iOS 14.0, *)) {
        
#if __IPHONE_OS_VERSION_MAX_ALLOWED >= __IPHONE_14_0

        ATTrackingManagerAuthorizationStatus status = [ATTrackingManager trackingAuthorizationStatus];
        
        switch (status) {
            case ATTrackingManagerAuthorizationStatusNotDetermined:
            {
                // 未提示用户
                [ATTrackingManager requestTrackingAuthorizationWithCompletionHandler:^(ATTrackingManagerAuthorizationStatus status) {
                    dispatch_async(dispatch_get_main_queue(), ^{
                        if (status == ATTrackingManagerAuthorizationStatusAuthorized) {
                            completion(YES,YES);
                            NSString *idfa = [[ASIdentifierManager sharedManager].advertisingIdentifier UUIDString];
                            [self saveIDFA:idfa];
                        }else {
                            NSString *idfv =[[UIDevice currentDevice] identifierForVendor].UUIDString;
                            [self saveIDFA:idfv];
                            completion(NO,YES);
    
                        }
                    });
                }];
            }
                break;
            case ATTrackingManagerAuthorizationStatusRestricted:
            case ATTrackingManagerAuthorizationStatusDenied:
            {
                NSString *idfv =[[UIDevice currentDevice] identifierForVendor].UUIDString;
                [self saveIDFA:idfv];
                completion(NO,NO);
            }
                break;
            case ATTrackingManagerAuthorizationStatusAuthorized:
            {
                NSString *idfa = [[ASIdentifierManager sharedManager].advertisingIdentifier UUIDString];
                [self saveIDFA:idfa];
                completion(YES,NO);
            }
                
            default:
                break;
        }
#endif
    }
    else {
        //iOS 14以下请求idfa权限
        // 判断在设置-隐私里用户是否打开了广告跟踪
        if ([[ASIdentifierManager sharedManager] isAdvertisingTrackingEnabled]) {
           
            completion(YES,NO);
            
            NSString *idfa = [[ASIdentifierManager sharedManager].advertisingIdentifier UUIDString];
            [self saveIDFA:idfa];
            NSLog(@"%@",idfa);
            
        } else {
//            NSLog(@"请在设置-隐私-广告中打开广告跟踪功能");
            NSString *idfv =[[UIDevice currentDevice] identifierForVendor].UUIDString;
            [self saveIDFA:idfv];
            completion(NO,NO);
        }
    }
}



@end
