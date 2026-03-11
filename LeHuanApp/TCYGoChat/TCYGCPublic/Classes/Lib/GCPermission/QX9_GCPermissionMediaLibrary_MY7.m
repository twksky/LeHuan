//
//  GCPermissionMediaLibrary.m
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import "QX9_GCPermissionMediaLibrary_MY7.h"
#import <MediaPlayer/MediaPlayer.h>

@implementation QX9_GCPermissionMediaLibrary_MY7

+ (BOOL)authorized {
    
    return [self authorizationStatus] == GCPermissionMediaStatus_Authorized;
}

+ (GCPermissionMediaStatus)authorizationStatus {
    
    // if (@available(iOS 9.3, *))
    if (@available(iOS 9.3, *)) {
        return (GCPermissionMediaStatus)[MPMediaLibrary authorizationStatus];
    }
    return GCPermissionMediaStatus_Authorized;
}

+ (void)authorizeWithCompletion:(void(^)(BOOL granted, BOOL firstTime))complection {
    
    if (@available(iOS 9.3, *)) {
        
        MPMediaLibraryAuthorizationStatus status = [MPMediaLibrary authorizationStatus];
        
        switch (status) {
            case MPMediaLibraryAuthorizationStatusAuthorized:
            {
                if (complection) {
                    complection(YES, NO);
                }
            }
                break;
            case MPMediaLibraryAuthorizationStatusRestricted:
            case MPMediaLibraryAuthorizationStatusDenied:
            {
                if (complection) {
                    complection(NO, NO);
                }
            }
                break;
            case MPMediaLibraryAuthorizationStatusNotDetermined:
            {
                [MPMediaLibrary requestAuthorization:^(MPMediaLibraryAuthorizationStatus status) {
                    if (complection) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            complection(status == MPMediaLibraryAuthorizationStatusAuthorized, YES);
                        });
                    }
                }];
            }
                break;
            default:
            {
                if (complection) {
                    complection(NO, NO);
                }
            }
                break;
        }

    } else {
        complection(YES, NO);
    }
}


@end
