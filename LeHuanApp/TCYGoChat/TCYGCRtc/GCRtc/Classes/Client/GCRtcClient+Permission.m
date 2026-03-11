//
//  GCRtcClient+Permission.m
//  GCRtc
//
//  Created by alfie on 2022/2/21.
//

#import "GCRtcClient+Permission.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <MWUIKit/MWSystemTool.h>
#import <GCPublic/GCPublic.h>

@implementation GCRtcClient (Permission)

#pragma mark - 请求权限
- (void)requestPermissions:(GCRequestPermissionBlock)completion callType:(GCCallType)callType hideWhenTouchBtn:(BOOL)hideWhenTouchBtn {
    self.requestPermissionBlock = completion;
    if ([QX9_GCRtcViewModel_MY7 isAudioCallType:callType]) {
        // 语音通话，请求麦克风权限
        [self requestMicrophonePermission:completion hideWhenTouchBtn:hideWhenTouchBtn];
    } else {
        // 视频通话，请求麦克风及相机权限
        __weak typeof(self) weakSelf = self;
        // 先请求麦克风权限
        [self requestMicrophonePermission:^(BOOL granted, BOOL open) {
            if (granted) {
                // 同意麦克风权限后，继续请求相机权限
                [weakSelf requestCameraPermission:completion hideWhenTouchBtn:hideWhenTouchBtn];
            } else {
                self.requestPermissionBlock(granted, open);
            }
        } hideWhenTouchBtn:hideWhenTouchBtn];
    }
}


#pragma mark - 请求麦克风权限
- (void)requestMicrophonePermission:(GCRequestPermissionBlock)completion hideWhenTouchBtn:(BOOL)hideWhenTouchBtn {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Microphone completion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            completion(granted, NO);
        } else {
            if (firstTime) {
                completion(granted, NO);
            } else {
                // 用户拒绝过
                MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"无法访问麦克风" msg:GCKey_MicPermissionTip leftTitle:@"忽略" leftAction:^(MWAlerter *alerter) {
                    [alerter hide];
                    self.requestPermissionBlock(granted, NO);
                } rightTitle:@"去开启" rightAction:^(MWAlerter *alerter) {
                    [MWSystemTool openURLToSystemSetting];
                    self.requestPermissionBlock(granted, YES);
                } hideWhenTouchOutside:NO];
                if (!hideWhenTouchBtn) {
                    maker.hideWhenTouchBtn = NO;
                    maker.superView = self.callVc.view;
                }
                [MWAlerter alertMaker:maker];
            }
        }
    }];
}


#pragma mark - 请求相机权限
- (void)requestCameraPermission:(GCRequestPermissionBlock)completion hideWhenTouchBtn:(BOOL)hideWhenTouchBtn {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Camera completion:^(BOOL granted, BOOL firstTime) {
        if (granted) {
            completion(granted, NO);
        } else {
            if (firstTime) {
                completion(granted, NO);
            } else {
                // 用户拒绝过
                MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"无法访问相机" msg:@"您还没有开启相机权限，无法发送图片与视频消息、上传个人头像、进行视频通话" leftTitle:@"忽略" leftAction:^(MWAlerter *alerter) {
                    [alerter hide];
                    self.requestPermissionBlock(granted, NO);
                } rightTitle:@"去开启" rightAction:^(MWAlerter *alerter) {
                    [MWSystemTool openURLToSystemSetting];
                    self.requestPermissionBlock(granted, YES);
                } hideWhenTouchOutside:NO];
                if (!hideWhenTouchBtn) {
                    maker.hideWhenTouchBtn = NO;
                    maker.superView = self.callVc.view;
                }
                [MWAlerter alertMaker:maker];
            }
        }
    }];
}


@end
