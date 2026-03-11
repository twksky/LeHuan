//
//  GCAudioSessionProxy.m
//  GCPublic
//
//  Created by alfie on 2022/1/25.
//

#import "GCAudioSessionProxy.h"
#import <AVFoundation/AVFoundation.h>
#import <AFModule/AFDeviceObserver.h>
#import <AFBrowser/AFPlayerView.h>
#import <MWVoiceConverter/MWVoiceConverter.h>
#import "GCRtcModuleService.h"
#import "GCDefines_Notification.h"
#import <GCPublic/GCPublic.h>

@implementation GCAudioSessionProxy

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidBecomeActiveNotification) name:UIApplicationDidBecomeActiveNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationWillResignActiveNotification) name:UIApplicationWillResignActiveNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aVAudioSessionRouteChangeNotification:) name:AVAudioSessionRouteChangeNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcCallEnd) name:GCNotification_RtcCallEnd object:nil];
    }
    return self;
}


#pragma mark - 耳机状态监听
- (void)aVAudioSessionRouteChangeNotification:(NSNotification *)notification {
    AVAudioSessionRouteChangeReason routeChangeReason = [[notification.userInfo valueForKey:AVAudioSessionRouteChangeReasonKey] integerValue];
    dispatch_async(dispatch_get_main_queue(), ^{
        switch (routeChangeReason) {
            case AVAudioSessionRouteChangeReasonNewDeviceAvailable:
                NSLog(@"-------------------------- 插入耳机 --------------------------");
                AFDeviceObserver.usingAudioPort = YES;
                [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionAllowBluetooth error:nil];
                [AVAudioSession.sharedInstance setActive:YES error:nil];
                break;

            case AVAudioSessionRouteChangeReasonOldDeviceUnavailable: {
                NSLog(@"-------------------------- 拔出耳机 --------------------------");
                AFDeviceObserver.usingAudioPort = NO;
                [AVAudioSession.sharedInstance overrideOutputAudioPort:(AVAudioSessionPortOverrideSpeaker) error:nil];
                
                // 拔出耳机
//                [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionMixWithOthers | AVAudioSessionCategoryOptionAllowBluetooth error:nil];
//                if (self.callType == MWCallTypeAudio) {
//                    // 语音通话需要判断之前的状态，是否恢复扬声器播放
//                    if (self.vm.speakerEnable) {
//                        MWLogCategory(MOLogCategoryAVAudioSession, @"-------------------------- AudioClient拔出耳机，恢复扬声器播放 --------------------------");
//                        [AVAudioSession.sharedInstance overrideOutputAudioPort:(AVAudioSessionPortOverrideSpeaker) error:nil];
//                    } else {
//                        MWLogCategory(MOLogCategoryAVAudioSession, @"-------------------------- AudioClient拔出耳机，听筒播放 --------------------------");
//                    }
//                } else {
//                    // 视频通话，直接设置扬声器播放
//                    MWLogCategory(MOLogCategoryAVAudioSession, @"-------------------------- VideoClient拔出耳机，扬声器播放 --------------------------");
//                    [AVAudioSession.sharedInstance overrideOutputAudioPort:(AVAudioSessionPortOverrideSpeaker) error:nil];
//                }
//                [AVAudioSession.sharedInstance setActive:YES error:nil];
            }
                break;

            case AVAudioSessionRouteChangeReasonRouteConfigurationChange: {
                NSLog(@"-------------------------- AudioSessionConfigurationChange:%@ --------------------------", AVAudioSession.sharedInstance.category);
            }
                break;

            default:
                NSLog(@"-------------------------- AudioSession其他状态:%@ --------------------------", AVAudioSession.sharedInstance.category);
                break;
        }
    });
}


#pragma mark - MWAudioPlayerDelegate
/// 统一在播放语音前进行拦截，控制是否播放
- (BOOL)shouldPlayAudio:(MWAudioItem *)audioItem {
    return ![GCRtcModuleService tipRtcIfHasCall:YES];
}

/// 音频播放器正常播放结束回调，在这里统一进行AudioSession的处理
- (void)audioPlayerFinishedPlayItem:(MWAudioItem *)audioItem {
    // 恢复第三方的播放
    [self activeOtherAudio];
}

/// 音频播放前，转化格式后再播放
- (BOOL)convertFormatIfPrepareAudioFailed:(NSString *)audioPath {
    int success = [MWVoiceConverter DecodeAmrToWav:audioPath wavSavePath:audioPath sampleRateType:(Sample_Rate_8000)];
    return success;
}


#pragma mark - 通知
/// APP活跃，如果在语聊房中或通话中或者正在播放语音，需要停止播放第三方
- (void)applicationDidBecomeActiveNotification {
    if (GCRoomModuleService.currentRoomVc || [GCRtcModuleService tipRtcIfHasCall:NO] || MWAudioPlayer.audioItem.status == MWPlayerStatusPlaying) {
        [self stopOtherAppPlay];
    }
}

/// APP不活跃，停止音频播放，恢复第三方
- (void)applicationWillResignActiveNotification {
    [MWAudioPlayer stop];
    [self activeOtherAudio];
}

/// 通话结束，恢复第三方播放
- (void)rtcCallEnd {
    [self activeOtherAudio];
}


#pragma mark - 停止第三方APP播放
- (void)stopOtherAppPlay {
    if (AVAudioSession.sharedInstance.isOtherAudioPlaying) {
        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:nil];
        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionAllowBluetooth error:nil];
        [AVAudioSession.sharedInstance setActive:YES error:nil];
    }
}


#pragma mark - 恢复第三方的播放
- (void)activeOtherAudio {
    if (GCRoomModuleService.currentRoomVc) return;
    if ([GCRtcModuleService tipRtcIfHasCall:NO]) return;
    if (AFPlayerView.isPlaying) return;
    [AVAudioSession.sharedInstance setActive:NO withOptions:AVAudioSessionSetActiveOptionNotifyOthersOnDeactivation error:nil];
}


#pragma mark - 震动
/// 震动
- (void)vibrate {
    if (AVAudioSession.sharedInstance.mode != AVAudioSessionModeVoiceChat) {
        NSLog(@"-------------------------- AVAudioSession设置Mode:%@ -> VoiceChatMode --------------------------", AVAudioSession.sharedInstance.mode);
        [AVAudioSession.sharedInstance setMode:AVAudioSessionModeVoiceChat error:nil];
    }
    AudioServicesPlaySystemSound(kSystemSoundID_Vibrate); // 震动提示
}


@end
