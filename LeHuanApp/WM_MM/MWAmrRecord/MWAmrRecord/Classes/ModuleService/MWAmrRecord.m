//
//  MWAmrRecord.m
//  BLPublic
//
//  Created by MOiMac on 2021/4/16.
//

#import "MWAmrRecord.h"
#import <MWAmrRecordManger.h>
#import <CoreTelephony/CTCallCenter.h>
#import <CoreTelephony/CTCall.h>
#import <AVFoundation/AVFoundation.h>
#import <MWVoiceConverter/MWVoiceConverter.h>


@interface MWAmrRecord ()<MWAmrRecordMangerPlayDelegate,MWAmrRecordMangerRecordDelegate>


@property (nonatomic, assign) NSInteger touchTime;


@property (nonatomic, assign) NSInteger playCountTime;

@property (nonatomic, copy) NSString *recordName;
@property (nonatomic, copy) NSString *recordPath;
@property (nonatomic, assign) BOOL isPlayRecord;
@property (nonatomic, assign) BOOL isRecording;

@property (nonatomic, assign) CGFloat progress;


//@property(nonatomic, strong) CTCallCenter *callCenter; //必须在这里声明，要不不会回调block


@end

@implementation MWAmrRecord


- (void)dealloc {
    [[MWAmrRecordManger shareManager] setPlayDelegate:nil];
    [[MWAmrRecordManger shareManager] stopRecordingWithCompletion:nil];
}

- (BOOL)isPlayingRecord {
    return self.isPlayRecord;
}

- (CGFloat)finishRecordDuration {
    if (_wavRecordPath.length) {
        return [self folatDurationWithVoice:_wavRecordPath];
    }
    return 0.0;
}

- (void)setRecordPath:(NSString *)recordPath {
    _recordPath = recordPath;
    _wavRecordPath = recordPath;
}

- (NSString *)getAmrRecordPath {
    if (!self.wavRecordPath || !self.wavRecordPath.length) {
        return @"";
    }
    NSString *wavPath = self.wavRecordPath;
    NSString *amrPath = [MWAmrRecordManger voiceLocalPathWithfilePath:wavPath childPath:self.recordConfig.recordChildPath pathExtension:@"amr"];
    BOOL isExAmr = [NSFileManager.defaultManager fileExistsAtPath:amrPath];
    if (isExAmr) {
        return amrPath;
    }
    BOOL isExWav = [NSFileManager.defaultManager fileExistsAtPath:wavPath];
    BOOL success = NO;
    if (!isExAmr && isExWav) {
        success = [MWAmrRecord coverterWav:wavPath andAmr:amrPath type:1];
    }
    return success ? amrPath : @"";
}

#pragma mark - record

- (void)startRecording {
    if (!self.recordConfig) {
       NSError *error = [NSError errorWithDomain:NSLocalizedString(@"recordConfig  未设置", nil) code:MWAmrRecordErrorCode_configNoSet userInfo:nil];
        if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordWillStartRecord:error:)]) {
            [self.delegate amrRecordWillStartRecord:self error:error];
        }
        return;
    }
    
    [self startRecordingWithConfig:self.recordConfig];
}

- (void)startRecordingWithFilePath:(NSString *)filePath {
    if (!self.recordConfig) {
       NSError *error = [NSError errorWithDomain:NSLocalizedString(@"recordConfig  未设置", nil) code:MWAmrRecordErrorCode_configNoSet userInfo:nil];
        if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordWillStartRecord:error:)]) {
            [self.delegate amrRecordWillStartRecord:self error:error];
        }
        return;
    }
    self.recordConfig.recordFilePath = filePath;
    [self startRecordingWithConfig:self.recordConfig];

}

- (void)startRecordingWithConfig:(MWAmrRecordConfig *)config {
    self.recordConfig = config;
    self.recordPath = nil;
    self.progress = 0.0;
    _wavRecordPath = nil;
    __weak typeof(self) weakSelf = self;
    [[MWAmrRecordManger shareManager] setRecordDelegate:self];
    [[MWAmrRecordManger shareManager] startRecordingWithConfig:self.recordConfig completion:^(NSError *error) {
        if (error) {
            [[MWAmrRecordManger shareManager] setRecordDelegate:nil];
            [weakSelf reRecord];
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecordWillStartRecord:error:)]) {
                [weakSelf.delegate amrRecordWillStartRecord:weakSelf error:error];
            }
        } else {

            weakSelf.isRecording = YES;

            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecordDidStartRecord:)]) {
                [weakSelf.delegate amrRecordDidStartRecord:weakSelf];
            }
        }
    }];
}

- (void)stopRecording {
    if (self.isRecording) {
        [self recordingStop];
    }
}

- (void)recordingStop {

    __weak __typeof(&*self)weakSelf = self;
    [[MWAmrRecordManger shareManager] stopRecordingWithCompletion:^(NSString *recordPath) {
        weakSelf.isRecording = NO;
        [[MWAmrRecordManger shareManager] setRecordDelegate:nil];
        if ([recordPath isEqualToString:shortRecord]) {
            [weakSelf reRecord];
            if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecordDidStopRecord:error:)]) {
                NSError *error = [NSError errorWithDomain:NSLocalizedString(@"录制时间太短", nil) code:MWAmrRecordFinishErrorCode_TimeShort userInfo:nil];
                [weakSelf.delegate amrRecordDidStopRecord:weakSelf error:error];
            } else if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecord:stopRecordSuccessfully:)]) {
                [weakSelf.delegate amrRecord:weakSelf stopRecordSuccessfully:MWAmrRecordStopType_TimeShort];
            }

        } else {
            float f = [weakSelf folatDurationWithVoice:recordPath];

            if (f < weakSelf.recordConfig.recordMinDura) {
                
                if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecordDidStopRecord:error:)]) {
                    NSError *error = [NSError errorWithDomain:NSLocalizedString(@"录制时间太短", nil) code:MWAmrRecordFinishErrorCode_TimeShort userInfo:nil];
                    [weakSelf.delegate amrRecordDidStopRecord:weakSelf error:error];
                } else if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecord:stopRecordSuccessfully:)]) {
                    [weakSelf.delegate amrRecord:weakSelf stopRecordSuccessfully:MWAmrRecordStopType_TimeShort];
                }

            } else {
                
                weakSelf.recordPath = recordPath;
                
                if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecordDidStopRecord:error:)]) {
                    [weakSelf.delegate amrRecordDidStopRecord:weakSelf error:nil];
                } else if (weakSelf.delegate && [weakSelf.delegate respondsToSelector:@selector(amrRecord:stopRecordSuccessfully:)]) {
                    [weakSelf.delegate amrRecord:weakSelf stopRecordSuccessfully:MWAmrRecordStopType_Success];
                }
            }
        }
    }];
}

- (void)reRecord {

    [self stopPlayRecorder];
    [self stopRecording];
    [self deleteRecordPath];
    self.recordPath = nil;
}

- (void)deleteRecordPath {
    if (self.recordPath.length) {
        [[MWAmrRecordManger shareManager] deleteRecorder:self.recordPath];
    }
}

#pragma mark - play

- (void)playOrNoRecordPlayBack:(BOOL)playBack {
    if (!self.recordPath.length) {
        _isPlayRecord = NO;
        return;
    }

    if (_isPlayRecord) {
        [self stopPlayRecorder];
    } else {
        if ([UIApplication sharedApplication].applicationState != UIApplicationStateActive) {
            return;
        }
        [self playFilePath:self.recordPath withPlayBack:playBack];
    }
}

- (BOOL)playRecordPlayBack:(BOOL)playBack {
    if ([UIApplication sharedApplication].applicationState != UIApplicationStateActive) {
        return NO;
    }
    if (!self.recordPath.length) {
        return NO;
    }
    if (self.isPlayRecord) {
        return NO;
    }
    [[MWAmrRecordManger shareManager] startPlayRecorder:self.recordPath withPlayBack:playBack withCurrentTime:0];
    [[MWAmrRecordManger shareManager] setPlayDelegate:self];
    if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordVoiceDidPlay:)]) {
        [self.delegate amrRecordVoiceDidPlay:self];
    }
    self.isPlayRecord = YES;
    return YES;
}


- (void)stopPlayRecorder {
    if (self.isPlayRecord) {
        [[MWAmrRecordManger shareManager] stopPlayRecorder:self.recordPath];
        [[MWAmrRecordManger shareManager] setPlayDelegate:nil];
        self.isPlayRecord = NO;
        if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordVoiceDidStopPlay:)]) {
            [self.delegate amrRecordVoiceDidStopPlay:self];
        }
    }
}

- (BOOL)playFilePath:(NSString *)filePath withPlayBack:(BOOL)playBack {
    if (!filePath.length) {
        return NO;
    }
    NSString *fileExtension = [filePath pathExtension];
    if (![fileExtension isEqualToString:@"wav"]) {
        NSString *wavPath = filePath;
        if (filePath.length) {
            wavPath = [MWAmrRecordManger voiceLocalPathWithfilePath:filePath childPath:self.recordConfig.recordChildPath pathExtension:@"wav"];
        }
        int success = [MWVoiceConverter DecodeAmrToWav:filePath wavSavePath:wavPath sampleRateType:Sample_Rate_16000];
        if (success == 0) {
            success = [MWVoiceConverter DecodeAmrToWav:filePath wavSavePath:wavPath sampleRateType:Sample_Rate_8000];
        }
        if (success == 0) {
            return NO;
        }
        filePath = wavPath;
    }
    
    if (_isPlayRecord) {
        [self stopPlayRecorder];
        return NO;
    } else {

        [[MWAmrRecordManger shareManager] startPlayRecorder:filePath withPlayBack:playBack withCurrentTime:0];
        [[MWAmrRecordManger shareManager] setPlayDelegate:self];
        if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordVoiceDidPlay:)]) {
            [self.delegate amrRecordVoiceDidPlay:self];
        }
        _isPlayRecord = YES;
        return YES;
    }
}


#pragma mark - manager delegate

- (void)voiceDidPlayFinished:(id)param {

    _isPlayRecord = NO;
    [[MWAmrRecordManger shareManager] setPlayDelegate:nil];
    
    if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordVoiceDidPlayFinished:)]) {
        [self.delegate amrRecordVoiceDidPlayFinished:self];
    }
}

- (void)voicePlayProgress:(float)progress {
    if ([self.delegate respondsToSelector:@selector(amrRecordVoicePlayProgress:)]) {
        dispatch_async(dispatch_get_main_queue(), ^{
            [self.delegate amrRecordVoicePlayProgress: progress];
        });
    }
}

- (void)recordAutoStopWithRecordPath:(NSString *)filePath error:(NSError *)error {

    self.isRecording = NO;
    [self stopRecording];
    [[MWAmrRecordManger shareManager] setRecordDelegate:nil];
    if (error || !filePath) {
        NSError *err = [NSError errorWithDomain:NSLocalizedString(@"录制中断或结束错误", nil) code:MWAmrRecordFinishErrorCode_Unknown userInfo:error? error.userInfo : nil];
        [self.delegate amrRecordDidStopRecord:self error:err];
    } else {
        float f = [self folatDurationWithVoice:filePath];

        if (f < self.recordConfig.recordMinDura) {
            if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordDidStopRecord:error:)]) {
                NSError *err = [NSError errorWithDomain:NSLocalizedString(@"录制时间太短", nil) code:MWAmrRecordFinishErrorCode_TimeShort userInfo:nil];
                [self.delegate amrRecordDidStopRecord:self error:err];
            } else if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecord:stopRecordSuccessfully:)]) {
                [self.delegate amrRecord:self stopRecordSuccessfully:MWAmrRecordStopType_TimeShort];
            }

        } else {
            self.recordPath = filePath;
            if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecordDidStopRecord:error:)]) {
                [self.delegate amrRecordDidStopRecord:self error:nil];
            } else if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecord:stopRecordSuccessfully:)]) {
                [self.delegate amrRecord:self stopRecordSuccessfully:MWAmrRecordStopType_Success];
            }
        }
    }
}

- (void)recordingProgressCurrentTime:(NSTimeInterval)currentTime volumeLevel:(float)level {
    if (self.recordConfig.recordMaxDura > 0 && currentTime >= self.recordConfig.recordMaxDura) {
        //多一重验证最大时间
        [self stopRecording];
        return;
    }

    self.progress = self.recordConfig.recordMaxDura > 0 ? (currentTime/self.recordConfig.recordMaxDura) : 0.0;

    if (self.delegate && [self.delegate respondsToSelector:@selector(amrRecord:recordingProgress:recordTime:volumeLevel:)]) {
        [self.delegate amrRecord:self recordingProgress:self.progress recordTime:currentTime volumeLevel:level];
    }
}

#pragma mark -


//- (void)downVoiceWithLnk:(NSString *)lnk completion:(void (^)(BOOL success, NSString *bLnk ,NSString *wavPath))completion {
    
//    NSString *amrPath = [MWAmrRecordManger receiveCardAMRVoicePathWithLnk:lnk];
//    __weak __typeof(&*self)weakSelf = self;
//    [[BLHttpClient sharedClient] downloadFileURL:lnk WithKeyPath:amrPath Block:^(NSURLResponse * _Nonnull response, NSError * _Nonnull error) {
//        if (!error) {
//            NSString *wavPath = [MWAmrRecordManger voiceCardLocalPathWithfilePath:lnk pathExtension:@"wav"];
//            int success = [MWVoiceConverter DecodeAmrToWav:amrPath wavSavePath:wavPath sampleRateType:Sample_Rate_16000];
//            if (success == 0) {
//                [MWVoiceConverter DecodeAmrToWav:amrPath wavSavePath:wavPath sampleRateType:Sample_Rate_8000];
//            }
//            if (completion) {
//                completion(YES,lnk,wavPath);
//            }
//
//        } else {
//            BLLog(@"语音下载失败!");
//            if (completion) {
//                completion(NO,lnk,@"");
//            }
//
//        }
//    }];
//}


- (float)folatDurationWithVoice:(NSString *)voicePath {
    NSURL *voiceUrl = [NSURL fileURLWithPath:voicePath];

    NSDictionary *opts = [NSDictionary dictionaryWithObject:@(YES) forKey:AVURLAssetPreferPreciseDurationAndTimingKey];
    // 初始化视频媒体文件
    AVURLAsset *urlAsset = [AVURLAsset URLAssetWithURL:voiceUrl options:opts];

    // 获取视频总时长,单位秒
    CMTime audioDuration = urlAsset.duration;
    float audioDurationSeconds = CMTimeGetSeconds(audioDuration);
    
    return audioDurationSeconds;

}


+ (BOOL)coverterWav:(NSString *)wavPath andAmr:(NSString *)amrPath type:(int)type {

    if (type == 0) {
        int success = [MWVoiceConverter DecodeAmrToWav:amrPath wavSavePath:wavPath sampleRateType:Sample_Rate_16000];
        if (success == 0) {
            success = [MWVoiceConverter DecodeAmrToWav:amrPath wavSavePath:wavPath sampleRateType:Sample_Rate_8000];
        }
        return success == 1;
    }

    int success = [MWVoiceConverter EncodeWavToAmr:wavPath amrSavePath:amrPath sampleRateType:Sample_Rate_16000];
    if (success == 0) {
        success = [MWVoiceConverter EncodeWavToAmr:wavPath amrSavePath:amrPath sampleRateType:Sample_Rate_8000];
    }
    return success == 1;

}


@end
