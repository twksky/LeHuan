//
//  MWPlayer.m
//  MWPlayer
//
//  Created by apple on 2022/1/24.
//

#import "MWPlayer.h"
#import <AVFoundation/AVFoundation.h>

@interface MWPlayer () <AVAudioPlayerDelegate>

/** 播放结束回调 */
@property (nonatomic, copy) void (^audioCompletion)(NSError *error);

/** 音频播放器 */
@property (nonatomic, strong) AVAudioPlayer    *audioPlayer;

@end


@implementation MWPlayer

//+ (instancetype)sharePlayer {
//    static MWPlayer *player;
//    static dispatch_once_t onceToken;
//    dispatch_once(&onceToken, ^{
//        player = MWPlayer.new;
//    });
//    return player;
//}
//
//
///// 预加载音视频数据，下载完成后自动保存到本地，不会播放
//+ (void)preloadingItem:(MWPlayerItem *)item {
//    if (!item) {
//        return;
//    }
//
//    if (item.localPath.length) {
//        // 已下载完成，修改状态为已下载
//        item.itemStatus = MWPlayerItemStatusLoaded;
//
//    } else {
//        // 如果已经处于预加载中，忽略
//        if (item.itemStatus == MWPlayerItemStatusPreLoading) {
//            return;
//        }
//
//        // 开始或继续下载任务
//        if (!item.task) {
//            item.task = [MWDownloader taskWithUrl:item.url progress:nil completion:^(NSString *path, NSError *error) {
//                if (!error) {
//                    // 下载完成
//                    item.itemStatus = MWPlayerItemStatusLoaded;
//                } else {
//                    // 下载失败，因为是预加载，这里不要改变状态，避免影响到UI的展示
//                    item.itemStatus = MWPlayerItemStatusFailed;
//                }
//            }];
//        }
//        [MWDownloader startTask:item.task priority:(MWDownloaderPriorityLow)];
//    }
//}
//
///// 播放音视频数据
//+ (void)playItem:(MWPlayerItem *)item completion:(void(^)(NSError *error))completion {
//    if (!item) {
//        return;
//    }
//
//    if (item.localPath.length) {
//        // 已下载完成，使用播放器播放
//        item.itemStatus = MWPlayerItemStatusLoaded;
//
//    } else {
//        // 如果已经处于预加载中，忽略
//        if (item.itemStatus == MWPlayerItemStatusPreLoading) {
//            return;
//        }
//
//        // 开始或继续下载任务
//        if (!item.task) {
//            item.task = [MWDownloader taskWithUrl:item.url progress:nil completion:^(NSString *path, NSError *error) {
//                if (!error) {
//                    // 下载完成
//                    item.itemStatus = MWPlayerItemStatusLoaded;
//                } else {
//                    // 下载失败，因为是预加载，这里不要改变状态，避免影响到UI的展示
//                    item.itemStatus = MWPlayerItemStatusFailed;
//                }
//            }];
//        }
//        [MWDownloader startTask:item.task priority:(MWDownloaderPriorityLow)];
//    }
//}
//
///// 暂停当前正在播放的音视频
//+ (void)pause {
//
//}
//
///// 停止当前正在播放的音视频
//+ (void)stop {
//
//}



@end
