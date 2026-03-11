//
//  MWAmrRecord.h
//  BLPublic
//
//  Created by MOiMac on 2021/4/16.
//

#import <Foundation/Foundation.h>
#import <MWAmrRecord/MWAmrRecordConfig.h>
#import <MWAmrRecord/MWAmrRecordDefines.h>
NS_ASSUME_NONNULL_BEGIN


@class MWAmrRecord;
@protocol MWAmrRecordDelegate <NSObject>

@optional
///开始录音失败 error code ：MWAmrRecordErrorCode
- (void)amrRecordWillStartRecord:(MWAmrRecord *)record error:(NSError *)error;

///开始录音
- (void)amrRecordDidStartRecord:(MWAmrRecord *)record;

/// 录音进度
/// @param record record
/// @param progress 当前时间/recordMaxDura
/// @param recordTime 当前录制时间
/// @param level 麦克风输入音量等级 [0...1]
- (void)amrRecord:(MWAmrRecord *)record recordingProgress:(CGFloat)progress recordTime:(float)recordTime volumeLevel:(float)level;

///录音停止，可能是达到最大时间后停止
- (void)amrRecordDidStopRecord:(MWAmrRecord *)record error:(NSError * __nullable)error;

///停止录音 (废弃)
- (void)amrRecord:(MWAmrRecord *)record stopRecordSuccessfully:(MWAmrRecordStopType)type API_DEPRECATED("Use amrRecordDidStopRecord:error: instead", ios(7.0, API_TO_BE_DEPRECATED));


#pragma mark -
///开始播放
- (void)amrRecordVoiceDidPlay:(MWAmrRecord *)record;
///手动停止播放
- (void)amrRecordVoiceDidStopPlay:(MWAmrRecord *)record;
///播放完成
- (void)amrRecordVoiceDidPlayFinished:(MWAmrRecord *)record;

- (void)amrRecordVoicePlayProgress:(float)progress;

@end




@interface MWAmrRecord : NSObject

@property (nonatomic, weak) id<MWAmrRecordDelegate> delegate;

/// 录制成功后的路径
@property (nonatomic, copy ,readonly) NSString *wavRecordPath;

/// 录制成功后的录音时间
@property (nonatomic, assign ,readonly) CGFloat finishRecordDuration;

/// 是否正在播放录制语音
@property (nonatomic, assign, readonly) BOOL isPlayingRecord;

@property (nonatomic, strong) MWAmrRecordConfig *recordConfig;



/// 开始录音
- (void)startRecording;
- (void)startRecordingWithFilePath:(NSString *)filePath;
- (void)startRecordingWithConfig:(MWAmrRecordConfig *)config;

///停止录音
- (void)stopRecording;

///同步获取amr路径，首次转换会根据文件大小产生耗时
- (NSString *)getAmrRecordPath;

/// 删除录音文件
- (void)deleteRecordPath;


/// 播放当前录音
/// @param playBack YES 扬声器 NO 听筒
- (BOOL)playRecordPlayBack:(BOOL)playBack;

/// 停止当前播放
- (void)stopPlayRecorder;

/// 播放或停止当前录音（播放时再次调用为停止播放）
/// @param playBack playback YES 扬声器 NO 听筒
- (void)playOrNoRecordPlayBack:(BOOL)playBack;

/// 播放语音文件
/// @param filePath 本地路径（wav 或者 amr）
/// @param playBack playback YES 扬声器 NO 听筒
- (BOOL)playFilePath:(NSString *)filePath withPlayBack:(BOOL)playBack;



/// amr wav 互转 （同步）
/// @param wavPath wav path
/// @param amrPath amr path
/// @param type 0 ：amr -> wav  1 : wav ->amr
/// @return 转化是否成功
+ (BOOL)coverterWav:(NSString *)wavPath andAmr:(NSString *)amrPath type:(int)type;

@end

NS_ASSUME_NONNULL_END
