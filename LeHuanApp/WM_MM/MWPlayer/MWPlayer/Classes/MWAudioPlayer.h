//
//  MWAudioPlayer.h
//  MWPlayer
//
//  Created by apple on 2022/1/24.
//
//  默往音频播放器
//  V1.3.3
//  修复播放语音第一帧丢失的问题

#import <Foundation/Foundation.h>
#import "MWPlayerDefine.h"
#import "MWAudioItem.h"

@interface MWAudioPlayer : NSObject

/** 代理 */
@property (class) id <MWAudioPlayerDelegate> delegate;

/// 获取MWDownloadGroup下载队列名称
+ (NSString *)downloadGroup;

/*!
 * @brief 预加载音视频数据
 *
 * @discussion
 * 在获取到数据时调用该方法开始预加载数据， MWPlayer会将任务添加到自动管理队列
 * 下载完成后自动保存到本地，不会触发播放
 */
+ (void)preloadingItem:(MWAudioItem *)item;

/*!
 * @brief 播放一条音频数据，及播放进度回调
 *
 * @param item 音频数据
 * @param interval 设置进度回调的频率，单位：毫秒
 * @param progress 播放进度回调，progress：播放进度，currentTime:已播放时长（毫秒）, remainingTime：剩余时间（毫秒）
 * @param completion 播放结束回调
 *
 * @discussion
 * 如果item未下载完成，MWPlayer会自动加入下载任务并优先下载当前的item
 * 下载期间如果用户未切换或暂停、停止播放item，则MWPlayer在下载完成后会自动播放
 * 如果当前有另一条正在播放的音频，则调用该方法会立即停止正在播放的视频
 */
+ (void)playAudioItem:(MWAudioItem *)item progressTimeInterval:(int64_t)interval progress:(MWAudioPlayerProgress)progress completion:(void(^)(NSError *error))completion;

/*!
 * @brief 播放一条音频数据
 *
 * @param item 音频数据
 * @param completion 播放结束回调
 *
 * @discussion
 * 如果item未下载完成，MWPlayer会自动加入下载任务并优先下载当前的item
 * 下载期间如果用户未切换或暂停、停止播放item，则MWPlayer在下载完成后会自动播放
 * 如果当前有另一条正在播放的音频，则调用该方法会立即停止正在播放的视频
 */
+ (void)playAudioItem:(MWAudioItem *)item completion:(void(^)(NSError *error))completion;

/*!
 * @brief 暂停当前正在播放的音频
 */
+ (void)pause;

/*!
 * @brief 停止当前正在播放的音频
 */
+ (void)stop;

/*!
 * @brief 返回当前的音频Item
 */
+ (MWAudioItem *)audioItem;



@end



