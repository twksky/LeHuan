//
//  GCModuleService.m
//  GCPublic
//
//  Created by apple on 2022/1/6.
//

#import "GCModuleService.h"
#import "TZImagePickerController.h"

@implementation GCModuleService

#pragma mark - Protocol
/// 返回组件的BundleName
+ (NSString *)registerBundleNameForAssets {
    return @"GCPublic";
}

+ (void)lh_dele{
    MWCache.delegate = GCModuleService.class;
}

/// 当前登录用户Id
+ (NSString *)userId {
    return [NSString stringWithFormat:@"%lld", MWCache.user.userId];
}

+ (int64_t)serverTimestamp {
    int64_t localtime = NSDate.date.timeIntervalSince1970 * 1000;
    GCOssModel *model = MWCache.ossConfig;
    if (model.serverTime <= 0) return localtime;
    int64_t systemUptime = [GCModuleService getSystemUptime];
    if (model.isUpdateSuccess) return systemUptime + model.serviceTime_diff_systemUptime;
    int64_t localTime_diff_systemUptime = localtime - systemUptime;
    // 本地时间与开机时间差值如果未变化，可认为没有重新启动过
    if (llabs(localTime_diff_systemUptime - model.localTime_diff_systemUptime) < 1) {
        return systemUptime + model.serviceTime_diff_systemUptime;
    }
    return localtime;
}

+ (long)getSystemUptime {
    struct timespec ts;
    if (@available(iOS 10.0, *)) {
        clock_gettime(CLOCK_MONOTONIC, &ts);
    } else {
        // Fallback on earlier versions
    }
    long uptime = ts.tv_sec;
    long n_uptime = ts.tv_nsec;
    return uptime * 1000 + n_uptime / 1000000;
}

+ (void)getImagePickerWithSelectMaxCount:(NSUInteger)maxCount delegate:(id)delegate completion:(void(^)(TZImagePickerController *_Nullable ctl))completion {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Photos completion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            TZImagePickerController *ctl = [[TZImagePickerController alloc] initForGoChatWithMaxImagesCount:maxCount delegate:delegate];
            ctl.canPlayOrTakeVideoHandler = ^BOOL{
                BOOL canPlay = ![GCRtcModuleService tipRtcIfHasCall:YES];
                return canPlay;
            };
            dispatch_main_async_safe(^{
                !completion ?: completion(ctl);
            });
        } else {
            if (!granted && !firstTime) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相册。点击“设置”前往系统设置允许%@访问您的相册",@"LeHuan",@"LeHuan"];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    
                } hideWhenTouchOutside:YES];
            }
            dispatch_main_async_safe(^{
                !completion ?: completion(nil);
            });
        }
    }];
}

@end
