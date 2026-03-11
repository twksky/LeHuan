//
//  MWAudioItem+Extension.h
//  MWPlayer
//
//  Created by apple on 2022/1/25.
//

#import "MWAudioItem.h"
#import "MWPlayerItem.h"
#import <MWApi/MWDownloadGroup.h>

/*!
 * @enum MWPlayerItemStatus 媒体数据状态
 */
typedef NS_ENUM(NSUInteger, MWPlayerItemStatus) {
    MWPlayerItemStatusDefault, ///< 初始状态
    MWPlayerItemStatusPreloading, ///< 预加载状态，以低优先级插入队列并下载音频/视频，完成后保存到本地，属于用户无感知的下载状态（不展示Loading）
    MWPlayerItemStatusLoading, ///< 主动触发的加载状态，以高优先级插入队列并下载音频/视频，完成后保存到本地，属于用户能感知的下载状态（展示Loading）
    MWPlayerItemStatusFailed, ///< 下载失败或解码失败
    MWPlayerItemStatusLoaded, ///< 下载完成
    MWPlayerItemStatusPrepare, ///< 数据准备状态（解码中）
    MWPlayerItemStatusPrepareDone, ///< 数据准备完成
};


@interface MWAudioItem ()

/** 本地地址 */
@property (nonatomic, copy) NSString     *localPath;

/** 播放器状态 */
@property (nonatomic, assign) MWPlayerStatus status;

/** 状态 */
@property (nonatomic, assign) MWPlayerItemStatus itemStatus;

/** 记录下载任务 */
@property (nonatomic, strong) MWDownloadTask  *task;

/** 是否违规数据 */
@property (nonatomic, strong) NSNumber        *isBlock;

/// 更新状态
- (void)updatePlayerStatus:(MWPlayerStatus)status;
- (void)updateItemStatus:(MWPlayerItemStatus)itemStatus;

@end


@interface MWPlayerItem ()

/** 本地地址 */
@property (nonatomic, copy) NSString     *localPath;

/** 播放器状态 */
@property (nonatomic, assign) MWPlayerStatus status;

/** 状态 */
@property (nonatomic, assign) MWPlayerItemStatus itemStatus;

/** 记录下载任务 */
@property (nonatomic, strong) MWDownloadTask  *task;

/// 更新状态
- (void)updatePlayerStatus:(MWPlayerStatus)status;
- (void)updateItemStatus:(MWPlayerItemStatus)itemStatus;

@end




