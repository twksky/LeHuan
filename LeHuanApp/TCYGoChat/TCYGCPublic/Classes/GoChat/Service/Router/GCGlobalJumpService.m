//
//  GCGlobalJumpService.m
//  GCPublic
//
//  Created by HuanZheng on 2022/6/8.
//

#import "GCGlobalJumpService.h"
#import <GCPublic/GCDefines_NativePage.h>
#import <GCPublic/GCModuleService.h>
#import "QX9_GCWebViewURLHelp_MY7.h"

@implementation GCGlobalJumpService

/// 通用跳转
/// @param jumpModel 跳转参数
+ (void)jumpWithModel:(GCGlobalJumpModel *)jumpModel {
    if (jumpModel.jumpType == GCGlobalJumpTypeNative) {
        return [self jump2NativeVcWithJumpStr:jumpModel.jumpUrl];
    } else if (jumpModel.jumpType == GCGlobalJumpTypeH5) {
        UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:jumpModel.jumpUrl];
        [[GoChat currentVc].navigationController pushViewController:vc animated:YES];
    } else {
        GCLog(@"Warnning: jumpType is invalid");
    }
}

/// 原生页面跳转
/// @param jumpStr 跳转映射字符串
+ (void)jump2NativeVcWithJumpStr:(NSString *)jumpStr {
    UIViewController *vc = nil;
    if ([jumpStr isEqualToString:GCNativeJump_rechargeCoin]) {
        vc = [GCMineModuleService getRechangeViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_taskCenter]) {
        vc = [GCMineModuleService getTaskViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_realAuth]) {
        vc = [GCMineModuleService getRealAuthViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_idAuth]) {
        [GCMineModuleService idAuthPush];
        return;
    } else if ([jumpStr isEqualToString:GCNativeJump_deleteAccount]) {
        vc = [GCMineModuleService getDeleteAccountViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_nobleCenter]) {
        vc = [GCMineModuleService getNobleCenterViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_balanceRecord]) {
        vc = [GCMineModuleService getGCCoinRecordViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_myIncome]) {
        vc = [GCMineModuleService getGCIncomeViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_voiceSignature]) {
        [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
            if (!isReview) {
                //语音
                UIViewController *ctl = [GCMineModuleService getVoiceSignatureViewController];
                [[GoChat currentVc].navigationController pushViewController:ctl animated:YES];
            }
        }];
        return;
    } else if ([jumpStr isEqualToString:GCNativeJump_secretSetting]) {
        vc = [GCMineModuleService getSecretSettingViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_nobleSetting]) {
        vc = [GCMineModuleService getNobleSettingViewController];
    } else if ([jumpStr isEqualToString:GCNativeJump_familyList]) {
        vc = [GCIMModuleService getFamilyController];
    } else if ([jumpStr isEqualToString:GCNativeJump_chargeSeting]) {
        vc = [GCMineModuleService getChargeSetingViewController];
    } else if([jumpStr isEqualToString:GCNativeJump_voiceMatch]) {
        [GCRtcModuleService startAudioMatch];
        return;
    } else if ([jumpStr isEqualToString:GCNativeJump_videoMatch]) {
        [GCRtcModuleService startVideoMatch];
        return;
    } else if ([jumpStr isEqualToString:GCNativeJump_inviteFriend]) {
        vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
    } else if ([jumpStr isEqualToString:GCNativeJump_editInfo]) {
        vc = [GCMineModuleService getEditInfoViewControlle];
    } else if ([jumpStr isEqualToString:GCNativeJump_myAuth]) {
        vc = [GCMineModuleService getMyAuthViewController];
    }else if ([jumpStr isEqualToString:GCNativeJump_uploadCoverVideo]){
        vc = [GCMineModuleService getUploadVideoShowViewController];
    }
    
    if (vc) {
        [[GoChat currentVc].navigationController pushViewController:vc animated:YES];
    }
}


@end


@implementation GCGlobalJumpModel

/// 初始化
- (instancetype)initWithJumpType:(GCGlobalJumpType)jumpType jumpUrl:(NSString *)jumpUrl exParam:(NSDictionary *_Nullable)exParam {
    self = [super init];
    if (self) {
        _jumpType = jumpType;
        _jumpUrl = jumpUrl;
        _exParam = exParam;
    }
    return self;
}

@end
