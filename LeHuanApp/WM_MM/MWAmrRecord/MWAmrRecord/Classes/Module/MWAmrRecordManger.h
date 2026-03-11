//
//  MWAmrRecordManger.h
//  BLIMModule
//
//  Created by MOiMac on 2020/12/20.
//

#import <Foundation/Foundation.h>
#import <MWAmrRecord/MWAmrRecordDefines.h>

#define shortRecord @"shortRecord"

#define kMaxRecordDuration 60.0
#define kMinRecordDuration 1.0


#define kRecoderType        @".wav"
#define kRecodAmrType       @".amr"


@class MWAmrRecordConfig;

@protocol MWAmrRecordMangerPlayDelegate <NSObject>

// voice play finished
- (void)voiceDidPlayFinished:(id)param;

- (void)voicePlayProgress:(float)progress;

@end

@protocol MWAmrRecordMangerRecordDelegate <NSObject>

//系统自动结束录制，可能中断，或者超过最大时间，或者错误
- (void)recordAutoStopWithRecordPath:(NSString *)recordPath error:(NSError *)error;

/// 录音进度
/// @param currentTime 当前录制时间
/// @param level 麦克风输入音量等级 [0...1]
- (void)recordingProgressCurrentTime:(NSTimeInterval)currentTime volumeLevel:(float)level;


@end

@interface MWAmrRecordManger : NSObject


@property (nonatomic, weak) id <MWAmrRecordMangerPlayDelegate> playDelegate;
@property (nonatomic, weak) id <MWAmrRecordMangerRecordDelegate> recordDelegate;



+ (id)shareManager;

- (BOOL)canRecord;
- (void)canRecordComplete:(void(^)(BOOL canRecord,BOOL undetermined))comp;


- (void)startRecordingWithConfig:(MWAmrRecordConfig *)config completion:(void(^)(NSError *error))completion;

- (void)startRecordingWithFileName:(NSString *)fileName withRecordType:(NSString *)childPath completion:(void(^)(NSError *error))completion;

- (void)stopRecordingWithCompletion:(void(^)(NSString *recordPath))completion;

- (void)cancelCurrentRecording;

- (void)startPlayRecorder:(NSString *)recorderPath withPlayBack:(BOOL)isPlayback withCurrentTime:(NSTimeInterval)currentTime;
- (void)stopPlayRecorder:(NSString *)recorderPath;
- (void)pause;
- (NSInteger)playerNowDuration;

+ (NSString *)receiveAMRVoicePathWithLnk:(NSString *)lnk childPath:(NSString *)childPath;
+ (NSString *)voiceLocalPathWithfilePath:(NSString *)filePath childPath:(NSString *)childPath pathExtension:(NSString *)pathExtension;



- (void)deleteRecorder:(NSString *)recordPath;
- (void)deleteWavAndAmrRecorder:(NSString *)filePath;
//获取语音时长
- (NSUInteger)durationWithVoice:(NSString *)voicePath;
@end

 
