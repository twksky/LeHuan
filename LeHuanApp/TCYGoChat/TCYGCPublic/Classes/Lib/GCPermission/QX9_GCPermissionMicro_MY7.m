//
//  QX9_GCPermissionMicro_MY7.m
//  GCPublic
//
//  Created by xqh on 2022/1/21.
//

#import "QX9_GCPermissionMicro_MY7.h"
#import <AVFoundation/AVFoundation.h>


@implementation QX9_GCPermissionMicro_MY7


+ (BOOL)authorized
{
    return [self authorizationStatus] == GCPermissionAudioRecordStatus_Granted;
}

/**
 permission status
 
 @return status
 */
+ (GCPermissionAudioRecordStatus)authorizationStatus API_AVAILABLE(ios(8.0)) {
    if ( @available(iOS 8,*) ){
        
        switch ([[AVAudioSession sharedInstance] recordPermission]) {
            case AVAudioSessionRecordPermissionUndetermined:
                return GCPermissionAudioRecordStatus_Undetermined;
                break;
            case AVAudioSessionRecordPermissionDenied:
                return GCPermissionAudioRecordStatus_Denied;
            default:
                return GCPermissionAudioRecordStatus_Granted;
                break;
        }
    }
    return GCPermissionAudioRecordStatus_Granted;
}

+ (void)authorizeWithCompletion:(void(^)(BOOL granted,BOOL firstTime))completion API_AVAILABLE(ios(8.0)) {
    AVAudioSession *audioSession = [AVAudioSession sharedInstance];

    if (@available(iOS 8.0, *)) {

        AVAudioSessionRecordPermission permission = [audioSession recordPermission];
        switch (permission) {
            case AVAudioSessionRecordPermissionGranted: {
                if (completion) {
                    completion(YES, NO);
                }
            }
                break;
            case AVAudioSessionRecordPermissionDenied: {
                if (completion) {
                    completion(NO, NO);
                }
            }
                break;
            case AVAudioSessionRecordPermissionUndetermined:
            {
                AVAudioSession *session = [[AVAudioSession alloc] init];
                NSError *error;
                [session setCategory:@"AVAudioSessionCategoryPlayAndRecord" error:&error];
                [session requestRecordPermission:^(BOOL granted) {
                    if (completion) {
                        dispatch_async(dispatch_get_main_queue(), ^{
                            completion(granted,YES);
                        });
                    }
                }];
            }
                break;
            default:
            {
                completion(NO,YES);
            }
                break;
        }
    }
    else
    {
        completion(YES, NO);
    }
}

@end
