//
//  MWSystemTool.m
//  MWUIKit
//
//  Created by apple on 2022/2/21.
//

#import "MWSystemTool.h"
#import <UserNotifications/UserNotifications.h>

@implementation MWSystemTool

#pragma mark - 打开URL
+ (void)openURL:(NSString *)url completion:(void (^)(BOOL success))completion {
    // 判断是否能打开URL
    if (![[UIApplication sharedApplication] canOpenURL:[NSURL URLWithString:url]]) {
        NSLog(@"<********************** 无法打开URL:%@ **********************>", url);
        if (completion) {
            completion(NO);
        }
        return;
    }
    
    // iOS10以上 -- 使用新方法
    if (@available(iOS 10.0, *)) {
        [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url] options:@{} completionHandler:^(BOOL success) {
            NSLog(@"<********************** 打开URL成功：%@ **********************>", url);
            if (completion) completion(success);
        }];
    } else {
        // iOS10一下 -- 使用旧方法
        BOOL success = [[UIApplication sharedApplication] openURL:[NSURL URLWithString:url]];
        if (completion) completion(success);
    }
}


#pragma mark - 跳转到应用设置
+ (void)openURLToSystemSetting {
    [self openURL:UIApplicationOpenSettingsURLString completion:nil];
}


#pragma mark - 打电话
+ (void)openURLWithPhoneNumber:(NSString *)phone completion:(void (^)(BOOL success))completion {
   [self openURL:[NSString stringWithFormat:@"tel:%@", phone] completion:completion];
}



@end
