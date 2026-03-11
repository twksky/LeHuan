//
//  MWAmrRecordManger.m
//  BLIMModule
//
//  Created by MOiMac on 2020/12/20.
//

#import "MWAmrRecordManger.h"
#import <AVFoundation/AVFoundation.h>

#import <MWVoiceConverter/MWVoiceConverter.h>

#import <MWAmrRecord/MWAmrFileTool.h>
#import <MWAmrRecord/MWAmrRecordConfig.h>



#define kAmrType @"amr"
#define kWavType @"wav"
//#define kMIDType @"mid"
//#define kWMAType @"wma"

@interface MWAmrRecordManger ()<AVAudioRecorderDelegate,AVAudioPlayerDelegate> {
    NSDate *_startDate;
    NSDate *_endDate;
    float _minDura;

    NSString *_currentFileName;
    void (^recordFinish)(NSString *recordPath);

}

@property (nonatomic, strong) AVAudioRecorder *recorder;
@property (nonatomic, strong) AVAudioPlayer *player;
@property (nonatomic, strong) MWAmrRecordConfig *config;
@property (nonatomic, strong) dispatch_source_t disPatchTimer;
@property (nonatomic, strong) NSTimer *playTimer;

@end

@implementation MWAmrRecordManger

+ (id)shareManager {
    static id _instance;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[self alloc] init];
    });
    
    return _instance;
}

- (void)startRecordingWithConfig:(MWAmrRecordConfig *)config completion:(void (^)(NSError *))completion {
    self.config = config;
    _minDura = config.recordMinDura;
    NSString *recordFileName = config.recordFileName;
    if (!recordFileName.length) {
        recordFileName = [self currentRecordFileName];
    }
    [self startRecordingWithFileName:recordFileName withRecordType:config.recordChildPath completion:completion];
}

- (void)startRecordingWithFileName:(NSString *)fileName withRecordType:(NSString *)childPath completion:(void(^)(NSError *error))completion {

    AVAudioSessionRecordPermission permissionStatus = [[AVAudioSession sharedInstance] recordPermission];

    NSError *error = nil;
    if (![[MWAmrRecordManger shareManager] canRecord]) {
        if (completion) {
            error = [NSError errorWithDomain:NSLocalizedString(@"没权限", nil) code:MWAmrRecordErrorCode_permissionDenied userInfo:nil];
            completion(error);
        }
        if ([_recorder isRecording]) {
            [_recorder stop];
            [self cancelCurrentRecording];
            return;
        }
        return;
    }

    if (permissionStatus == AVAudioSessionRecordPermissionUndetermined) {
        error = [NSError errorWithDomain:NSLocalizedString(@"权限未设置", nil) code:MWAmrRecordErrorCode_permissionUndetermined userInfo:nil];
        if ([_recorder isRecording]) {
            [_recorder stop];
            [self cancelCurrentRecording];
        }
        if (completion) {
            completion(error);
        }
        return;
    }

    if ([_recorder isRecording]) {
        [_recorder stop];
        [self cancelCurrentRecording];
        return;
    } else {
        NSString *wavFilePath = self.config.recordFilePath;
        if (!self.config.recordFilePath.length) {
            wavFilePath = [self recorderWavPathWithFileName:fileName withRecordType:childPath];
        }
        NSURL *wavUrl = [[NSURL alloc] initFileURLWithPath:wavFilePath];

        // 在实例化AVAudioRecorder之前，先开启会话,否则真机上录制失败
        AVAudioSession *session = [AVAudioSession sharedInstance];
        NSError *setCategoryError = nil;
        [session setCategory:AVAudioSessionCategoryPlayAndRecord error:&setCategoryError];
        if (setCategoryError) {
//            LHLog(@"%@", [setCategoryError description]);
            if (completion) {
               NSError *err = [NSError errorWithDomain:NSLocalizedString(@"error.initRecorderFail", @"Failed to initialize AVAudioRecorder") code:MWAmrRecordErrorCode_initRecorderFail userInfo:setCategoryError.userInfo];
                completion(err);
            }
            return;
        }

        _recorder = [[AVAudioRecorder alloc] initWithURL:wavUrl settings:[MWVoiceConverter GetAudioRecorderSettingDictWithSampleRateType:Sample_Rate_16000] error:&error];
        [_recorder recordForDuration:[self recordMaxDuration]];
        _recorder.meteringEnabled = YES;
        if (!_recorder || error) {
            _recorder = nil;
            if (completion) {
               NSError *err = [NSError errorWithDomain:NSLocalizedString(@"error.initRecorderFail", @"Failed to initialize AVAudioRecorder") code:MWAmrRecordErrorCode_initRecorderFail userInfo:error.userInfo];
                completion(err);
            }

            return;
        }
        _currentFileName = fileName;
        _recorder.delegate = self;


        [_recorder record];
        _startDate = [NSDate date];
        [self startTimer];

//        [self translateStart];
        if (completion) {
            completion(error);
        }
    }
}

- (void)stopRecordingWithCompletion:(void(^)(NSString *recordPath))completion {
    
    _endDate = [NSDate date];
    [self destroyTimer];
    if ([_recorder isRecording]) {
        
        if ([_endDate timeIntervalSinceDate:_startDate] < [self recordMinDuration]) {
            if (completion) {
                completion(shortRecord);
            }
            [self cancelCurrentRecording];
            return;
        }

        recordFinish = completion;
        [self.recorder stop];
    }
}

- (void)cancelCurrentRecording {

    _recorder.delegate = nil;
    if (_recorder.recording) {
        [_recorder stop];
        [_recorder deleteRecording];
    }
    _minDura = 0;
    _recorder = nil;
    recordFinish = nil;

}

- (BOOL)canRecord {
    __block BOOL bCanRecord = YES;
    
    dispatch_semaphore_t sendOssSem = dispatch_semaphore_create(0);
    AVAudioSessionRecordPermission permissionStatus = [[AVAudioSession sharedInstance] recordPermission];
    if (permissionStatus == AVAudioSessionRecordPermissionUndetermined) {
        //尚未向用户请求许可。
        bCanRecord = NO;
        AVAudioSession *audioSession = [AVAudioSession sharedInstance];
        if ([audioSession respondsToSelector:@selector(requestRecordPermission:)]) {
            [audioSession performSelector:@selector(requestRecordPermission:) withObject:^(BOOL granted) {
                //用户点击是否允许后响应
                bCanRecord = granted;
                dispatch_semaphore_signal(sendOssSem);
            }];
        } else {
            dispatch_semaphore_signal(sendOssSem);
        }
    } else if (permissionStatus == AVAudioSessionRecordPermissionDenied) {
        bCanRecord = NO;
        dispatch_semaphore_signal(sendOssSem);
    } else {
        bCanRecord = YES;
        dispatch_semaphore_signal(sendOssSem);
    }
    dispatch_semaphore_wait(sendOssSem, DISPATCH_TIME_FOREVER);

    return bCanRecord;
}


- (void)canRecordComplete:(void(^)(BOOL canRecord,BOOL undetermined))comp {
    __block BOOL bCanRecord = YES;
    
    dispatch_semaphore_t sendOssSem = dispatch_semaphore_create(0);
    AVAudioSessionRecordPermission permissionStatus = [[AVAudioSession sharedInstance] recordPermission];
    if (permissionStatus == AVAudioSessionRecordPermissionUndetermined) {
        //尚未向用户请求许可。
        bCanRecord = NO;
        AVAudioSession *audioSession = [AVAudioSession sharedInstance];
        if ([audioSession respondsToSelector:@selector(requestRecordPermission:)]) {
            [audioSession performSelector:@selector(requestRecordPermission:) withObject:^(BOOL granted) {
                //用户点击是否允许后响应
                bCanRecord = granted;
                dispatch_semaphore_signal(sendOssSem);
            }];
        } else {
            dispatch_semaphore_signal(sendOssSem);
        }
    } else if (permissionStatus == AVAudioSessionRecordPermissionDenied) {
        bCanRecord = NO;
        dispatch_semaphore_signal(sendOssSem);
    } else {
        bCanRecord = YES;
        dispatch_semaphore_signal(sendOssSem);
    }
    dispatch_semaphore_wait(sendOssSem, DISPATCH_TIME_FOREVER);

    if (comp) {
        comp(bCanRecord,permissionStatus == AVAudioSessionRecordPermissionUndetermined);
    }
}


- (NSTimeInterval)recordMinDuration {
    if (_minDura > 0) {
        return _minDura;
    }
    return kMinRecordDuration;
}

- (NSTimeInterval)recordMaxDuration {
    if (_config.recordMaxDura > 0) {
        if (_config.recordMaxDura < _config.recordMinDura) {
            NSLog(@"❌ recordMaxDura < recordMinDura ");
            return MAXFLOAT;
        }
        return _config.recordMaxDura;
    }
    return MAXFLOAT;
}


- (NSString *)currentRecordFileName {
    NSTimeInterval time = [[NSDate date] timeIntervalSince1970];
    NSInteger iTime     = (NSInteger)(time * 1000);
    NSString *fileName = [NSString stringWithFormat:@"%ld",(long)iTime];
    
    return fileName;
}

#pragma mark - notification
- (void)startNotificationInterruption {
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(interruption:) name:AVAudioSessionInterruptionNotification object:nil];
}

- (void)removeNotification {
    [[NSNotificationCenter defaultCenter] removeObserver:self name:AVAudioSessionInterruptionNotification object:nil];
}

- (void)interruption:(NSNotification *)noti {
    if (noti.userInfo) {
        NSInteger type = [noti.userInfo[AVAudioSessionInterruptionTypeKey] integerValue];
        if (type == AVAudioSessionInterruptionTypeBegan) {
            NSError *error = [NSError errorWithDomain:NSLocalizedString(@"录音中断", nil) code:MWAmrRecordErrorCode_interruption userInfo:nil];
            if ([_recorder isRecording]) {
                [_recorder stop];
                [self cancelCurrentRecording];
            }
            [self.recordDelegate recordAutoStopWithRecordPath:nil error:error];
        }
    }
}

#pragma mark - timer
- (void)destroyTimer {
    [self removeNotification];
    if (self.disPatchTimer) {
        dispatch_source_cancel(self.disPatchTimer);
    }
}

- (void)startTimer {
    [self startNotificationInterruption];
    dispatch_queue_t queue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    self.disPatchTimer = dispatch_source_create(DISPATCH_SOURCE_TYPE_TIMER, 0, 0, queue);
    dispatch_source_set_timer(self.disPatchTimer, dispatch_walltime(NULL, 0), self.config.progressDuration *NSEC_PER_SEC, 0);
    dispatch_source_set_event_handler(self.disPatchTimer, ^{
        dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
            [self recordingProgress];
        });
    });
    dispatch_resume(self.disPatchTimer);
}

- (void)recordingProgress {

    if (_recorder && self.recordDelegate && [self.recordDelegate respondsToSelector: @selector(recordingProgressCurrentTime:volumeLevel:)]) {
        [_recorder updateMeters];
        float vol = [_recorder averagePowerForChannel:0];
        float level = [self volumeLevelWithRecordAverPower:vol];
        NSTimeInterval currentTime = _recorder.currentTime;
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.recordDelegate recordingProgressCurrentTime:currentTime volumeLevel:level];
        });
    }
}

- (float)volumeLevelWithRecordAverPower:(float)power {
    float level = 0;
    float minDecibels = -80;
    if (power < minDecibels) {
        level = 0.0;
    } else if (power >= 0) {
        level = 1.0;
    } else {
        float root = 5.0;
        float minAmp = powf(10.0f, 0.05f *minDecibels);
        float inverseAmpRange = 1.0f / (1.0f - minAmp);
        float amp = powf(10.0f, 0.05f *power);
        float adjAmp = (amp - minAmp) * inverseAmpRange;
        
        level = powf(adjAmp, 1.0f / root);
    }
    return level;
}

#pragma mark - play timer

- (void)startPlayTimer {
    _playTimer = [NSTimer scheduledTimerWithTimeInterval:self.config.playProgressDuration target:self selector:@selector(playTimerUpdate) userInfo:nil repeats:YES];
    [[NSRunLoop currentRunLoop] addTimer:_playTimer forMode:NSRunLoopCommonModes];
}

- (void)destroyPlayTimer {
    if (_playTimer) {
        [_playTimer invalidate];
        _playTimer = nil;
    }
}

- (void)playTimerUpdate {
    [self updateProgress:nil];
}


#pragma mark - AVAudioRecorderDelegate

- (void)audioRecorderDidFinishRecording:(AVAudioRecorder *)recorder
                           successfully:(BOOL)flag {
    if ([recorder isEqual:_recorder]) {
        [self destroyTimer];
        __block NSString *recordPath = [[_recorder url] path];
        if (recordFinish) {
            if (!flag) {
                recordPath = nil;
            }
            recordFinish(recordPath);
        } else {
            if (self.recordDelegate && [self.recordDelegate respondsToSelector:@selector(recordAutoStopWithRecordPath:error:)]) {
                if (recordPath && recordPath.length && flag) {
                    [self.recordDelegate recordAutoStopWithRecordPath:recordPath error:nil];
                } else {
                   NSError *error = [NSError errorWithDomain:NSLocalizedString(@"录制失败", nil) code:MWAmrRecordErrorCode_finishRecorderFail userInfo:nil];
                    [self.recordDelegate recordAutoStopWithRecordPath:nil error:error];
                }
            }
        }
        _minDura = 0;
        self.recorder = nil;
        recordFinish = nil;
    }
}

- (void)audioRecorderEncodeErrorDidOccur:(AVAudioRecorder *)recorder
                                   error:(NSError *)error {
//    LHLog(@"audioRecorderEncodeErrorDidOccur");
    if ([_recorder isEqual:recorder]) {
        [self destroyTimer];
        NSError *error1 = [NSError errorWithDomain:NSLocalizedString(@"audio Recorder Encode Error Did Occur", nil) code:MWAmrRecordErrorCode_finishRecorderFail userInfo:error.userInfo];
         [self.recordDelegate recordAutoStopWithRecordPath:nil error:error1];
    }
}

#pragma mark - Audio Player

- (void)startPlayRecorder:(NSString *)recorderPath withPlayBack:(BOOL)isPlayback withCurrentTime:(NSTimeInterval)currentTime {
//    [self.player stop];
//    self.player = nil;  // clear previous player
    AVAudioSession *audioSession = [AVAudioSession sharedInstance];
    NSError *err = nil;  // 加上这两句，否则声音会很小
//    BOOL isPlayback = [GETUserDefaultsForKey(KEY_MSG_VOICE_PLAYBACK) boolValue];
    
    if (isPlayback) {
        [audioSession setCategory :AVAudioSessionCategoryPlayback error:&err];
    } else {
        [audioSession setCategory :AVAudioSessionCategoryPlayAndRecord error:&err];
    }
    
    NSString *wavPath = [[recorderPath stringByDeletingPathExtension] stringByAppendingPathExtension:kWavType];
    int succe = 0;
    if (![MWAmrFileTool fileExistsAtPath:wavPath]) {
        NSString *recordPathExt = [recorderPath pathExtension];
        if ([recordPathExt isEqualToString:kWavType] || [recordPathExt isEqualToString:kAmrType]) {
            succe = [MWVoiceConverter DecodeAmrToWav:recorderPath wavSavePath:wavPath sampleRateType:Sample_Rate_16000];
            if (succe == 0) {
               succe = [MWVoiceConverter DecodeAmrToWav:recorderPath wavSavePath:wavPath sampleRateType:Sample_Rate_8000];
            }
        }else {
            succe = 1;
            wavPath = recorderPath;
        }
//        LHLog(@"file no exist");
    } else {
        succe = 1;
    }
    if (succe == 0) {
        self.player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:recorderPath] error:nil];
    } else {
        self.player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL fileURLWithPath:wavPath] error:nil];
    }
    if (currentTime > 0) {
        self.player.currentTime = currentTime;
    }
    self.player.numberOfLoops = 0;
    self.player.meteringEnabled = YES;
    [self.player prepareToPlay];
    self.player.delegate = self;
    [self.player play];
    [self destroyPlayTimer];
    [self startPlayTimer];
}

///停止当前播放
- (void)stopPlayRecorder:(NSString *)recorderPath {
    [self destroyPlayTimer];
    if (self.player.isPlaying) {
        [self.player updateMeters];
        [self updateProgress:@(self.player.currentTime/self.player.duration)];
        [self.player stop];
    }
    self.player = nil;
    self.player.delegate = nil;
}

- (void)pause {
    [self.player pause];
}

- (NSInteger)playerNowDuration {
    return (NSInteger)self.player.currentTime;
}

///播放进度 envalue 结束时进度，不为空则取此值
- (void)updateProgress:(NSNumber *)endValue {
    [self.player updateMeters];
    float progress = self.player.currentTime/self.player.duration;
    if (endValue) {
        progress = endValue.floatValue;
    }
    progress = MIN(progress, 1);
    NSLog(@"progress : %f ----- self.play %d ---- %f ----- %f  -endvalue :%@",progress,self.player.isPlaying,self.player.currentTime,self.player.duration,endValue);
    if ([self.playDelegate respondsToSelector:@selector(voicePlayProgress:)]) {
        [self.playDelegate voicePlayProgress:progress];
    }
}

- (void)setPlayDelegate:(id<MWAmrRecordMangerPlayDelegate>)playDelegate {
    _playDelegate = playDelegate;
    if (!playDelegate) {
        [self destroyPlayTimer];
    }
}

#pragma mark - AVAudioPlayerDelegate

- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player
                       successfully:(BOOL)flag {
    if (self.player && self.player.isPlaying) {
        return;
    }
    [self destroyPlayTimer];
    [self updateProgress:@1];
    
    [self.player stop];
    self.player = nil;
    if (self.playDelegate && [self.playDelegate respondsToSelector:@selector(voiceDidPlayFinished:)]) {
        [self.playDelegate voiceDidPlayFinished:nil];
    }
}

- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)player error:(NSError * __nullable)error {
    NSLog(@"audioPlayerDecodeErrorDidOccur error   = %@",error);
    [self destroyPlayTimer];
}


//获取语音时长
- (NSUInteger)durationWithVoice:(NSString *)voicePath {
    NSURL *voiceUrl = [NSURL fileURLWithPath:voicePath];
    
    NSDictionary *opts = [NSDictionary dictionaryWithObject:@(YES) forKey:AVURLAssetPreferPreciseDurationAndTimingKey];
    // 初始化视频媒体文件
    AVURLAsset *urlAsset = [AVURLAsset URLAssetWithURL:voiceUrl options:opts];

    // 获取视频总时长,单位秒
    CMTime audioDuration = urlAsset.duration;
    float audioDurationSeconds = CMTimeGetSeconds(audioDuration);
    NSLog(@"-------时长f = %f。   时长d = %ld",audioDurationSeconds,(NSInteger)audioDurationSeconds);
    return audioDurationSeconds;
}


#pragma mark - file ablout

// 录音文件主路径
- (NSString *)recorderMainPathWithType:(NSString *)childPath {
    if (!childPath || !childPath.length) {
        childPath = kChildPath;
    }

    return [MWAmrFileTool createPathWithChildPath:childPath];
}

- (NSString *)recorderWavPathWithFileName:(NSString *)fileName withRecordType:(NSString *)childPath {
    NSString *path = [self recorderMainPathWithType:childPath];
    return [path stringByAppendingPathComponent:[NSString stringWithFormat:@"%@%@",fileName,kRecoderType]];
}

- (NSString *)recorderAMRPathWithFileName:(NSString *)fileName withRecordType:(NSString *)childPath {
    NSString *path = [self recorderMainPathWithType:childPath];
    return [path stringByAppendingPathComponent:[NSString stringWithFormat:@"%@%@",fileName,kRecodAmrType]];
}

+ (NSString *)receiveAMRVoicePathWithLnk:(NSString *)lnk childPath:(NSString *)childPath {
    if (!childPath || !childPath.length) {
        childPath = kChildPath;
    }

    NSString *path = [MWAmrFileTool createPathWithChildPath:childPath];
    NSString *name = [[lnk lastPathComponent] stringByDeletingPathExtension];
    return [path stringByAppendingPathComponent:[NSString stringWithFormat:@"%@%@",name,kRecodAmrType]];
}


+ (NSString *)voiceLocalPathWithfilePath:(NSString *)filePath childPath:(NSString *)childPath pathExtension:(NSString *)pathExtension {
    if (!childPath || !childPath.length) {
        childPath = kChildPath;
    }
    NSString *name = [[filePath lastPathComponent] stringByDeletingPathExtension];
    NSArray *cachePaths = NSSearchPathForDirectoriesInDomains(NSCachesDirectory, NSUserDomainMask, YES);
    NSString *stringPath = [NSString stringWithFormat:@"%@/%@/%@.%@",cachePaths.firstObject,childPath,name,pathExtension];
    return stringPath;
}



- (void)deleteRecorder:(NSString *)recordPath {
    if ([MWAmrFileTool fileExistsAtPath:recordPath]) {
        [MWAmrFileTool removeFileAtPath:recordPath];
    }
}

- (void)deleteWavAndAmrRecorder:(NSString *)filePath {
    if (!filePath || !filePath.length) {
        return;
    }
    if (self.config.recordFilePath) {
        if ([MWAmrFileTool fileExistsAtPath:self.config.recordFilePath]) {
            [MWAmrFileTool removeFileAtPath:self.config.recordFilePath];
        }
    }
    
    NSString *amrPath = [MWAmrRecordManger voiceLocalPathWithfilePath:filePath childPath:self.config.recordChildPath  pathExtension:@"amr"];
    NSString *wavPath = [MWAmrRecordManger voiceLocalPathWithfilePath:filePath childPath:self.config.recordChildPath pathExtension:@"wav"];
    if ([MWAmrFileTool fileExistsAtPath:amrPath]) {
        [MWAmrFileTool removeFileAtPath:amrPath];
    }
    if ([MWAmrFileTool fileExistsAtPath:wavPath]) {
        [MWAmrFileTool removeFileAtPath:wavPath];
    }
}

@end


