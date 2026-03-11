//
//  GCRtcPlayer.m
//  AFBrowser
//
//  Created by alfie on 2022/2/22.
//

#import "QX9_GCRtcPlayer_MY7.h"
#import <AFModule/AFTimer.h>
#import <AFModule/AFDeviceObserver.h>
#import <GCPublic/MWCache+Disk.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <AVFoundation/AVFoundation.h>
#import <GCPublic/GCSettingModel.h>

@interface QX9_GCRtcPlayer_MY7 () <AFDeviceDelegate>

/** 播放器 */
@property (nonatomic, strong) AVAudioPlayer     *player;

@end


@implementation QX9_GCRtcPlayer_MY7

static NSDate *_beginDate;

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationDidEnterBackgroundNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationWillEnterForegroundNotification) name:UIApplicationWillEnterForegroundNotification object:nil];
    }
    return self;
}


#pragma mark - 启动通话
- (void)startCall {
    // 非速配通话，播放铃声
    if (self.vm.isMatch) {
        return;
    }
    [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:nil];
    [AVAudioSession.sharedInstance setActive:YES error:nil];
    [self stopPlayer];
    // 如果在前台，需要监听设备静音状态
    if (UIApplication.sharedApplication.applicationState != UIApplicationStateBackground) {
        [AFDeviceObserver addMuteObserver:self];
    }
}


#pragma mark - 接听通话
- (void)answerAction {
    [self destroy];
}


#pragma mark - 通话结束
- (void)endCall {
    
    [self destroy];
    GCSettingModel *model = MWCache.userSetting;
    if (model.nty.voice) {
        // 播放挂断铃声
        [AFDeviceObserver getMuteStatus:^(BOOL isMute) {
            [self stopPlayer];
            if (!isMute) {
                [self playEndAudio];
            }
        }];
    }
    if (model.nty.shake) {
        // 震动提示
        AudioServicesPlaySystemSound(1520);
    }
}


#pragma mark - 播放或停止接听铃声
- (void)checkStartAudio {
    
    if (self.vm.status == GCCallStatusFinished) {
        [AFDeviceObserver removeMuteObserver:self];
        [self stopPlayer];
        return;
    }
    
    // 停止播放
    if (!self.shouldPlayStartAudio) {
        [self stopPlayer];
        return;
    }
    
    // 呼叫方播放
    if (self.vm.local.isCaller) {
        [self enableSpeaker:NO];
        [self playStartAudio];
    }
    
    // 接听方播放
    else {
        // 获取设备静音状态
        // 1.静音状态：连续震动 + 不响铃
        // 2.正常状态：连续震动 + 响铃
        [AFDeviceObserver getMuteStatus:^(BOOL isMute) {
            if (isMute) {
                [self stopPlayer];
            } else {
                [self enableSpeaker:YES];
                [self playStartAudio];
            }
        }];
        [self startVibrate];
    }
}


#pragma mark - 是否需要播放接听铃声
- (BOOL)shouldPlayStartAudio {
    if (UIApplication.sharedApplication.applicationState == UIApplicationStateBackground) return NO;
    if (self.vm.status != GCCallStatusDialing && self.vm.status != GCCallStatusInviting) return NO;
    if (!self.vm.local.isCaller && !MWCache.rtcRemindSwitch) return NO;
    return YES;
}


#pragma mark - 播放接听铃声
- (void)playStartAudio {
    if (!MWCache.userSetting.nty.voice) return;
    if (!_player) {
//        _player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL URLWithString:[GCRtcModuleService pathForResource:@"rtc_startCall.mp3"]] error:nil];
        _player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSBundle.mainBundle URLForResource:@"rtc_startCall.mp3" withExtension:nil] error:nil];
        [_player prepareToPlay];
        _player.numberOfLoops = -1;
        [_player play];
    }
}


#pragma mark - 播放挂断铃声
- (void)playEndAudio {
//    _player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL URLWithString:[GCRtcModuleService pathForResource:@"rtc_endCall.mp3"]] error:nil];
    _player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSBundle.mainBundle URLForResource:@"rtc_endCall.mp3" withExtension:nil] error:nil];
    [_player prepareToPlay];
    _player.numberOfLoops = 0;
    [self enableSpeaker:YES];
    [_player play];
}


#pragma mark - 播放视频推荐的音乐
- (void)playVideoRecommendAudio {
    
    if (!_player) {
//        _player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL URLWithString:[GCRtcModuleService pathForResource:@"rtc_startCall.mp3"]] error:nil];
        _player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSBundle.mainBundle URLForResource:@"rtc_recommend.mp3" withExtension:nil] error:nil];
        [_player prepareToPlay];
        _player.numberOfLoops = -1;
        [_player play];
    }
}


#pragma mark - 开启连续震动
- (void)startVibrate {
    if (!MWCache.userSetting.nty.shake) return;
    AudioServicesRemoveSystemSoundCompletion(kSystemSoundID_Vibrate);
    AudioServicesAddSystemSoundCompletion(kSystemSoundID_Vibrate, NULL, NULL, systemAudioCallback, NULL);
    AudioServicesPlaySystemSound (kSystemSoundID_Vibrate);
}

#pragma mark - 播放视频推荐的音乐



/// 震动回调
void systemAudioCallback (SystemSoundID soundID, void *clientData) {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        AudioServicesPlaySystemSound(kSystemSoundID_Vibrate);
    });
}


#pragma mark - 音频路由设置
- (void)enableSpeaker:(BOOL)enable {
    if (AFDeviceObserver.usingAudioPort) {
        // 耳机播放
//        MWLogCategory(MOLogCategoryAVAudioSession, @"RtcPlayer，[enableSpeaker:], 设置成耳机（headPhone），[usingAudioPort:%d, Background：%ld]", AFDeviceObserver.usingAudioPort, (long)[UIApplication sharedApplication].applicationState);
        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryAmbient error:nil];
    } else {
        [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord error:nil];
        if (enable) {
            // 扬声器播放
//            MWLogCategory(MOLogCategoryAVAudioSession, @"RtcPlayer，[enableSpeaker:], 设置成扬声器(speaker)，[usingAudioPort:%d, Background:%ld]", AFDeviceObserver.usingAudioPort, (long)[UIApplication sharedApplication].applicationState);
            [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
        } else {
            // 听筒播放
//            MWLogCategory(MOLogCategoryAVAudioSession, @"RtcPlayer，[enableSpeaker:], 设置成听筒(PlayAndRecord)，[usingAudioPort:%d, Background:%ld]", AFDeviceObserver.usingAudioPort, (long)[UIApplication sharedApplication].applicationState);
            [AVAudioSession.sharedInstance overrideOutputAudioPort:(AVAudioSessionPortOverrideNone) error:nil];
        }
    }
    [AVAudioSession.sharedInstance setActive:YES error:nil];
}


#pragma mark - 停止播放器
- (void)stopPlayer {
    if (_player) {
        [_player stop];
        _player = nil;
    }
}


#pragma mark - 停止播放器，并释放资源
- (void)destroy {
    [self stopPlayer];
    [AFDeviceObserver removeMuteObserver:self];
    AudioServicesRemoveSystemSoundCompletion(kSystemSoundID_Vibrate); // 停止连续震动
}


#pragma mark - 静音状态改变的回调
- (void)deviceDidChangeMuteStatus:(BOOL)isMute {
    [self checkStartAudio];
}


#pragma mark - 通知
- (void)applicationDidEnterBackgroundNotification {
    [self stopPlayer];
    [AFDeviceObserver removeMuteObserver:self];
}

- (void)applicationWillEnterForegroundNotification {
    if (self.vm && (self.vm.status == GCCallStatusDialing || self.vm.status == GCCallStatusInviting)) {
        [AFDeviceObserver addMuteObserver:self];
    }
}


@end
