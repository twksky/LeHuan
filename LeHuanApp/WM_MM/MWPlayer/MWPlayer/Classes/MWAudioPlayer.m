//
//  MWAudioPlayer.m
//  MWPlayer
//
//  Created by apple on 2022/1/24.
//

#import "MWAudioPlayer.h"
#import <AVFoundation/AVFoundation.h>
#import "MWAudioItem+Extension.h"
#import <AFModule/AFDeviceObserver.h>
#import <AFModule/AFTimer.h>

@interface MWAudioPlayer () <AVAudioPlayerDelegate>

/** 进度回调间隔时间 */
@property (nonatomic, assign) int64_t     interval;

/** 播放进度回调 */
@property (nonatomic, copy) MWAudioPlayerProgress progress;

/** 播放回调 */
@property (nonatomic, copy) void (^completion)(NSError *error);

/** 音频播放器 */
@property (nonatomic, strong) AVAudioPlayer    *player;

/** 记录当前选中的Item */
@property (nonatomic, weak) MWAudioItem       *selectedItem;

/** 代理 */
@property (nonatomic, weak) id <MWAudioPlayerDelegate> delegate;

/** 下载队列 */
@property (nonatomic, strong) MWDownloadGroup  *downloadGroup;

/** 定时器 */
@property (nonatomic, strong) AFTimer          *timer;

@end


#ifdef DEBUG
#define MWPlayerLog NSLog
#else
#define MWPlayerLog
#endif


@implementation MWAudioPlayer
static void *MWPlayerQueueKey = &MWPlayerQueueKey;

#pragma mark - 生命周期
+ (instancetype)sharePlayer {
    static MWAudioPlayer *player;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        player = MWAudioPlayer.new;
    });
    return player;
}

- (void)destroy {
    
    _selectedItem = nil;
    if (_player) {
        [_player stop];
//            _player.delegate = nil;
//            _player = nil;
    }
}


/// 代理
+ (void)setDelegate:(id<MWAudioPlayerDelegate>)delegate {
    [self.sharePlayer setDelegate:delegate];
}

+ (id<MWAudioPlayerDelegate>)delegate {
    return [self.sharePlayer delegate];
}


#pragma mark - Getter
/// 播放器的解码和下载都是异步的，这里使用串行队列来保证播放器操作任务的同步
- (dispatch_queue_t)playerQueue {
    static dispatch_queue_t queue;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        queue = dispatch_queue_create("com.MWPlayer.AudioPlayerQueue", DISPATCH_QUEUE_SERIAL);
        dispatch_queue_set_specific(queue, MWPlayerQueueKey, &MWPlayerQueueKey, NULL);
    });
    return queue;
}

/// 解码并发队列
- (dispatch_queue_t)prepareQueue {
    static dispatch_queue_t queue;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        queue = dispatch_queue_create("com.MWPlayer.AudioPrepareQueue", DISPATCH_QUEUE_CONCURRENT);
    });
    return queue;
}

/// 下载队列
- (MWDownloadGroup *)downloadGroup {
    if (!_downloadGroup) {
        _downloadGroup = [MWDownloadGroup groupWithName:MWAudioPlayer.downloadGroup maxConcurrentCount:3];
    }
    return _downloadGroup;
}

/// 获取MWDownloadGroup下载队列名称
+ (NSString *)downloadGroup {
    return @"com.MWPlayer.AudioItem";
}

/// 在串行队列下执行异步任务
+ (void)safe_performAsyncBlock:(dispatch_block_t)block {
    if (dispatch_get_specific(MWPlayerQueueKey)) {
        block();
    } else {
        dispatch_async(MWAudioPlayer.sharePlayer.playerQueue, block);
    }
}

/// 返回当前的音频Item
+ (MWAudioItem *)audioItem {
    return MWAudioPlayer.sharePlayer.selectedItem;
}


#pragma mark - 下载
/// 预加载音视频数据，下载完成后自动保存到本地，不会播放
+ (void)preloadingItem:(MWAudioItem *)item {
    [self.sharePlayer preloadingItem:item];
}

/// 预加载音视频数据，下载完成后自动保存到本地，不会播放
- (void)preloadingItem:(MWAudioItem *)item {
    [MWAudioPlayer safe_performAsyncBlock:^{
        if (!item) return;

        if (item.localPath.length) {
            // 已下载完成，修改状态为已下载
            [item updateItemStatus:MWPlayerItemStatusLoaded];
        } else {
            // 如果已经处于加载中，忽略
            if (item.itemStatus == MWPlayerItemStatusPreloading || item.itemStatus == MWPlayerItemStatusLoading) return;
            // 开始或继续下载任务
            [self downloadItem:item priority:MWDownloadPriorityLow];
        }
    }];
}

/// 开始下载任务
- (void)downloadItem:(MWAudioItem *)item priority:(MWDownloadPriority)priority {

//    if (!item) return;
//    MWAudioItem *loadingItem = item;
//    if (!loadingItem.task) {
//        loadingItem.task = [MWDownloadTask taskWithUrl:loadingItem.url priority:priority cacheTask:NO progress:nil completion:^(NSString *path, NSError *error) {
//            if (error) {
//                // 下载失败
//                [self onLoadFailed:loadingItem error:error block:error.code == MWDownloadBlockCode];
//            } else {
//                // 下载完成后，要判断用户选中的Item没有变化，则直接播放
//                [self onLoadSuccess:loadingItem];
//            }
//        }];
//    }
//    [self.downloadGroup startTask:loadingItem.task];
}

/// 下载失败处理
- (void)onLoadFailed:(MWAudioItem *)loadingItem error:(NSError *)error block:(BOOL)block {
//    [loadingItem updateItemStatus:MWPlayerItemStatusFailed];
//    if (loadingItem == self.selectedItem) {
//        [self completionError:error];
//        [loadingItem updatePlayerStatus:block ? MWPlayerStatusBlock : MWPlayerStatusFailed];
//    } else {
//        [loadingItem updatePlayerStatus:block ? MWPlayerStatusBlock : MWPlayerStatusNormal];
////                    if (loadingItem.status != MWPlayerStatusNormal) {
//            // 不是选中的item，加载失败是否要显示失败？
////                        [loadingItem updatePlayerStatus:MWPlayerStatusFailed];
////                    }
//    }
}

/// 下载成功处理
- (void)onLoadSuccess:(MWAudioItem *)loadingItem {
    if (loadingItem == self.selectedItem) {
        [self prepare:NO];
    } else {
        [loadingItem updateItemStatus:MWPlayerItemStatusLoaded];
        [loadingItem updatePlayerStatus:MWPlayerStatusNormal];
    }
}


#pragma mark - 解码
/// 同步解码
//- (BOOL)prepare:(BOOL)isRetry {
//    MWPlayerLog(@"-------------------------- 开始解码 --------------------------");
//    [self.selectedItem updateItemStatus:MWPlayerItemStatusPrepare];
//    [self.selectedItem updatePlayerStatus:MWPlayerStatusLoading];
//    NSString *path = self.selectedItem.localPath;
//    if (!path.length) {
//        [self.selectedItem updateItemStatus:MWPlayerItemStatusFailed];
//        [self.selectedItem updatePlayerStatus:MWPlayerStatusFailed];
//        [self completionError:[NSError errorWithDomain:@"MWAudioPlayer" code:80400 userInfo:@{@"error" : @"播放语音错误：path为空"}]];
//        return NO;
//    }
//    NSError *error;
//    self.player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL URLWithString:path] error:&error];
//    self.player.delegate = self;
//    if (error) {
//        [self.selectedItem updateItemStatus:MWPlayerItemStatusFailed];
//        [self.selectedItem updatePlayerStatus:MWPlayerStatusFailed];
//        MWPlayerLog(@"-------------------------- 初始化语音播放器错误：%@ -- %@ --------------------------", path, error);
//        [self completionError:error];
//        return NO;
//    }
//    if (!self.player.prepareToPlay) {
//        if (!isRetry) {
//            if ([MWAudioPlayer.delegate respondsToSelector:@selector(convertFormatIfPrepareAudioFailed:)]) {
//                if ([MWAudioPlayer.delegate convertFormatIfPrepareAudioFailed:path]) {
//                    return [self prepare:YES];
//                }
//            }
//        }
//        MWPlayerLog(@"-------------------------- 解码失败：%@ -- %@ --------------------------", self.player, path);
//        [self.selectedItem updateItemStatus:MWPlayerItemStatusFailed];
//        [self.selectedItem updatePlayerStatus:MWPlayerStatusFailed];
//        [self completionError:[NSError errorWithDomain:path code:80401 userInfo:@{@"msg" : @"解码失败"}]];
//        return NO;
//    }
//    self.player.numberOfLoops = 0;
//    [self.selectedItem updateItemStatus:MWPlayerItemStatusPrepareDone];
//    MWPlayerLog(@"-------------------------- 解码完成：%@ -- %@ --------------------------", self.player, path);
//    return YES;
//}

/// 异步解码
- (void)prepare:(BOOL)isRetry {
    MWPlayerLog(@"-------------------------- 开始解码 --------------------------");
    MWAudioItem *selectedItem = self.selectedItem;
    [self.selectedItem updateItemStatus:MWPlayerItemStatusPrepare];
    [self.selectedItem updatePlayerStatus:MWPlayerStatusLoading];
    NSString *path = self.selectedItem.localPath;
    if (!path.length) {
        NSError *error = [NSError errorWithDomain:@"MWAudioPlayer" code:80400 userInfo:@{@"error" : @"播放语音错误：path为空"}];
        [self prepareDoneWithError:error player:nil selectedItem:selectedItem path:path];
        return;
    }
    NSError *error;
    AVAudioPlayer *player = [[AVAudioPlayer alloc] initWithContentsOfURL:[NSURL URLWithString:path] error:&error];
    player.delegate = self;
    if (error) {
        MWPlayerLog(@"-------------------------- 初始化语音播放器错误：%@ -- %@ --------------------------", path, error);
        [self prepareDoneWithError:error player:nil selectedItem:selectedItem path:path];
        return;
    }
    dispatch_async(self.prepareQueue, ^{
        BOOL prepareToPlay = player.prepareToPlay;
        [MWAudioPlayer safe_performAsyncBlock:^{
            // item已经切换
            if (selectedItem != self.selectedItem) {
                [selectedItem updatePlayerStatus:MWPlayerStatusNormal];
                if (selectedItem.itemStatus > MWPlayerItemStatusLoaded) {
                    selectedItem.itemStatus = MWPlayerItemStatusLoaded;
                }
                return;
            }
            // item未切换
            if (!prepareToPlay) {
                // 解码失败
                if (!isRetry) {
                    if ([MWAudioPlayer.delegate respondsToSelector:@selector(convertFormatIfPrepareAudioFailed:)]) {
                        // 重试解码
                        if ([MWAudioPlayer.delegate convertFormatIfPrepareAudioFailed:path]) {
                            [self prepare:YES];
                            return;
                        }
                    }
                }
                MWPlayerLog(@"-------------------------- 解码失败：%@ -- %@ --------------------------", player, path);
                NSError *error = [NSError errorWithDomain:path code:80401 userInfo:@{@"msg" : @"解码失败"}];
                [self prepareDoneWithError:error player:nil selectedItem:selectedItem path:path];
            } else {
                [self prepareDoneWithError:nil player:player selectedItem:selectedItem path:path];
            }
        }];
    });
}

/// 解码完成回调
- (void)prepareDoneWithError:(NSError *)error player:(AVAudioPlayer *)player selectedItem:(MWAudioItem *)selectedItem path:(NSString *)path {
    // 解码失败
    if (error) {
        [self.selectedItem updateItemStatus:MWPlayerItemStatusFailed];
        [self.selectedItem updatePlayerStatus:MWPlayerStatusFailed];
        [self completionError:error];
        return;
    }
    // 解码成功，开始播放
    MWPlayerLog(@"-------------------------- 解码完成：%@ -- %@ --------------------------", player, path);
    if (selectedItem == self.selectedItem) {
        [selectedItem updateItemStatus:MWPlayerItemStatusPrepareDone];
        if(selectedItem.loopsPlayer){
            player.numberOfLoops = -1;
        }else{
            // 默认不循环播放
            player.numberOfLoops = 0;
        }
        self.player = player;
        [self play];
    } else {
        [selectedItem updatePlayerStatus:MWPlayerStatusNormal];
        if (selectedItem.itemStatus > MWPlayerItemStatusLoaded) {
            selectedItem.itemStatus = MWPlayerItemStatusLoaded;
        }
    }
}


#pragma mark - 播放
/// 播放音频数据
+ (void)playAudioItem:(MWAudioItem *)item completion:(void(^)(NSError *error))completion {
    [MWAudioPlayer.sharePlayer playItem:item progressTimeInterval:0 progress:nil completion:completion];

}

+ (void)playAudioItem:(MWAudioItem *)item progressTimeInterval:(int64_t)interval progress:(MWAudioPlayerProgress)progress completion:(void(^)(NSError *error))completion {
    [MWAudioPlayer.sharePlayer playItem:item progressTimeInterval:interval progress:progress completion:completion];
}

/// 播放音频数据
- (void)playItem:(MWAudioItem *)item progressTimeInterval:(int64_t)interval progress:(MWAudioPlayerProgress)progress completion:(void(^)(NSError *error))completion {
    
    [MWAudioPlayer safe_performAsyncBlock:^{
        if (self.selectedItem != item) [self stop];
        if (progress) {
            MWAudioPlayer.sharePlayer.interval = interval;
            MWAudioPlayer.sharePlayer.progress = progress;
//            MWAudioPlayer.sharePlayer.timer = [AFTimer GCDTimerWithInterval:interval/1000.0 target:MWAudioPlayer.sharePlayer selector:@selector(timerAction) userInfo:nil repeats:YES queue:dispatch_get_main_queue()];
            MWAudioPlayer.sharePlayer.timer = [AFTimer timerWithTimeInterval:interval/1000.0 target:MWAudioPlayer.sharePlayer selector:@selector(timerAction) userInfo:nil repeats:YES forMode:(NSRunLoopCommonModes)];
        }
        self.completion = completion;
        // item为空
        if (!item) {
            [self completionError:[NSError errorWithDomain:@"MWAudioPlayer" code:80400 userInfo:@{@"error" : @"播放语音错误：path为空"}]];
            return;
        }
        
        self.selectedItem = item;
        if (item.localPath.length) {
            // 已完成下载，判断Item的数据状态
            switch (item.itemStatus) {
                    // 解码中，则直接忽略
                case MWPlayerItemStatusPrepare: {
                }
                    break;
                    
                    // 解码完成，可直接播放
                case MWPlayerItemStatusPrepareDone: {
                    [self play];
                }
                    break;
                    
                    // 其他状态，开始解码
                default: {
                    [self prepare:NO];
                }
                    break;
            }
            
        } else {
            
            // 未完成下载，开启下载任务并提高下载优先级
//                    if (!TKPublicModuleService.isNetWorkReachable) {
//                        //MWToast.showMsg(kNetWorkReachableWords);
//                        return;
//                    }
            [self.selectedItem updateItemStatus:MWPlayerItemStatusLoading];
            [self.selectedItem updatePlayerStatus:MWPlayerStatusLoading];
            [self downloadItem:self.selectedItem priority:MWDownloadPriorityHigh];
        }
    }];
}

/// 开始播放
- (void)play {
    if ([MWAudioPlayer.delegate respondsToSelector:@selector(shouldPlayAudio:)]) {
        if (![MWAudioPlayer.delegate shouldPlayAudio:self.selectedItem]) {
            [self pause];
            return;
        }
    }
    if (self.selectedItem.usingAudioSessionOutput) {
        if (AFDeviceObserver.usingAudioPort) {
            MWPlayerLog(@"-------------------------- 准备播放：使用耳机 --------------------------");
            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionAllowBluetooth error:nil];
        } else {
            MWPlayerLog(@"-------------------------- 准备播放：使用扬声器 --------------------------");
            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:nil];
            [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionAllowBluetooth error:nil];
            [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
        }
        [AVAudioSession.sharedInstance setActive:YES error:nil];
    } else {
        MWPlayerLog(@"-------------------------- 准备播放 --------------------------");
    }
    if (!self.player.play) {
        MWPlayerLog(@"-------------------------- 播放语音失败：%@ --------------------------", self.player);
        [self.selectedItem updateItemStatus:MWPlayerItemStatusFailed];
        [self.selectedItem updatePlayerStatus:MWPlayerStatusFailed];
        [self completionError:[NSError errorWithDomain:self.selectedItem.localPath code:80403 userInfo:@{@"msg" : @"播放语音失败"}]];
    } else {
        MWPlayerLog(@"-------------------------- 播放语音成功 --------------------------");
        // 启动定时器
        if (self.progress) {
            dispatch_async(dispatch_get_main_queue(), ^{
                [self.timer fire];
            });
        }
        [self.selectedItem updatePlayerStatus:MWPlayerStatusPlaying];
//        if (self.selectedItem.usingAudioSessionOutput) {
//            if (AFDeviceObserver.usingAudioPort) {
//                MWPlayerLog(@"-------------------------- 播放成功，使用耳机 --------------------------");
//                [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionAllowBluetooth error:nil];
//            } else {
//                MWPlayerLog(@"-------------------------- 播放成功，使用扬声器 --------------------------");
//                [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategorySoloAmbient error:nil];
//                [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionAllowBluetooth error:nil];
//                [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
//            }
//            [AVAudioSession.sharedInstance setActive:YES error:nil];
//        }
    }
}


#pragma mark - 暂停
/// 暂停当前正在播放的音视频
+ (void)pause {
    [MWAudioPlayer.sharePlayer pause];
}

- (void)pause {
    [MWAudioPlayer safe_performAsyncBlock:^{
        [self invalidateTimer];
        [self.selectedItem updatePlayerStatus:MWPlayerStatusNormal];
        if (self.selectedItem.itemStatus > MWPlayerItemStatusLoaded) {
            self.selectedItem.itemStatus = MWPlayerItemStatusLoaded;
        }
        [self.player pause];
        self.selectedItem = nil; // 置空，避免下载完毕后还继续播放
    }];
}


#pragma mark - 停止
/// 停止当前正在播放的音视频
+ (void)stop {
    [self.sharePlayer stop];
}

- (void)stop {
    [MWAudioPlayer safe_performAsyncBlock:^{
        [self invalidateTimer];
        [self.selectedItem updatePlayerStatus:MWPlayerStatusNormal];
        if (self.selectedItem.itemStatus > MWPlayerItemStatusLoaded) {
            self.selectedItem.itemStatus = MWPlayerItemStatusLoaded;
        }
        [self destroy];
    }];
}


#pragma mark - 错误回调
- (void)completionError:(NSError *)error {
    [self invalidateTimer];
    if (self.completion) {
        dispatch_async(dispatch_get_main_queue(), ^{
            self.completion(error);
        });
    }
}


#pragma mark - AVAudioPlayerDelegate
- (void)audioPlayerDidFinishPlaying:(AVAudioPlayer *)player successfully:(BOOL)flag {
    [MWAudioPlayer safe_performAsyncBlock:^{
        MWPlayerLog(@"-------------------------- 结束播放 --------------------------");
        [self completionError:nil];
        [self.selectedItem updatePlayerStatus:(MWPlayerStatusNormal)];
        if (self.selectedItem.itemStatus > MWPlayerItemStatusLoaded) {
            self.selectedItem.itemStatus = MWPlayerItemStatusLoaded;
        }
        MWAudioItem *item = self.selectedItem;
        self.selectedItem = nil;
        if ([self.delegate respondsToSelector:@selector(audioPlayerFinishedPlayItem:)]) {
            [MWAudioPlayer safe_performAsyncBlock:^{
                [self.delegate audioPlayerFinishedPlayItem:item];
            }];
        }
    }];
}

- (void)audioPlayerDecodeErrorDidOccur:(AVAudioPlayer *)player error:(NSError * __nullable)error {
    [MWAudioPlayer safe_performAsyncBlock:^{
        [self completionError:error ?: [NSError errorWithDomain:self.selectedItem.localPath code:80403 userInfo:nil]];
        [self.selectedItem updatePlayerStatus:(MWPlayerStatusFailed)];
        [self.selectedItem updateItemStatus:(MWPlayerItemStatusFailed)];
        self.selectedItem = nil;
    }];
}


#pragma mark - 定时器
/// 播放进度回调
- (void)timerAction {
    dispatch_async(MWAudioPlayer.sharePlayer.playerQueue, ^{
        if (!self.progress) {
            [self invalidateTimer];
            return;
        }
        self.selectedItem.currentTime = self.player.currentTime * 1000;
        if (self.selectedItem.currentTime > self.selectedItem.duration) self.selectedItem.currentTime = self.selectedItem.duration;
        self.selectedItem.progress = self.player.currentTime / self.player.duration;
        self.progress(self.selectedItem, self.selectedItem.progress, self.selectedItem.currentTime, self.selectedItem.duration - self.selectedItem.currentTime);
    });
}

/// 停止定时器
- (void)invalidateTimer {
    [_timer invalidate];
    _progress = nil;
}



@end

/*!
 * @brief 将一条音频数据添加到播放队列
 *
 * @param item 音频数据
 * @return BOOL 是否添加成功
 *
 * @discussion
 * 如果队列中没有正在播放的数据，则会立即开始播放item音频
 * 如果队列中存在正在播放的数据，则item会插入到队列末尾，按照先进先出的顺序逐一播放音频
 * 如果队列播放中，被暂停、停止、播放另一条音频数据（调用 playAudioItem:completion:），则队列的所有音频都将停止播放并移出队列
 */
//+ (BOOL)addAudioItemToPlayingQueue:(MWAudioItem *)item;

