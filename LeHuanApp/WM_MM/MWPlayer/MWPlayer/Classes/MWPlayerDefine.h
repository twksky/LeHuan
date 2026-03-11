//
//  MWPlayerDefine.h
//  Pods
//
//  Created by apple on 2022/1/24.
//

#ifndef MWPlayerDefine_h
#define MWPlayerDefine_h

@class MWAudioItem;

typedef void(^MWAudioPlayerProgress)(MWAudioItem *item, float progress, int64_t currentTime, int64_t remainingTime);

/*!
 * @enum MWPlayerStatus 播放器状态
 */
typedef NS_ENUM(NSUInteger, MWPlayerStatus) {
    MWPlayerStatusNormal,  ///< 默认状态（初始状态、暂停播放、停止播放、播放结束）
    MWPlayerStatusLoading, ///< 加载中
    MWPlayerStatusPlaying, ///< 播放中
    MWPlayerStatusFailed,  ///< 播放失败（下载失败或解码失败）
    MWPlayerStatusBlock,   ///< 黑名单/违规数据（此数据会记录在本地，默认不会再触发下载）
};


@protocol MWAudioPlayerDelegate <NSObject>

@optional;

/// 音频播放器正常播放结束回调，在这里统一进行AudioSession的处理
- (void)audioPlayerFinishedPlayItem:(MWAudioItem *)audioItem;

/// 音频解码失败时调用，转化格式后再次尝试播放，返回true代表转化格式成功，则继续尝试播放，返回false，则不再尝试  
- (BOOL)convertFormatIfPrepareAudioFailed:(NSString *)audioPath;

/// 统一在播放语音前进行拦截，控制是否播放
- (BOOL)shouldPlayAudio:(MWAudioItem *)audioItem;


@end


#endif /* MWPlayerDefine_h */
