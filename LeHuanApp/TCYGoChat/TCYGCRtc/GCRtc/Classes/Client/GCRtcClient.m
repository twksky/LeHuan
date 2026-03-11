//
//  GCRtcClient.m
//  GCRtc
//
//  Created by alfie on 2022/1/29.
//

#import "GCRtcClient.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <AFModule/AFDeviceObserver.h>
#import <AFBrowser/AFPlayerView.h>
#import <AVFoundation/AVFoundation.h>
#import "GCRtcClient+Extension.h"
#import "GCRtcClient+Message.h"
#import "GCRtcClient+Permission.h"
#import "GCRtcClient+Engine.h"
#import "GCRtcClient+CallDelegate.h"
#import "GCRtcClient+Notification.h"
#import "GCRtcClient+Timer.h"
#import "GCRtcClient+Match.h"
#import "GCRtcClient+Alerter.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "GCRtcClient+ReportEvent.h"

@implementation GCRtcClient

#pragma mark - Getter
/// 单例
+ (instancetype)defaultClient {
    static GCRtcClient *client;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        client = GCRtcClient.new;
        client.player = QX9_GCRtcPlayer_MY7.new;
        [client addNotifications];
    });
    return client;
}

/// 引擎类
- (QX9_GCRtcEngine_MY7 *)engine {
    if (!_engine) {
        _engine = QX9_GCRtcEngine_MY7.shareEngine;
        _engine.mode = self.vm.isAudio ? GCRtcEngineModeAudioCall : GCRtcEngineModeVideoCall;
        _engine.delegate = self;
        WeakSelf(self);
        _engine.endCallHandler = ^{
            [weakself endCall];
        };
       
    }
    return _engine;
}

/// 获取正在通话的类型，如果没有在通话，返回GCCallTypeNone
- (GCCallType)callType {
    return self.vm.callType;
}

/// 是否处于音视频通话中
- (BOOL)hasCall {
    if (!self.vm) return NO;
    return self.vm.status != GCCallStatusDefault;
}

/// 获取正在通话的对象Id，如果没有在通话，返回0
- (int64_t)remoteId {
    if (!self.vm) return 0;
    return self.vm.remote.user.userId;
}

/// 获取通话状态
- (GCCallStatus)callStatus {
    return self.vm.status;
}

/// 获取当前通话控制器是否为全屏状态，如果为浮窗或者没有在通话，则返回false
- (BOOL)isCallVcFullScreen {
    return self.callVc && !self.vm.isFloating;
}


#pragma mark - toast提示
- (void)toastMsg:(NSString *)message priority:(MWToastPriority)priority {
    MWToast.new.offset(CGPointMake(0, 140)).priority(priority).userInteractionEnabled(YES).duration(2).showMsg(message);
}


#pragma mark - 发起通话前的判断
/// 单聊音视频通话，发起之前的条件判断
- (void)startCallWithType:(GCCallType)callType remoteUserId:(int64_t)remoteUserId entrance:(GCRtcEntrance)entrance rtcInfo:(GCRtcInfo *)rtcInfo completion:(MWResponseBlock)completion {
    MWResponseModel *response = MWResponseModel.new;
    response.code = GCResponseCodeStartRtcResultFailed;
    self.showType = callType;

    // 判断是否已经存在通话，或匹配中
    switch (GCRtcClient.defaultClient.callType) {

            // 正在语音/语音能量通话
        case GCCallTypeAudio:
        case GCCallTypeAudioEnergy: {
            response.code = GCResponseCodeStartRtcResultRtcCallBusy;
            if (remoteUserId == self.vm.remote.user.userId && (callType == GCCallTypeAudio || callType == GCCallTypeAudioEnergy)) {
                [self animateToCallView];
            } else {
                MWToast.showMsg(GCKey_AudioCallingTip);
            }
            if (completion) completion(response);
            return;
        }
            
            // 正在视频/视频能量通话
        case GCCallTypeVideo:
        case GCCallTypeVideoRecommend:
        case GCCallTypeVideoEnergy: {
            response.code = GCResponseCodeStartRtcResultRtcCallBusy;
            if (remoteUserId == self.vm.remote.user.userId && (callType == GCCallTypeVideo || callType == GCCallTypeVideoEnergy || callType == GCCallTypeVideoRecommend)) {
                [self animateToCallView];
            } else {
                MWToast.showMsg(GCKey_VideoCallingTip);
            }
            if (completion) completion(response);
            return;
        }
            
            // 正在语音速配
        case GCCallTypeAudioMatch: {
            // 如果是同一个对象，直接弹出
//            if (remoteUserId == self.vm.remote.user.userId && [GCRtcViewModel isAudioCallType:callType]) {
//                [self animateToCallView];
//                if (completion) completion(response);
//                return;
//            }
            response.code = GCResponseCodeStartRtcResultRtcCallBusy;
            if (self.vm.matchStatus == GCRtcMatchStatusBackgroundMatching) {
                // 后台匹配，可以发起通话，并结束匹配
                [self endMatch];
                
                
                if (completion) completion(response);
                break;
            } else {
                // 非后台匹配中，或已匹配成功，此时不能发起通话，toast提示
                MWToast.showMsg(self.vm.matchStatus == GCRtcMatchStatusSuccess ? GCKey_AudioMatchTip : GCKey_AudioMatchingTip);
            }
            if (completion) completion(response);
            return;
        }

            // 正在视频速配
        case GCCallTypeVideoMatch: {
            // 如果是同一个对象，直接弹出
//            if (remoteUserId == self.vm.remote.user.userId && ![GCRtcViewModel isAudioCallType:callType]) {
//                [self animateToCallView];
//                if (completion) completion(response);
//                return;
//            }
            response.code = GCResponseCodeStartRtcResultRtcCallBusy;
            if (self.vm.matchStatus == GCRtcMatchStatusBackgroundMatching) {
                // 后台匹配，可以发起通话，并结束匹配
                [self endMatch];
                
                
                if (completion) completion(response);
                break;
            } else {
                // 非后台匹配中，或已匹配成功，此时不能发起通话，toast提示
                MWToast.showMsg(self.vm.matchStatus == GCRtcMatchStatusSuccess ? GCKey_VideoMatchTip : GCKey_VideoMatchingTip);
            }
            if (completion) completion(response);
            return;
        }

            // 没有在通话中，判断是否在语聊房中
        default: {
            // 正在语聊房中
            if (GCRoomModuleService.currentRoomVc) {
                NSString *title = (callType == GCCallTypeAudio || callType == GCCallTypeAudioMatch || callType == GCCallTypeAudioEnergy) ? @"语音" : @"视频";
                MWAlerterMaker *maker =[MWAlerterMaker alertTitle:@"提示" msg:[NSString stringWithFormat:@"你当前正在语聊房内，现在进入%@聊天将离开语聊房", title] leftTitle:@"取消" leftAction:nil rightTitle:@"确认离开并拨打" rightAction:^(MWAlerter *alerter) {
                    // 离开房间并拨打
                    [GCRoomModuleService leaveRoom:(GCLeaveRoomOptionDefault)];
                    [self startCallWithType:callType remoteUserId:remoteUserId entrance:entrance rtcInfo:rtcInfo completion:completion];
                } hideWhenTouchOutside:NO];
                maker.style.btnAxis = MWAlerterBtnConstraintAxisVerticalRight;
                [MWAlerter alertMaker:maker];
                return;
            }
        }
            break;
    }
    
    GCCallType startCallType = callType;
    if (callType == GCCallTypeAudioMatch) {
        startCallType = GCCallTypeAudio;
    } else if (callType == GCCallTypeVideoMatch) {
        startCallType = GCCallTypeVideo;
    }
    // 如果视频通话开关关闭 && ChatBar拨打，则不响应
    if (!MWCache.globalConfig.videoRtcSwitch && startCallType == GCCallTypeVideo && entrance == GCRtcEntranceChatBar) {
        response.code = GCResponseCodeStartRtcResultSwitchOff;
        if (completion) completion(response);
        return;
    }
    // 判断系统电话状态，通话中不发起
    if (AFDeviceObserver.hasCall) {
        MWToast.showMsg(@"电话通话中，请稍后再试");
        response.code = GCResponseCodeStartRtcResultSystemCallBusy;
        if (completion) completion(response);
        return;
    }
    
    // 判断网络状态
    if (!GCModuleService.isNetWorkReachable) {
        [MWAlerter alertTitle:@"当前网络不可用，无法通话，请检查您的网络设置" msg:nil leftTitle:@"我知道了" leftAction:nil rightTitle:nil rightAction:nil hideWhenTouchOutside:YES];
        response.code = GCResponseCodeNetworkUnavailable;
        if (completion) completion(response);
        return;
    }
    
    // 账号被封禁，提示用户
    if (MWCache.user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        response.code = GCResponseCodeStartRtcResultBanned;
        if (completion) completion(response);
        return;
    }
    
    // 检查参数是否合法
    if (remoteUserId <= 0) {
        MWToast.showMsg(@"通话异常，用户不存在");
        if (completion) completion(response);
        return;
    }
    
    // 取到RtcInfo之后继续判断音视频条件
    __block GCRtcInfo *info = rtcInfo;
    dispatch_block_t block = ^{
#ifdef DEBUG
//        if (MWCache.user.userId == 5944) {
//            // 发起通话
//            GCRtcViewModel *vm = [GCRtcViewModel callerModelWithCallType:startCallType remoteUserId:remoteUserId entrance:entrance rtcInfo:info];
//            [self startCall:vm];
//            response.code = GCResponseCodeSuccess;
//            if (completion) completion(response);
//            return;
//        }
#endif
        // 对方被封禁
        if (info.isRemoteBanned) {
            MWToast.showMsg([NSString stringWithFormat:@"对方已被封禁，暂时无法%@通话哦", startCallType == GCCallTypeAudio ? @"语音" : @"视频"]);
            response.code = GCResponseCodeStartRtcResultBanned;
            if (completion) completion(response);
            return;
        }
        // 被对方拉黑
        if (info.isRemoteBlock) {
            MWToast.showMsg(@"发送失败，对方已将您拉黑");
            [GCIMModuleService sendBlockTipsMessageToUser:remoteUserId blockFromLocal:NO];
            response.code = GCResponseCodeStartRtcResultBlock;
            if (completion) completion(response);
            return;
        }
        // 被我拉黑
        if (info.isLocalBlock) {
            MWToast.showMsg(@"发送失败，您已将对方拉黑");
            [GCIMModuleService sendBlockTipsMessageToUser:remoteUserId blockFromLocal:YES];
            response.code = GCResponseCodeStartRtcResultBlock;
            if (completion) completion(response);
            return;
        }
        // 推荐视频，判断对方是否在线
        if ([QX9_GCRtcViewModel_MY7 isRecommendCallType:callType]) {
            // 对方不在线，弹窗提示
            if (!info.isRemoteOnline) {
                response.code = GCResponseCodeStartRtcResultRemoteOffLine;
                if (completion) completion(response);
                [self alertRemoteOffline:remoteUserId];
                return;
            }
        }
        // 非推荐视频的判断
        else {
            // 免打扰
            BOOL isMute = [QX9_GCRtcViewModel_MY7 isAudioCallType:callType] ? info.audioMute : info.videoMute;
            if (isMute) {
                if ([QX9_GCRtcViewModel_MY7 isChatEntrance:entrance]) {
                    [GCIMModuleService sendRtcMuteTipsMessageToRemoteUser:remoteUserId];
                } else {
                    MWToast.showMsg(@"对方设置了不接受呼叫，先送个礼物吧~");
                }
                response.code = GCResponseCodeStartRtcResultMute;
                if (completion) completion(response);
                return;
            }
            
            // 亲密度不足
    //        if (info.intimacy < info.callIntimacy) {
    //            response.code = GCResponseCodeStartRtcResultIntimacyNotEnough;
    //            if (completion) completion(response);
    //            [MWAlerter alertTitle:@"温馨提示" msg:[NSString stringWithFormat:@"亲密度达到%.1f℃才能解锁%@，文字聊和送礼物可提高亲密度", info.callIntimacy/100.0, startCallType == GCCallTypeAudio ? @"语音通话" : @"视频通话"] leftTitle:@"送礼物" leftAction:^(MWAlerter *alerter) {
    //                MWResponseModel *response = MWResponseModel.new;
    //                response.code = GCResponseCodeOperationSendGift;
    //                if (completion) completion(response);
    //            } rightTitle:@"文字聊" rightAction:^(MWAlerter *alerter) {
    //                MWResponseModel *response = MWResponseModel.new;
    //                response.code = GCResponseCodeOperationTextChat;
    //                if (completion) completion(response);
    //            } hideWhenTouchOutside:YES];
    //            return;
    //        }
        }

        // 余额/能量 判断
        switch (callType) {
                // 语音通话
            case GCCallTypeAudio:
            case GCCallTypeAudioMatch: {
                // 语音通话余额不足
                if (/**!info.isGuardEachOther && **/MWCache.user.isMale && !info.isAudioIntimacyFree && info.localCoin < info.audioCoin) {
//                    [self alertBalanceNotEnoughWithFrontPage:@"语音聊天" isFake:info.useFake entrance:entrance];
//                    response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
//
//                    if (completion) completion(response);
//                    return;
                    
                    
                    if(!info.useFake){
                        [self alertBalanceNotEnoughWithFrontPage:@"语音聊天" isFake:info.useFake entrance:entrance];
                        response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
                        if (completion) completion(response);
                        return;
                    }

                }
            }
                break;
                
                // 语音能量通话
            case GCCallTypeAudioEnergy: {
                // 语音通话能量不足
                if (/**!info.isGuardEachOther && **/MWCache.user.isMale && !info.isAudioIntimacyFree && info.localEnergy < info.audioEnergy) {
                    MWToast.showMsg(@"能量不足，快去使用罗盘充能吧~");
                    response.code = GCResponseCodeStartRtcResultEnergyNotEnough;
                    if (completion) completion(response);
                    return;
                }
            }
                break;
                
                // 视频通话
            case GCCallTypeVideo:
            case GCCallTypeVideoMatch: {

                // 男性才弹窗 视频通话余额不足
                if (/**!info.isGuardEachOther && **/ MWCache.user.isMale && !info.isVideoIntimacyFree && info.localCoin < info.videoCoin) {
                    
                    /**以前的逻辑
                    [self alertBalanceNotEnoughWithFrontPage:@"视频聊天" isFake:info.useFake entrance:GCRtcEntranceVideoRecommend_NotEnough];
                     response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
                    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 callerModelWithCallType:startCallType remoteUserId:remoteUserId entrance:entrance rtcInfo:info];
                    [self startCall:vm completion:completion];
                  
                    if (completion) completion(response);
                    */
                    
                    /**
                    WeakSelf(self)
                    [self fake_alertBalanceNotEnoughWithFrontPage:@"视频聊天" isFake:info.useFake completion:^(BOOL isSuccess, NSString * _Nullable error) {
                        if(isSuccess) [weakself videoChatRechargeSuccess];
                    }];*/
                    
                   
//                    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 callerModelWithCallType:startCallType remoteUserId:remoteUserId entrance:entrance rtcInfo:info];
//                    [self fake_startCall:vm completion:completion];
                    if(!info.useFake){
                        [self alertBalanceNotEnoughWithFrontPage:@"视频聊天" isFake:info.useFake entrance:entrance];
                        response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
                        if (completion) completion(response);
                        return;
                    }
                    
                    
                    
                }
            }
                break;
                
                // 视频推荐通话
            case GCCallTypeVideoRecommend: {
                // 视频推荐通话余额不足
               /// if (MWCache.user.isMale && info.localCoin < info.videoRecommendCoin)
                if (MWCache.user.isMale && info.localCoin < info.videoCoin){
                    
                    /**以前的逻辑
                    [self alertBalanceNotEnoughWithFrontPage:@"视频聊天" isFake:info.useFake entrance:GCRtcEntranceVideoRecommend_NotEnough];
                    response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
                    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 callerModelWithCallType:startCallType remoteUserId:remoteUserId entrance:entrance rtcInfo:info];
                    [self startCall:vm completion:completion]
                     if (completion) completion(response);
                    */
                    
                    /**
                     WeakSelf(self)
                     [self fake_alertBalanceNotEnoughWithFrontPage:@"视频聊天" isFake:info.useFake completion:^(BOOL isSuccess, NSString * _Nullable error) {
                         if(isSuccess) [weakself videoChatRechargeSuccess];
                     }];
                     */
                    
                    
//                    QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 callerModelWithCallType:startCallType remoteUserId:remoteUserId entrance:entrance rtcInfo:info];
//                    [self fake_startCall:vm completion:completion];
                    if(!info.useFake){
                        [self alertBalanceNotEnoughWithFrontPage:@"语音聊天" isFake:info.useFake entrance:entrance];
                        response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
                        if (completion) completion(response);
                        return;
                    }
                    
                }
            }
                break;
                
                // 视频能量通话
            case GCCallTypeVideoEnergy: {
                // 视频通话能量不足
                if (/**!info.isGuardEachOther && **/ !info.isVideoIntimacyFree && info.localEnergy < info.videoEnergy) {
                    MWToast.showMsg(@"能量不足，快去使用罗盘充能吧~");
                    response.code = GCResponseCodeStartRtcResultEnergyNotEnough;
                    if (completion) completion(response);
                    return;
                }
            }
                break;

            default:
                response.code = GCResponseCodeStartRtcResultUnknownType;
                if (completion) completion(response);
                return;
        }
        // 发起通话
        QX9_GCRtcViewModel_MY7 *vm = [QX9_GCRtcViewModel_MY7 callerModelWithCallType:startCallType remoteUserId:remoteUserId entrance:entrance rtcInfo:info];
        [self startCall:vm completion:completion];
    };
    
    // 外部已经拿到info，就直接走Block
    if (info) {
        block();
        return;
    }
    
    // 如果info为空，需要请求接口，实时获取
    [[[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        // 展示音视频的弹窗
        info = response.data;
        block();
    }] makeFailureHandler:^(MWResponseModel *response) {
        if (completion) completion(response);
    }] makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRtcInfo.class] getRtcInfo:remoteUserId];
}


#pragma mark - 发起通话
- (void)startCall:(QX9_GCRtcViewModel_MY7 *)vm completion:(MWResponseBlock)completion {
    MWLog(@"-------------------------- 发起通话 --------------------------");
    self.vm = vm;
    // 呼叫方发起通话
    MWResponseModel *response = MWResponseModel.new;
    if (vm.local.isCaller) {
        // 先请求权限，再创建房间
        [self requestPermissions:^(BOOL granted, BOOL open) {
            if (!granted) {
                self.vm = nil;
                response.code = GCResponseCodeStartRtcResultNoPermission;
                if (completion) completion(response);
                return;
            }
            [self createRoom:completion];
            // 视频通话，移动网络环境提示
//            if (!vm.callType.isAudio && GoChat.isWWAN) {
//                [MWAlerter alertTitle:nil msg:@"在移动网络环境下会影响视频通话质量，并产生手机流量，确定继续？" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
//                    self.vm = nil;
//                } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
//                    [self createRoom];
//                } hideWhenTouchOutside:NO];
//            } else {
//                [self createRoom];
//            }
        } callType:self.vm.callType hideWhenTouchBtn:YES];
    }

    // 被呼叫方收到通话，先弹出通话页面，再请求权限
    else {
        // 如果视频通话开关关闭，则不响应
//        if (!MWCache.globalConfig.videoRtcSwitch && vm.callType == GCCallTypeVideo) {
//            self.vm = nil;
//            return;
//        }
        response.code = GCResponseCodeSuccess;
        if (completion) completion(response);
        // 如果正在语聊房中，先离开当前的声网房间，重新初始化为音视频通话的引擎
        // 通话结束后，再重新恢复语聊房的声网引擎
        if (GCRoomModuleService.currentRoomVc) {
            [GCRoomModuleService leaveRoom:GCLeaveRoomOptionEngineRoom];
        }
        [self showCallVc];
    }
}


#pragma mark - 新版视频速配逻辑
- (void)startMatchCallVc:(QX9_GCRtcViewModel_MY7 *)vm completion:(MWResponseBlock)completion
{
    self.vm = vm;
    MWLog(@"-------------------------- 发起视频匹配通话 --------------------------");
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(receiveTerminationMatch) name:GCNotification_DidReceivedTerminationMatch object:nil];
    
   // response.code = GCResponseCodeSuccess;
    [self showCallVc];
    
    
}

- (void)receiveTerminationMatch
{
    [self endCallMatchFake];
    [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_DidReceivedTerminationMatch object:nil];
}


#pragma mark - 创建房间
//- (void)createOldRoom:(MWResponseBlock)completion {
//    MWResponseModel *responseModel = MWResponseModel.new;
//    // 创建房间
//    [[[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
//
//        // 创建成功，发送邀请消息给对方
//        self.vm.channel = response.data;
//        [self sendMessageWithEvent:GCRtcEventInvite];
//        [self showCallVc];
//        responseModel.code = GCResponseCodeSuccess;
//        if (completion) completion(responseModel);
//
//    }] makeFailureHandler:^(MWResponseModel *response) {
//
//        responseModel.code = GCResponseCodeStartRtcResultCreateRoomFailed;
//        if(response.code==803){
//            [self alertBalanceNotEnoughWithFrontPage:self.vm.displayCallType isFake:self.vm.endCode == GCResponseCodeFailedLackCoinTotal entrance:self.vm.entrance];
//        }
//
//        if (completion) completion(responseModel);
//        self.vm = nil;
//        // 不是好友 黑名单 等情况不需要给对方发送消息
//        //       if (response.code >= MWErrorCallNotFriend && response.code <= MWErrorCallBlacklisted) {
//        //           [MOAlerter alertWithMessage:response.msg ?: @"" confirmTitle:MOLocalizedString(@"我知道了")];
//        //       } else {
//        //           MWToast.new.show(response.msg ?: MOLocalizedString(@"请求超时，请稍后再试"));
//        //       }
//    }] makeHudOption:(MWProgressHudOptionOnlyHud)] makeDataClass:QX9_GCRtcChannelModel_MY7.class] createAgoraRoom:self.vm.remote.user.userId callType:self.vm.callType];
//}


- (void)createRoom:(MWResponseBlock)completion {
    MWResponseModel *responseModel = MWResponseModel.new;
    
    NSInteger sourceType = [self getRtcSourceType:self.vm.entrance];
    
    // 创建房间
    [[[[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        
        // 创建成功，发送邀请消息给对方
        self.vm.channel = response.data;
        [self sendMessageWithEvent:GCRtcEventInvite];
        [self showCallVc];
        responseModel.code = GCResponseCodeSuccess;
        if (completion) completion(responseModel);

    }] makeFailureHandler:^(MWResponseModel *response) {
        
        responseModel.code = GCResponseCodeStartRtcResultCreateRoomFailed;
        if(response.code==803){
            [self alertBalanceNotEnoughWithFrontPage:self.vm.displayCallType isFake:self.vm.endCode == GCResponseCodeFailedLackCoinTotal entrance:self.vm.entrance];
        }
        if (completion) completion(responseModel);
        self.vm = nil;
        if (response.msg.length>0) {
            MWToast.showMsg(response.msg);
        }
    }] makeHudOption:(MWProgressHudOptionOnlyHud)] makeDataClass:QX9_GCRtcChannelModel_MY7.class] createAgoraRoom:self.vm.remote.user.userId callType:self.vm.callType sourceType:sourceType];
}

- (NSInteger)getRtcSourceType:(GCRtcEntrance)entrance
{
    GCRtcCallSourceType sourceType = GCRtcCallSourceType_Other;
    
    
    switch (entrance) {
        case GCRtcEntranceCell:
        case GCRtcEntranceChatBar:
        case GCRtcEntranceTips:
        case GCRtcEntranceInvitation:
        {
            sourceType = GCRtcCallSourceType_Private;
        }
            break;
            
        case GCRtcEntranceAppMainHome:
            sourceType = GCRtcCallSourceType_HomeNear;
            break;
            
        case GCRtcEntranceDate:
            sourceType = GCRtcCallSourceType_Date;
            break;
            
        case GCRtcEntranceAudioMatch:
            
            sourceType = GCRtcCallSourceType_AudioMatch;
            break;
            
        case GCRtcEntranceVideoMatch:
            
            sourceType = GCRtcCallSourceType_VideoMatch;
            break;
            
        case GCRtcEntranceUserInfoVideo:
            sourceType = GCRtcCallSourceType_PersonHomePage;
            break;
            
        case GCRtcEntranceVideoRecommend:
            sourceType = GCRtcCallSourceType_VideoRecommond;
            break;
            
        case GCRtcEntranceVideoListShow:
            sourceType = GCRtcCallSourceType_VideoShow;
            break;
            
        default:
            sourceType = GCRtcCallSourceType_Other;
            break;
    }
    return sourceType;
}

#pragma mark - 通话控制器


- (void)showCallVc{
    [self showCallVc_Final];
}

// 弹出通话控制器
- (void)showCallVc_Final {
    // 如果是视频通话，请求对方的视频信息，并在接通前展示在通话页面上
    if (!self.vm.isAudio) {
        //__weak typeof(self) weakSelf = self;
        // 视频秀数据从缓存中获取
        /*
        [[self.api makeSuccessHandler:^(MWResponseModel *response) {
                    
            weakSelf.vm.remote.video = response.data;
            
        }] getVideoRecommendInfoWithUserId:self.vm.remote.user.userId useCache:NO];
         */
    }
    // 每次都重新初始化声网引擎，避免和语聊房的引擎混乱
    _engine = nil;
    if (self.callVc) MWLog(@"-------------------------- CallVc异常 --------------------------");
    // 播放铃声
    self.player.vm = self.vm;
    [self.player startCall];
    // 发送通知
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RtcCallStart object:nil];
    // 暂停外部的视频播放
    [AFPlayerView pauseAllPlayer:(AFPlayerPauseAllReasonByOther)];
    [MWAudioPlayer stop];
    // 重置参数
    self.vm.connectTime = 0;
    // 启动定时器
    if (!self.timer.isValid) {
        [self.timer fire];
    }
    // 弹出控制器
    QX9_GCCallViewController_MY7 *callVc = [QX9_GCCallViewController_MY7 callWithViewModel:self.vm delegate:self];
    self.callVc = callVc;
    // 获取当前控制器
    UIViewController *currentVc = GoChat.currentVc;
    // 收起键盘防止页面被键盘遮挡
    [currentVc.view endEditing:YES];
    [callVc present:(GCPresentStyleDefault) completion:^{
        if (!self.vm) {
            NSLog(@"-------------------------- 【RtcVM异常】showcallVc后马上被释放了 --------------------------");
            return;
        }
        if (self.vm.local.isCaller) {
            if (self.vm.isAudio) {
                [self enableMicrophone:self.vm.local.microphoneEnable];
                [self enableSpeaker:self.vm.local.speakerEnable];
                [self enableProximityMonitoring:YES];
            } else {
                [self.engine startLocalView_old:callVc.callView.localView];
                [self enableCamera:self.vm.local.cameraEnable];
                if (self.vm.isMatch) {
                    // 视频速配通话需要等初始化本地相机后再加入，否则会引起死锁问题
                    [self.engine joinRoom:self.vm.channel.roomId token:self.vm.channel.token userId:self.vm.local.user.userId remoteView:callVc.callView.remoteView];
                }
            }
        } else {
            // 被呼叫方 请求权限
            [self requestPermissions:^(BOOL granted, BOOL open) {
                if (!granted && !open) [self endCall:GCRtcEventReject isEndder:YES];
                    // 视频通话，非Wifi环境流量提示
    //                if (!self.vm.isAudio && GoChat.isWWAN) {
    //                    [MWAlerter alertTitle:nil msg:@"在移动网络环境下会影响视频通话质量，并产生手机流量，确定继续？" leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
    //                        [self endCall:GCRtcEventReject isEndder:YES];
    //                    } rightTitle:@"确定" rightAction:nil hideWhenTouchOutside:NO];
    //                }
                if (self.vm.isAudio) {
                    [self enableMicrophone:self.vm.local.microphoneEnable];
                    [self enableSpeaker:self.vm.local.speakerEnable];
                    [self enableProximityMonitoring:YES];
                } else {

                    [self.engine startLocalView_old:callVc.callView.localView];
                    [self enableCamera:self.vm.local.cameraEnable];
                    if (self.vm.isMatch) {
                        // 视频速配通话需要等初始化本地相机后再加入，否则会引起死锁问题
                        [self.engine joinRoom:self.vm.channel.roomId token:self.vm.channel.token userId:self.vm.local.user.userId remoteView:callVc.callView.remoteView];
                    }
                }
            } callType:self.vm.callType hideWhenTouchBtn:NO];
        }
    }];
}

/// 如果正在通话且控制器处于全屏状态，将控制器收起到浮窗
- (void)animateCallVcToFloatView {
    if (self.isCallVcFullScreen) [self animateToFloatView];
}


// 真正进入房间才获取倒计时时间
- (void)requestRtcCountDownInfo:(void(^)(void))completion
{
    int64_t targetId = self.vm.remote.user.userId;
    
    WeakSelf(self);
    [[[[GCApi.new makeHudOption:MWProgressHudOptionOnlyMessage] makeDataClass:QX9_GCRtcCountDownInfo_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if(!response.isSuccess){
            !completion ?: completion();
            return;
        }
        self.vm.countdownInfo = (QX9_GCRtcCountDownInfo_MY7 *)response.data;
        
        !completion ?: completion();
            
    }]getRtcCountDownInfo:targetId callType:self.vm.callType];
}

#pragma mark - 双方都加入房间成功，开始通话
- (void)joinedRoomSuccess {
    if (self.vm.local.isJoinRoom &&
        self.vm.remote.isJoinRoom &&
        self.vm.status != GCCallStatusCalling) {
        self.vm.connectSuccess = YES;
        self.vm.replyTime = 0;

        if (!self.vm.isAudio) {
//            self.vm.localViewState = GCVideoViewStateSmallScreen;
            if (!self.vm.local.cameraEnable) {
                // 这个方法给安卓使用，安卓直接使用SDK回调获取摄像头状态
                // 如果连接成功时摄像头是关闭的，需要打开再次关闭，否则对方收不到自己关闭摄像头的回调
                [self enableCamera:YES];
                [self enableCamera:NO];
                // iOS SDK的摄像头回调有bug，需要发送事件来获取摄像头状态
                [self sendMessageWithEvent:(GCRtcEventCameraStatus)];
            }
        }
        
        WeakSelf(self);
        [self requestRtcCountDownInfo:^{
            StrongSelf(self);
            
            self.vm.status = GCCallStatusCalling;
            self.vm.callTime = 0;
            [self.timer fire];
    //        MWLogCategory(MOLogCategoryRtc, @"双方都加入房间成功，通话开始：%@", [self.vm yy_modelToJSONObject]);
            // 通话发起方，告诉服务端开始计费
            
            if (self.vm.local.isCaller) {
                
                [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
                          
                    if (response.isSuccess) {
                        // 请求成功，记录RtcId
                        self.vm.channel.rtcId = [[response.data valueForKey:@"id"] longLongValue];
                    } else {
                        // 计费失败，则挂断
                        [self endCall:(GCRtcEventArrearages) isEndder:YES];
                    }
                }] startRtc:self.vm.remote.user.userId callType:self.vm.callType roomId:self.vm.channel.roomId];
            }
            
        }];
        
        
    }
}


#pragma mark - 结束通话
/// 结束当前通话
- (void)endCall {
    switch (self.vm.callType) {
        case GCCallTypeAudio:
        case GCCallTypeAudioEnergy:
        case GCCallTypeVideo:
        case GCCallTypeVideoRecommend:
        case GCCallTypeVideoEnergy:
            [self endCall:(GCRtcEventHangup) isEndder:YES];
            break;
            
        case GCCallTypeAudioMatch:
        case GCCallTypeVideoMatch:
            if (self.vm.matchStatus == GCRtcMatchStatusSuccess) {
                [self endCall:(GCRtcEventHangup) isEndder:YES];
            } else {
                [self endMatch];
               
                
                [self.matchVc.navigationController popViewControllerAnimated:YES];
            }
            break;
        default:
            break;
    }
    
}



// 主动挂断调用这个接口获取数据
- (void)requestEndPointAndiIntimacy:(void(^)(void))completion
{
    NSString *roomId = self.vm.channel.roomId;
    
    WeakSelf(self);
    [[[GCApi.new makeDataClass:GCRtcMessageContent.class] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(response.isSuccess){
            GCRtcMessageContent *responsModel = (GCRtcMessageContent *)response.data;
            weakself.vm.intimacy = responsModel.intimacy;
            weakself.vm.point = responsModel.point;
        }
        !completion ?: completion();
        
    }]requestRtcPointAndIntimacy:roomId];
    
    
}

- (void)reportCommonEventWithEndCall:(GCRtcEvent)event
{
    // 通话时长埋点
     if(event == GCRtcEventHangup){
         [self reportVideoTimeEvent];
     }else if (event == GCRtcEventNoResponse){
         [self reportNoResponseEvent];
     }
}

- (void)endCall:(GCRtcEvent)event isEndder:(BOOL)isEndder
{
    [self reportCommonEventWithEndCall:event];
    WeakSelf(self);

    int64_t rtcid = weakself.vm.channel.rtcId;
    NSString *roomId = weakself.vm.channel.roomId;
    if (!rtcid){
        rtcid = 0;
    }
    if (!roomId){
        roomId = @"";
    }
    [[[[[GCApi new] makeParameters:@{@"id":@(rtcid),@"room":roomId,@"hangup":@(isEndder)}] makeSuccessHandler:^(MWResponseModel *response) {
        
    }] makeReqOp:(GCReqOp_RtcEnd)] SOCKET];
    
    
    [self requestEndPointAndiIntimacy:^{
        [weakself endCallOld:event isEndder:isEndder];
    }];
    
}





/// 结束通话
- (void)endCallOld:(GCRtcEvent)event isEndder:(BOOL)isEndder {

    MWLog(@"-------------------------- 通话结束 --------------------------");
    if (!self.hasCall) {
        UIViewController *currentVc = GoChat.currentVc;
        if ([currentVc isKindOfClass:QX9_GCCallViewController_MY7.class]) {
            [currentVc dismissViewControllerAnimated:YES completion:nil];
        }
        return;
    }
    GCCallStatus status = self.vm.status;
    self.vm.status = GCCallStatusFinished;
    self.vm.local.endReason = event;
    self.vm.local.isEndder = isEndder;
    // 统计时长
    if (self.vm.endTime <= 0) self.vm.endTime = ServerTimestamp;
    if (self.vm.startTime > 0) self.vm.callTime = self.vm.endTime - self.vm.startTime;
    [self reportCallTime];
    // 销毁定时器
    if(_timer){
        [self.timer invalidate];
    }
   
    // 离开房间
    if(_engine){
        [_engine leaveRoom];
    }
   
    // 播放挂断语音 + 震动提示
    if(_player){
        [self.player endCall];
    }
   
    // 如果是因为自己的原因导致通话结束，需要发送结束消息给对方
    if (self.vm.local.isEndder) {
        [self sendMessageWithEvent:event];

        // 发起方统计漏接情况并上报，需要超过20秒未接听
        if (self.vm.local.isCaller && (status < GCCallStatusConnecting && self.vm.replyTime >= NoReplyToastInterval)) {
            [GCApi.new eventReportWithEvent:(GCEventType_call_audio_busy) targetId:self.vm.remote.user.userId];
        }
    }
    
    // 通话发起方，告诉服务端停止计费
    if (self.vm.local.isCaller && self.vm.channel.rtcId > 0) {
        [GCApi.new endRtc:self.vm.channel.rtcId];
    }
    // 移除传感器监听
    if (self.vm.isAudio) {
        [self enableProximityMonitoring:NO];
    }
    // 销毁 控制器 和 vm
    [self.callVc dismiss:(GCDismissStyleAlpha) completion:^{
        // 这里不需要调用stopLocalView，现在释放音视频的时候会自动stopLocalView
//        [GCRtcEngine stopLocalView];
    }];
    self.callVc = nil;
    // 违规通知，弹窗提示
    if (event == GCRtcEventIllegally) {
        [self alertIllegally];
    }
    
    
    if(event == GCRtcEventArrearages && MWCache.user.gender == GCGenderTypeMale){
        [self alertBalanceNotEnoughWithFrontPage:self.vm.displayCallType isFake:self.vm.endCode == GCResponseCodeFailedLackCoinTotal entrance:self.vm.entrance];
    }

    
    // 音视频速配
    if (self.vm.matchStatus != GCRtcMatchStatusNone) {
        if (event == GCRtcEventArrearages) {
            // 如果是因为余额不足，弹窗提示，并退出匹配
            if (self.matchVc) {
                [self.matchVc.navigationController popViewControllerAnimated:NO];
            }
            self.vm.matchStatus = GCRtcMatchStatusNone;
            self.vm = nil;
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RtcCallEnd object:nil];
            if (MWCache.user.gender == GCGenderTypeMale) {
                // 男性用户弹出充值弹窗
//                [self alertBalanceNotEnoughWithFrontPage:self.vm.displayCallType isFake:self.vm.endCode == GCResponseCodeFailedLackCoinTotal entrance:self.vm.entrance];
            }
            _engine = nil;
        } else {
            // 音视频速配 && 停留在速配页面 && 不在后台 则继续匹配
            if (self.matchVc && UIApplication.sharedApplication.applicationState != UIApplicationStateBackground) {
                self.vm = [QX9_GCRtcViewModel_MY7 matchModelWithCallType:self.vm.callType];
                [self startMatching];
            } else {
                self.vm.matchStatus = GCRtcMatchStatusNone;
                self.vm = nil;
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RtcCallEnd object:nil];
                _engine = nil;
            }
        }

    } else {
        // 非速配通话
        if (event == GCRtcEventBusy) {
            // 推荐通话中，对方忙线，需要弹窗
            if (!isEndder && self.vm.isRecommend) {
                [self alertRemoteBusy:self.vm.remote.user.userId];
            }
        } else if (event == GCRtcEventArrearages) {
            // 余额不足
            if (self.vm.isEnergy) {
                [self toastMsg:@"能量不足，快去使用罗盘充能吧~" priority:(MWToastPriorityMedium)];
//                [self toastMsg:self.vm.isEnergy ? @"能量不足，快去使用罗盘充能吧~" : @"当前余额不足，通话结束" priority:(MWToastPriorityMedium)];
            } else {
                
//                if (MWCache.user.isMale) {
//                    [self alertBalanceNotEnoughWithFrontPage:self.vm.displayCallType isFake:self.vm.endCode == GCResponseCodeFailedLackCoinTotal entrance:self.vm.entrance];
//                }
            
            }
        }
        self.vm = nil;
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_RtcCallEnd object:nil];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_UpdateRtcCallList object:nil];
        _engine = nil;
    }
    // 隐藏弹窗
    [MWAlerter hideAlerterId:GCAlerterId_RoomRtcBusyTip];
    // 恢复播放
    [AFPlayerView resumeAllPlayer];
    
    // 移除通知成功通知
    //[NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_RechargeSuccess object:nil];
}



- (void)endCallMatchFake
{
    self.vm.status = GCCallStatusFinished;
    // 销毁定时器
    if(_timer){
        [self.timer invalidate];
    }
   
    // 离开房间
    if(_engine){
        [_engine leaveRoom];
    }
   
    // 播放挂断语音 + 震动提示
    if(_player){
        [self.player endCall];
    }
    // 销毁 控制器 和 vm
    [self.callVc dismiss:(GCDismissStyleAlpha) completion:^{
    }];
    self.callVc = nil;
    
    self.vm = nil;
}

#pragma mark - 余额不足逻辑处理

// 现在需要修改逻辑为，余额不足的时候的时候需要在视频页面弹出充值界面
- (void)fake_startCall:(QX9_GCRtcViewModel_MY7 *)vm completion:(MWResponseBlock)completion {
    MWLog(@"-------------------------- 发起fake通话 --------------------------");
    [self addFakeCallNotification];
    self.vm = vm;
   
    MWResponseModel *response = MWResponseModel.new;
    if (!vm.local.isCaller) {
        response.code = GCResponseCodeStartRtcResultBalanceNotEnough;
        if (completion) completion(response);
        return;
        
    }
    
    WeakSelf(self)
    // 先请求权限，再创建房间
    [self requestPermissions:^(BOOL granted, BOOL open) {
        if (!granted) {
            self.vm = nil;
            response.code = GCResponseCodeStartRtcResultNoPermission;
            if (completion) completion(response);
            return;
        }
        //[weakself fake_createRoom:completion];
        [weakself showCallVc];
        

    } callType:self.vm.callType hideWhenTouchBtn:YES];
}



#pragma mark - 通知处理

- (void)addFakeCallNotification
{
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(receiveCloseRechargeAlert) name:GCNotification_CloseVideoChatBalanceNotEnough object:nil];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(videoChatRechargeSuccess:) name:GCNotification_RechargeSuccess object:nil];
}

- (void)removeFakeCallNotification
{
    [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_CloseVideoChatBalanceNotEnough object:nil];
    [NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_RechargeSuccess object:nil];
}


- (void)videoChatRechargeSuccess:(NSNotification *)note
{
   
    NSDictionary *dict = note.object;
    NSInteger  type = [dict[@"type"] intValue];
    if(type != GCRechargeUITypeAlert && type != GCRechargeUITypeFirstAlert){
        return;
    }
    
    int64_t targetId = self.vm.remote.user.userId;
    GCRtcEntrance entrance = self.vm.entrance;
    
    if(self.callVc){
        [self endCall];
    }
    
    [self removeFakeCallNotification];
    
    //[NSNotificationCenter.defaultCenter removeObserver:self name:GCNotification_CloseVideoChatBalanceNotEnough object:nil];
    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [GCRtcModuleService startCallWithType:GCCallTypeVideo remoteUserId:targetId entrance:entrance rtcInfo:nil completion:nil];
        
    });
  
}

- (void)receiveCloseRechargeAlert
{
    if(self.callVc){
        [self endCall];
    }
    
    [self removeFakeCallNotification];
}

@end
