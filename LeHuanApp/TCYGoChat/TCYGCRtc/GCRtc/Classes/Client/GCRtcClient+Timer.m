//
//  GCRtcClient+Timer.m
//  GCRtc
//
//  Created by alfie on 2022/2/24.
//
//  处理定时器、时间相关逻辑

#import "GCRtcClient+Timer.h"
#import "GCRtcClient+Extension.h"
#import <GCPublic/GCDataSource.h>
#import "GCRtcClient+Notification.h"
#import "GCRtcClient+Engine.h"

@implementation GCRtcClient (Timer)

#pragma mark - 定时器
- (AFTimer *)timer {
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerAction) userInfo:nil repeats:YES forMode:(NSRunLoopCommonModes)];
    }
    return _timer;
}

- (void)timerAction {
    
    if (!self.vm) {
        [_timer invalidate];
        _timer = nil;
        return;
    }
    switch (self.vm.status) {
        // 拨号中、邀请中
        case GCCallStatusDialing:
        case GCCallStatusInviting: {
            self.vm.replyTime ++;
            if (self.vm.replyTime == NoReplyToastInterval && self.vm.local.isCaller) {
                // 呼叫方发起通话 等待超过20s后toast提示：对方手机可能不在身边，建议稍后再次尝试
                [self toastMsg:@"对方手机可能不在身边，建议稍后再次尝试" priority:(MWToastPriorityMedium)];
            } else if (self.vm.replyTime == ReplyTimeoutInterval) {
                // 超时无应答
                if (self.vm.local.isCaller) {
                    if (GoChat.isNetWorkReachable) {
                        [self endCall:GCRtcEventNoResponse isEndder:YES];
//                        [self toastMsg:self.vm.local.isCaller ? @"对方无应答" : @"对方已挂断，通话结束" priority:MWToastPriorityMedium];
                    } else {
                        [self endCall:GCRtcEventFailed isEndder:YES];
//                        [self toastMsg:@"连接超时" priority:MWToastPriorityMedium];
                    }
                } else {
                    //                    if (![MOCallViewModel isValidateCall:model shouldRecord:YES]) return;
                    [self endCall:GCRtcEventNoResponse isEndder:YES];
                }
            }
        }
            break;
            
        // 连接中
        case GCCallStatusConnecting: {
            self.vm.connectTime ++;
            if (self.vm.connectTime == ConnectTimeoutInterval) {
                [self endCall:GCRtcEventFailed isEndder:YES];
//                [self toastMsg:@"连接超时" priority:(MWToastPriorityMedium)];
//                MWLogCategory(MOLogCategoryRtc, @"连接超时挂断：时间：%ld\nVM:%@", self.connectTime, [self.vm yy_modelToJSONObject]);
            }
        }
            break;
            
        // 通话中
        case GCCallStatusCalling: {
            // 通话发起方负责ping
            if (self.vm.local.isCaller) {
                self.vm.heartBeatTime ++;
                if (self.vm.heartBeatTime >= PingTimeinterval) {
                    // 每9秒发送一次心跳
                    [GCApi.new pingRtc:self.vm.channel.rtcId];
                    self.vm.heartBeatTime = 0;
    //                MWLogCategory(MOLogCategoryRtc, @"连接超时挂断：时间：%ld\nVM:%@", self.connectTime, [self.vm yy_modelToJSONObject]);
                }
            }
            // 更新通话时长
            [self updateCallTime];
            
            //如果有rtc 违规弹窗持续3s后关闭
            [self handlerRtcIllegale];
            [self handlerRtcBlackScreen];
        }
            break;
            
        default:
            break;
    }
    
    self.vm.totalTime += 1;
    
    [self updateTipsTime];
    
    
}


#pragma mark - 更新通话时长
- (void)updateCallTime {
    if (self.vm.startTime <= 0) {
        MWLog(@"-------------------------- 更新通话时长错误，开始时间异常：%lld --------------------------", self.vm.startTime);
        return;
    }
    self.vm.callTime = ServerTimestamp - self.vm.startTime;
    
    [self updateLeftTime];
    
   
}

- (void)updateLeftTime
{
    int64_t originLeftTime = self.vm.isAudio ? self.vm.countdownInfo.voiceTime : self.vm.countdownInfo.videoTime;
    
    // 服务器会先扣60s
    if(originLeftTime <= 0){
        originLeftTime = 60;
    }
    
    self.vm.leftTime = originLeftTime*1000 - self.vm.callTime;
    
    int64_t costCoin = self.vm.isAudio ? self.vm.countdownInfo.voiceCoin : self.vm.countdownInfo.videoCoin;
    // 通话免费不显示
    // 剩余时间小于0 //挂断
    // 如果是男性主动挂
    if([self.vm.local.user isMale] && costCoin >0 && self.vm.leftTime <=0 ){
        // 服务端会主动挂断
       // [self endCall:GCRtcEventHangup isEndder:YES];
    }
    
}

- (void)updateTipsTime
{
    if(self.vm.tipSpaceInterval >10){
        self.vm.tipSpaceInterval = 0;
    }else{
        self.vm.tipSpaceInterval += 1;
    }
}


#pragma mark - 上报通话时长
- (void)reportCallTime {
    
}


// 持续3秒后关闭
- (void)handlerRtcIllegale
{
    if (self.vm.rtcIllegallyAlertTime == 0) {
        return;
    }
    
    if (self.vm.rtcIllegallyAlertTime >= 4) {
       // [self closeRtcrtcIllegallyAlertView];
        self.vm.rtcIllegallyAlertTime = 0;
    }
    
    if (self.vm.rtcIllegallyAlertTime >= 1) {
        self.vm.rtcIllegallyAlertTime += 1;
    }
}

- (void)handlerRtcBlackScreen
{
    if (self.vm.rtcIllegallyBlackScrrenTime == 0) {
        return;
    }
    
    if (self.vm.rtcIllegallyBlackScrrenTime >= 6) {
        //[self closeRtcrtcIllegallyAlertView];
        //打开扬声器
        if (self.vm.isAudio) {
           
        }else{
            //看对方
            
        }
        [self enableSpeaker:YES];
        self.vm.local.isLookOther = NO;
       
        
        self.vm.rtcIllegallyBlackScrrenTime = 0;
    }
    
    if (self.vm.rtcIllegallyBlackScrrenTime >= 1) {
        self.vm.rtcIllegallyBlackScrrenTime += 1;
    }
}

@end
