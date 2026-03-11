//
//  GCRtcClient+Notification.m
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//

#import "GCRtcClient+Notification.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCSocketClient.h>
#import <AFModule/AFDeviceObserver.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreTelephony/CTCallCenter.h>
#import <CoreTelephony/CTCall.h>
#import "GCRtcClient+Extension.h"
#import "GCRtcClient+Engine.h"
#import "GCRtcClient+Timer.h"
#import "GCRtcClient+Message.h"
#import "QX9_GCPlistInfo_MY7.h"
#import "GCRtcClient+ReportEvent.h"

#import <GCPublic/GCDatabase.h>

@implementation GCRtcClient (Notification)

#pragma mark - 添加/移除通知
- (void)addNotifications {
    // Token失效、异地登录通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedUnavailableRtcNotification) name:GCNotification_NeedsLogin object:nil];
    // 即将退出登录通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedUnavailableRtcNotification) name:GCNotification_WillLogout object:nil];
    // 被封禁通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedUnavailableRtcNotification) name:GCNotification_AccountBanned object:nil];
    // Socket连接状态变化通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(socketConnectionStateDidChange:) name:GCNotification_SocketConnectionStateDidChange object:nil];
    // 进入前台通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationWillEnterForegroundNotification) name:UIApplicationWillEnterForegroundNotification object:nil];
    // 进入后台通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationDidEnterBackgroundNotification object:nil];
    // 通话异常通知，需要结束通话
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedRtcException:) name:GCNotification_DidReceivedRtcException object:nil];
    // 完成拉取离线的通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didFinishedFetchOfflineMsgs) name:GCNotification_FinishedFetchOfflineMsgs object:nil];
    
    // 收到结束时间通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedNotifyRtcTime:) name:GCNotification_MessageNotifyCallTime object:nil];
    
    /// 添加系统来电通知
    [AFDeviceObserver addCallObserver:self];
    
    //收到type3
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(joinRoom:) name:GCNotification_Type3 object:nil];
    //未收到type3
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(joinRoomException:) name:GCNotification_Type3Exception object:nil];
}

/// 传感器监听开关
- (void)enableProximityMonitoring:(BOOL)enable {
    if (enable) {
        UIDevice.currentDevice.proximityMonitoringEnabled = YES;
        if (UIDevice.currentDevice.proximityMonitoringEnabled) {
            [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(sensorStateDidChange:) name:UIDeviceProximityStateDidChangeNotification object:nil];
            [[AVAudioSession sharedInstance] setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
        }
    } else {
        if (UIDevice.currentDevice.proximityMonitoringEnabled) {
            [NSNotificationCenter.defaultCenter removeObserver:self name:UIDeviceProximityStateDidChangeNotification object:nil];
            UIDevice.currentDevice.proximityMonitoringEnabled = NO;
        }
    }
}



#pragma mark - 收到服务端推送的异常通知
//未收到type3
- (void)joinRoomException:(NSNotification *)notification{
    NSString *room = notification.object;
    if ([room isEqual:self.vm.channel.roomId]) {
        [self endCall:GCRtcEventNoResponse isEndder:YES];
    }
}
- (void)didReceivedRtcException:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    GCSystemMessageContent *content = msg.content;
    GCRtcEvent event = [[content.payload valueForKey:@"type"] intValue];
    NSString *roomId = [content.payload valueForKey:@"room"];
    
    // 不是同一个房间号return
    if (![self.vm.channel.roomId isEqualToString:roomId]) {
        return;
    }
    
    if (event == GCRtcEventIllegallyTip) {
        MWLog(@"-------------------------- Rtc收到违规提示--------------------------,%@",content.payload);
        
        NSInteger code = [[content.payload valueForKey:@"code"] intValue];
        
        //涉黄
        
       // NSString *msg = [content.payload valueForKey:@"content"];
        //target kind
       // [self handlerRtcBlackScreen:content];
       // [self didReceivedRtcIllegallyTip:msg?:@"检测通话疑似含有敏感内容/图片！"];
        
        
        if(code == GCRtcEventCodeYellow){
            NSString *msg = [content.payload valueForKey:@"content"];
            
            //target kind
            [self handlerRtcBlackScreen:content];
            [self didReceivedRtcIllegallyTip:msg?:@"画面涉黄"];
            
        }else{
           // NSString *typeStr = self.vm.isAudio ? @"音频" : @"视频";
            //NSString *tip = [NSString stringWithFormat:@"%@平台倡导绿色健康交友，%@通话过程中请保持文明友好交流，注意%@尺度，若%@内容涉嫌违法违规，系统将中断通话并进行账号封禁处理。",kAppName, typeStr, typeStr, typeStr];
            NSString *tips = @"检测通话疑似含有敏感内容/图片！";
            [self didReceivedRtcIllegallyTip:tips];
        }
        
        
    } else {
        MWLog(@"-------------------------- Rtc收到服务端中断通话 --------------------------");
        self.vm.endCode = [[content.payload valueForKey:@"code"] integerValue];
        if (event == GCRtcEventArrearages) {
            self.vm.endKind = [[content.payload valueForKey:@"kind"] integerValue];
        }
        
        [self endCall:event isEndder:YES];
        
    }
}



/// 收到违规提示
- (void)didReceivedRtcIllegallyTip:(NSString *)tip {
    // 如果之前出现过，不再弹窗
    if ([self.vm.rtcIllegallyTipsArray containsObject:tip]) {
        return;
    }

    if (tip.length >0) {
        [self.vm.rtcIllegallyTipsArray addObject:tip];
    }
    //开始弹窗倒计时
    self.vm.illegallyTips = tip;
    self.vm.rtcIllegallyAlertTime = 1;
    
    
    //弹框提示先去掉，改为通话房间提示
   /*
    UIImage *image = [GCRtcModuleService imageNamed:@"rtc_Illegally_tip"];
    NSTextAttachment *attachment = NSTextAttachment.new;
    attachment.image = image;
    attachment.bounds = CGRectMake(0, -7, 26, 26);
    NSMutableAttributedString *attributeString = [[NSMutableAttributedString alloc] initWithAttributedString:[NSAttributedString attributedStringWithAttachment:attachment]];
    [attributeString appendAttributedString:[[NSAttributedString alloc] initWithString:@" 请注意尺度" attributes:@{NSForegroundColorAttributeName : GCColor_Text1}]];
    MWAlerterMaker *maker = [MWAlerterMaker alertTitle:attributeString msg:tip leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:nil hideWhenTouchOutside:NO];
    maker.alerterId = GCAlerterId_RtcIllegallyTip;
    maker.style.titleAlignment = maker.style.msgAlignment = NSTextAlignmentLeft;
    maker.style.titleFont = GCFont_Semibold(16);
    maker.style.msgColor = GCColor_Text1;
    maker.style.title_space_msg = 10;
    maker.style.btn_W = Screen_W - 93*2;
    maker.superView = GoChat.window;
    [MWAlerter alertMaker:maker];
    [GoChat.audioSessionProxy vibrate];*/
}

// 处理rtc黑屏
- (void)handlerRtcBlackScreen:(GCSystemMessageContent*)content
{
    int64_t target = [[content.payload valueForKey:@"target"] longLongValue];
    if (MWCache.user.userId == target) {
        return;
    }
    
    self.vm.rtcIllegallyBlackScrrenTime = 1;
    NSInteger kind =  [[content.payload valueForKey:@"kind"] integerValue];
    
    switch (kind) {
        case GCRtcKindBlackScreen_Video:
        {
            //黑屏
            self.vm.local.isLookOther = YES;
        }
            break;
            
        case GCRtcKindBlackScreen_Audio:{
            
            [self enableSpeaker:NO];
            
        }
            break;
            
        case GCRtcKindBlackScreen_All:{

            self.vm.local.isLookOther = YES;
            [self enableSpeaker:NO];
        }
            break;
            
        default:
            break;
    }
    
}


- (void)closeRtcrtcIllegallyAlertView{
    [MWAlerter hideAlerterId:GCAlerterId_RtcIllegallyTip];
}


#pragma mark - 音视频强制中断，不可用（如Token失效，账号封禁，系统来电）
- (void)didReceivedUnavailableRtcNotification {
    MWLog(@"-------------------------- Rtc收到音视频强制中断通知 --------------------------");
    if (!self.hasCall) return;
    [self reportSeverExceptEvent];
    
    [self endCall:(GCRtcEventHangup) isEndder:YES];
//    MORtcMessageModel *model = [MORtcMessageModel modelWithEventType:(MORtcEventException) conversationType:(MWConversationTypeChat) callType:(self.callType) remoteUsers:self.vm.remoteUsers senderId:@"" groupId:@"" roomId:self.vm.roomId];
//    [MOCallViewModel isValidateCall:model shouldRecord:YES];
}


#pragma mark - 进入前台
- (void)applicationWillEnterForegroundNotification {
    if (self.vm.status == GCCallStatusCalling) {
        // 更新时长
        [self updateCallTime];
        if (self.vm.isAudio) {
            [self enableSpeaker:self.vm.local.speakerEnable];
        }
    }
}


#pragma mark - 进入后台
- (void)applicationDidEnterBackgroundNotification {
    if (!self.hasCall) return;

    [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionMixWithOthers | AVAudioSessionCategoryOptionAllowBluetooth error:nil];
    if (self.vm.isAudio) {
        if (self.vm.local.speakerEnable && !AFDeviceObserver.usingAudioPort) {
            [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
        }
    } else {
        if (!AFDeviceObserver.usingAudioPort) {
            [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
        }
    }
//    MWLogCategory(MOLogCategoryAVAudioSession, @"进入后台，%@耳机", AFDeviceObserver.usingAudioPort ? @"有" : @"没有");
    [AVAudioSession.sharedInstance setActive:YES error:nil];
}


#pragma mark - 来电状态改变的回调
- (void)deviceDidChangeCallStatu:(NSString *)callStatus {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (callStatus == CTCallStateConnected) [self didReceivedUnavailableRtcNotification];
    });
}


#pragma mark - 监听传感器状态变化
- (void)sensorStateDidChange:(NSNotification *)notification {
    if (!self.hasCall || !self.vm.isAudio) {
        [self enableProximityMonitoring:NO];
        return;
    }
    
    // 如果手机靠近耳朵，设置听筒输出，并将屏幕变暗
    if (UIDevice.currentDevice.proximityState) {
        MWLog(@"-------------------------- 手机靠近耳朵 --------------------------");
//        [self enableSpeaker:NO];
    } else {
        MWLog(@"-------------------------- 手机远离耳朵 --------------------------");
//        [self toastMsg:@"请用听筒接听" priority:MWToastPriorityHigh];
    }
}


#pragma mark - Socket连接状态变化
- (void)socketConnectionStateDidChange:(NSNotification *)notification {
    GCConnectionState state = [notification.object intValue];
    switch (state) {
            // 断开连接，退出页面
        case GCConnectionStateDisconnected: {
            if (self.matchVc) {
                if (MWCache.user) {
                    // 如果user是空的，则可能是被封禁或异地登录，这种情况直接回到登录页面不展示toast
                    MWToast.showMsg(@"网络异常，无法匹配");
                }
                [self.matchVc.navigationController popViewControllerAnimated:YES];
            }
        }
            break;

        default:
            break;
    }
}



- (void)didReceivedNotifyRtcTime:(NSNotification *)note
{
    GCMessage *noteMessage = note.object;
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self handlerInsert:noteMessage];
    });
}

- (void)handlerInsert:(GCMessage *)noteMessage
{
    //GCMessage *noteMessage = note.object;
    
    if (!noteMessage ||
        !noteMessage.content ||
        ![noteMessage.content isKindOfClass:GCRtcCallTimeMessageContent.class]) {
        return;
    }
    
    GCRtcCallTimeMessageContent *noteContent = noteMessage.content;
    NSArray *rtcMessageList = MWCache.rtcMessageList;
    
    
    if (rtcMessageList.count <= 0) {
        return;
    }
    
    NSMutableArray *copyArray = [NSMutableArray array];
    
    
    
    GCLog(@"itemMessageCount:%ld",rtcMessageList.count);
    
    for (NSString *msgStr in rtcMessageList) {
        
        GCMessage * itemMessage = [GCMessage rtcMessageFromCache:msgStr];

        if (!itemMessage.content) {
            continue;
        }
        
        if (![itemMessage.content isKindOfClass:GCRtcMessageContent.class]) {
            continue;
        }
        
        
        GCRtcMessageContent *itemMessageContent = (GCRtcMessageContent*)itemMessage.content;
        
        if ([itemMessageContent.roomId isEqualToString:noteContent.channel]) {
            int32_t duration = noteContent.duration;
            
            itemMessageContent.serverTime = duration;
            //GCLog(@"itemMessageDuration:%ld",duration);
            
            [GCDatabase updateMessage:itemMessage];
            [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_ServerRtcCallTime object:itemMessage];
        }else{
            [copyArray addObject:msgStr];
        }
    }
    
    MWCache.rtcMessageList = copyArray;
}





@end
