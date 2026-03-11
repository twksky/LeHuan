//
//  GCRtcClient+Match.m
//  GCRtc
//
//  Created by alfie on 2022/3/2.
//

#import "GCRtcClient+Match.h"
#import <GCPublic/GCDataSource.h>
#import "GCRtcClient+Permission.h"
#import "GCRtcClient+CallDelegate.h"
#import "GCRtcClient+Alerter.h"

@implementation GCRtcClient (Match)

#pragma mark - 发起速配
/// 发起语音速配
- (void)startAudioMatch {
    // 正在语聊房中
    if (GCRoomModuleService.currentRoomVc) {
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:@"你当前正在语聊房内，现在进入语音速配将离开语聊房" leftTitle:@"取消" leftAction:nil rightTitle:@"确认离开并拨打" rightAction:^(MWAlerter *alerter) {
            // 离开房间并拨打
            [GCRoomModuleService leaveRoom:(GCLeaveRoomOptionDefault)];
            [self startAudioMatch];
        } hideWhenTouchOutside:NO];
        maker.style.btnAxis = MWAlerterBtnConstraintAxisVerticalRight;
        [MWAlerter alertMaker:maker];
        return;
    }
    switch (self.vm.callType) {
            
            // 语音通话中，不进行匹配
        case GCCallTypeAudio:
        case GCCallTypeAudioEnergy:
            MWToast.showMsg(GCKey_AudioCallingTip);
            return;
            
            // 视频通话中，不进行匹配
        case GCCallTypeVideo:
        case GCCallTypeVideoRecommend:
        case GCCallTypeVideoEnergy:
            MWToast.showMsg(GCKey_VideoCallingTip);
            return;
            
            // 视频速配
        case GCCallTypeVideoMatch:
            MWToast.showMsg(self.vm.matchStatus == GCRtcMatchStatusSuccess ? GCKey_VideoMatchTip : GCKey_VideoMatchingTip);
            return;

            // 语音速配
        case GCCallTypeAudioMatch: {
            if (self.vm.matchStatus == GCRtcMatchStatusSuccess) {
                // 已经匹配成功，则进入通话页面
                [self animateToCallView];
            } else {
                // 未匹配成功，则进入匹配等待页面
                QX9_GCRtcMatchViewController_MY7 *matchVc = QX9_GCRtcMatchViewController_MY7.new;
                matchVc.matchType = GCCallTypeAudioMatch;
                matchVc.delegate = self;
                [GoChat.currentVc.navigationController pushViewController:matchVc animated:YES];
                self.matchVc = matchVc;
                self.vm.matchStatus = GCRtcMatchStatusMatching;
            }
        }
            break;
            
            // 获取匹配信息，进行条件判断
        default: {
            // 请求权限
            [self requestPermissions:^(BOOL granted, BOOL open) {
                if (!granted) return;
                // 获取通话信息
                [[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
                    
                    GCRtcInfo *data = response.data;
                    // 判断是否通过真人认证
                    if (data.realAuthSwitch && !data.isRealAuth) {
                        [MWAlerter alertTitle:@"提示" msg:@"需要真人认证才可以开始语音匹配哦~" leftTitle:@"放弃" leftAction:nil rightTitle:@"去真人认证" rightAction:^(MWAlerter *alerter) {
                            [GoChat.currentVc.navigationController pushViewController:GCMineModuleService.getRealAuthViewController animated:YES];
                        } hideWhenTouchOutside:YES];
                        return;
                    }
                    GCUserModel *user = MWCache.user;
                    if (user.gender == GCGenderTypeFemale) {
                        // 女性，判断语音签名
                        if (data.voiceSignSwitch && !data.isVoiceSign) {
                            [MWAlerter alertTitle:@"提示" msg:@"需要完善语音签名才可以开始语音匹配哦~" leftTitle:@"放弃" leftAction:nil rightTitle:@"去录制" rightAction:^(MWAlerter *alerter) {
                                
                                [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
                                    if (!isReview) {
                                        //语音
                                        [GoChat.currentVc.navigationController pushViewController:GCMineModuleService.getVoiceSignatureViewController animated:YES];
                                    }
                                    
                                }];
                              
                            } hideWhenTouchOutside:YES];
                            return;
                        }
                    } else {
                        // 男性，判断余额
                        if(data.useFake){
                            
                        }else{
                            if (data.localCoin < data.audioCoin) {
                                [self alertBalanceNotEnoughWithFrontPage:@"语音匹配" isFake:data.useFake entrance:GCRtcEntranceAudioMatch];
                                return;
                            }
                        }
                       
                    }
                    
                    QX9_GCRtcMatchViewController_MY7 *matchVc = QX9_GCRtcMatchViewController_MY7.new;
                    matchVc.matchType = GCCallTypeAudioMatch;
                    matchVc.delegate = self;
                    [GoChat.currentVc.navigationController pushViewController:matchVc animated:YES];
                    self.matchVc = matchVc;
                    self.vm = [QX9_GCRtcViewModel_MY7 matchModelWithCallType:GCCallTypeAudioMatch];
                    [self startMatching];
                }] makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRtcInfo.class] getMatchInfo:GCCallTypeAudioMatch];
            } callType:GCCallTypeAudioMatch hideWhenTouchBtn:YES];
        }
            break;
    }
}

/// 发起视频速配
- (void)startVideoMatch {
    // 正在语聊房中
    if (GCRoomModuleService.currentRoomVc) {
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:@"你当前正在语聊房内，现在进入视频速配将离开语聊房" leftTitle:@"取消" leftAction:nil rightTitle:@"确认离开并拨打" rightAction:^(MWAlerter *alerter) {
            // 离开房间并拨打
            [GCRoomModuleService leaveRoom:(GCLeaveRoomOptionDefault)];
            [self startVideoMatch];
        } hideWhenTouchOutside:NO];
        maker.style.btnAxis = MWAlerterBtnConstraintAxisVerticalRight;
        [MWAlerter alertMaker:maker];
        return;
    }
    switch (self.vm.callType) {
            
            // 语音通话中，不进行匹配
        case GCCallTypeAudio:
        case GCCallTypeAudioEnergy:
            MWToast.showMsg(GCKey_AudioCallingTip);
            return;
            
            // 视频通话中，不进行匹配
        case GCCallTypeVideo:
        case GCCallTypeVideoRecommend:
        case GCCallTypeVideoEnergy:
            MWToast.showMsg(GCKey_VideoCallingTip);
            return;

            // 语音速配
        case GCCallTypeAudioMatch:
            MWToast.showMsg(self.vm.matchStatus == GCRtcMatchStatusSuccess ? GCKey_AudioMatchTip : GCKey_AudioMatchingTip);
            return;

            // 视频速配
        case GCCallTypeVideoMatch: {
            if (self.vm.matchStatus == GCRtcMatchStatusSuccess) {
                // 已经匹配成功，则进入通话页面
                [self animateToCallView];
            } else {
                // 未匹配成功，则进入匹配等待页面
                QX9_GCRtcMatchViewController_MY7 *matchVc = QX9_GCRtcMatchViewController_MY7.new;
                matchVc.matchType = GCCallTypeVideoMatch;
                matchVc.delegate = self;
                [GoChat.currentVc.navigationController pushViewController:matchVc animated:YES];
                self.matchVc = matchVc;
                self.vm.matchStatus = GCRtcMatchStatusMatching;
            }
        }
            break;
            
            // 获取匹配信息，进行条件判断
        default: {
            // 请求权限
            [self requestPermissions:^(BOOL granted, BOOL open) {
                if (!granted) return;
                // 获取通话信息
                [[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
                    
                    GCRtcInfo *data = response.data;
                    // 判断是否通过真人认证
                    if (data.realAuthSwitch && !data.isRealAuth) {
                        [MWAlerter alertTitle:@"提示" msg:@"需要真人认证才可以开始视频速配哦~" leftTitle:@"放弃" leftAction:nil rightTitle:@"去真人认证" rightAction:^(MWAlerter *alerter) {
                            [GoChat.currentVc.navigationController pushViewController:GCMineModuleService.getRealAuthViewController animated:YES];
                        } hideWhenTouchOutside:YES];
                        return;
                    }
                    GCUserModel *user = MWCache.user;
                    if (user.gender == GCGenderTypeFemale) {
                        // 女性，判断语音签名
                        if (data.voiceSignSwitch && !data.isVoiceSign) {
                            [MWAlerter alertTitle:@"提示" msg:@"需要完善语音签名才可以开始视频速配哦~" leftTitle:@"放弃" leftAction:nil rightTitle:@"去录制" rightAction:^(MWAlerter *alerter) {
                                [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
                                    if (!isReview) {
                                        //语音
                                        [GoChat.currentVc.navigationController pushViewController:GCMineModuleService.getVoiceSignatureViewController animated:YES];
                                    }
                                    
                                }];
                              
                            } hideWhenTouchOutside:YES];
                            return;
                        }
                    } else {
                        if(data.useFake){
                            
                        }else{
                            // 男性，判断余额
                            if (data.localCoin < data.audioCoin) {
                                
                                [self alertBalanceNotEnoughWithFrontPage:@"视频速配" isFake:data.useFake entrance:GCRtcEntranceVideoMatch];
                                return;
                            }
                        }
                        
                    }
                    
                    QX9_GCRtcMatchViewController_MY7 *matchVc = QX9_GCRtcMatchViewController_MY7.new;
                    matchVc.matchType = GCCallTypeVideoMatch;
                    matchVc.delegate = self;
                    [GoChat.currentVc.navigationController pushViewController:matchVc animated:YES];
                    self.matchVc = matchVc;
                    self.vm = [QX9_GCRtcViewModel_MY7 matchModelWithCallType:GCCallTypeVideoMatch];
                    [self startMatching];
                }] makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRtcInfo.class] getMatchInfo:GCCallTypeVideoMatch];
            } callType:GCCallTypeVideoMatch hideWhenTouchBtn:YES];
        }
            break;
    }
}


#pragma mark - 开始匹配
- (void)startMatching {
    
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSDictionary *dict = response.data;
            if(![dict isKindOfClass:[NSDictionary class]]){
                return;
            }
            NSString *channel = dict[@"channel"];
            self.vm.matchChannel = channel;
            
        } else {
            if (response.code == GCResponseCodeFailedLackCoin || response.code == GCResponseCodeFailedLackCoinTotal) {
                [self alertBalanceNotEnoughWithFrontPage:self.vm.displayCallType isFake:response.code == GCResponseCodeFailedLackCoinTotal entrance:self.vm.entrance];
            } else {
                MWToast.showMsg(GoChat.isSocketLoggedIn ? response.msg : @"网络异常，无法匹配");
            }
            [self.matchVc.navigationController popViewControllerAnimated:YES];
        }
    }] startMatch:self.vm.callType];
}


#pragma mark - 结束匹配
/// 结束语音匹配
- (void)endMatch {
    
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        
    }]endMatchWithChannel:self.vm.matchChannel] ;
    
    self.vm.matchStatus = GCRtcMatchStatusNone;
    self.vm = nil;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{

    });
}




#pragma mark - GCRtcMatchViewControllerDelegate
/// 退出匹配页面
- (void)exitActionOnMatchViewController:(QX9_GCRtcMatchViewController_MY7 *)matchVc isBackgroundMatch:(BOOL)isBackgroundMatch {

    if (isBackgroundMatch) {
        // 后台等待
        self.vm.matchStatus = GCRtcMatchStatusBackgroundMatching;
    } else {
        // 未匹配成功，则结束匹配
        if (self.vm.matchStatus != GCRtcMatchStatusSuccess) {
            [self endMatch];
        }
    }
    self.matchVc = nil;
}





@end
