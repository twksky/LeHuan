//
//  GCDownloadService.m
//  GCPublic
//
//  Created by alfie on 2022/2/20.
//

#import "GCDownloadService.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCDataSource.h>

@interface GCDownloadService ()

/** 下载礼物的队列 */
@property (nonatomic, strong) MWDownloadGroup  *giftGroup;

/** 下载视频的队列 */
@property (nonatomic, strong) MWDownloadGroup  *videoGroup;

/** 下载电视墙json的队列 */
@property (nonatomic, strong) MWDownloadGroup  *tvWallGroup;

///相亲房动效
@property (nonatomic, strong) MWDownloadGroup  *matchMarkingGroup;


/** 是否完成预下载礼物 */
@property (nonatomic, assign) BOOL             preloadGiftSuccess;
/** 是否完成预下载相亲房动效 */
@property (nonatomic, assign) BOOL  preloadMatchMarking;

@end


@implementation GCDownloadService

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        // 拉完离线时再触发下载礼物
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(preloadingSyncGift:) name:GCNotification_SyncGiftConfigEnd object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(preloadingMatchMarkingAnimation:) name:GCNotification_FinishGetMatchMakingLevelInfo object:nil];

    }
    return self;
}


#pragma mark - 礼物下载
/// 礼物下载队列，最大并发：2
- (MWDownloadGroup *)giftGroup {
    if (!_giftGroup) {
        _giftGroup = [MWDownloadGroup groupWithName:@"gift" maxConcurrentCount:2];
    }
    return _giftGroup;
}

- (void)preloadingSyncGift:(NSNotification *)noti {
    return;
    
    if (!GCModuleService.isNetWorkReachable) return;
    self.preloadGiftSuccess = NO;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        WeakSelf(self);

        // 遍历礼物列表 构造下载任务
        NSMutableArray <MWDownloadTask *> *giftTasks = NSMutableArray.array;
        for (GCGiftModel *giftItem in noti.object) {
            if (giftItem.dynamicSrc.length) {
                MWDownloadTask *task = [MWDownloadTask taskWithUrl:giftItem.dynamicSrc priority:(MWDownloadPriorityLow) cacheTask:YES progress:nil completion:^(NSString *path, NSError *error) {
                    if (weakself.preloadGiftSuccess) {
                        MWLog(@"-------------------------- 错误 --------------------------");
                    }
                    MWLog(@"-------------------------- 队列礼物下载结束：url = %@， path = %@, error = %@ --------------------------", giftItem.dynamicSrc, path, error);
                }];
                [giftTasks addObject:task];
            }
        }
        
        // 添加下载失败的任务
        NSArray *failedArray = [MWDownloadGroup failedTasksForGroup:@"gift"];
        for (NSString *url in failedArray) {
            MWDownloadTask *task = [MWDownloadTask taskWithUrl:url priority:(MWDownloadPriorityLow) cacheTask:YES progress:nil completion:^(NSString *path, NSError *error) {
                MWLog(@"-------------------------- 失败礼物重下载结束：url = %@， path = %@, error = %@ --------------------------", url, path, error);
            }];
            [giftTasks addObject:task];
        }
        
        // 开始加入队列下载
        MWLog(@"-------------------------- 开始预下载礼物：count = %ld --------------------------", giftTasks.count);
        [self.giftGroup startTasks:giftTasks completion:^(NSArray<NSString *> *successTasks, NSArray *failedTasks) {
            MWLog(@"-------------------------- 预下载礼物结束，successCount = %ld, failedCount = %ld --------------------------", successTasks.count, failedTasks.count);
            weakself.preloadGiftSuccess = YES;
//            if (failedTasks.count) {
//                self.preloadGiftSuccess = NO;
//            }
        }];
    });
}

/// 预下载所有礼物，低优先级
- (void)preloadingGifts {
    
    if (!GCModuleService.isNetWorkReachable) return;
    if (self.preloadGiftSuccess) return;
    // 避免重复触发下载，这里先置为YES
    self.preloadGiftSuccess = YES;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        
        // 遍历礼物列表 构造下载任务
        NSMutableArray <MWDownloadTask *> *giftTasks = NSMutableArray.array;
        NSArray *allGift = [GCCommonDatabase getAllGiftList];
        for (GCGiftModel *giftItem in allGift) {
            if (giftItem.dynamicSrc.length) {
                MWDownloadTask *task = [MWDownloadTask taskWithUrl:giftItem.dynamicSrc priority:(MWDownloadPriorityLow) cacheTask:YES progress:nil completion:nil];
                [giftTasks addObject:task];
            }
        }
        
        // 添加下载失败的任务
        NSArray *failedArray = [MWDownloadGroup failedTasksForGroup:@"gift"];
        for (NSString *url in failedArray) {
            MWDownloadTask *task = [MWDownloadTask taskWithUrl:url priority:(MWDownloadPriorityLow) cacheTask:YES progress:nil completion:nil];
            [giftTasks addObject:task];
        }
        
        // 开始加入队列下载
        MWLog(@"-------------------------- 开始预下载礼物：count = %ld --------------------------", giftTasks.count);
        WeakSelf(self);
        [self.giftGroup startTasks:giftTasks completion:^(NSArray<NSString *> *successTasks, NSArray *failedTasks) {
            MWLog(@"-------------------------- 预下载礼物结束，successCount = %ld, failedCount = %ld --------------------------", successTasks.count, failedTasks.count);
            if (failedTasks.count) {
                weakself.preloadGiftSuccess = NO;
            }
        }];
    });
}

/// 下载某个礼物，高优先级
- (void)loadingGift:(NSString *)giftUrl completion:(MWDownloadCompletion)completion {
    MWDownloadTask *task = [MWDownloadTask taskWithUrl:giftUrl priority:(MWDownloadPriorityHigh) cacheTask:NO progress:nil completion:completion];
    [self.giftGroup startTask:task];
}


#pragma mark - 下载视频
/// 礼物下载队列，最大并发：2
- (MWDownloadGroup *)videoGroup {
    if (!_videoGroup) {
        _videoGroup = [MWDownloadGroup groupWithName:@"video" maxConcurrentCount:2];
    }
    return _videoGroup;
}

/// 预下载视频
- (void)preloadingVideo:(NSString *)videoUrl {
    if (!GCModuleService.isNetWorkReachable) return;
    MWDownloadTask *task = [MWDownloadTask taskWithUrl:videoUrl priority:(MWDownloadPriorityLow) cacheTask:NO progress:nil completion:^(NSString *path, NSError *error) {
        if (error) {
            MWLog(@"-------------------------- 预下载视频错误，%@ --------------------------", error);
        } else {
            MWLog(@"-------------------------- 预下载视频成功，%@ -- %@ --------------------------", videoUrl, path);
        }
    }];
    [self.videoGroup startTask:task];
}

/// 下载视频
- (void)loadingVideo:(NSString *)videoUrl progress:(void (^)(NSProgress *))progress completion:(void (^)(NSString *url, NSError *error))completion {
    MWDownloadTask *task = [MWDownloadTask taskWithUrl:videoUrl priority:(MWDownloadPriorityHigh) cacheTask:NO progress:nil completion:completion];
    [self.videoGroup startTask:task];
}


#pragma mark - 下载电视墙json
/// 电视墙json下载队列
- (MWDownloadGroup *)tvWallGroup {
    if (!_tvWallGroup) {
        _tvWallGroup = [MWDownloadGroup groupWithName:@"tvWall" maxConcurrentCount:3];
    }
    return _tvWallGroup;
}

/// 下载电视墙json动画，高优先级
- (void)downloadTVJsonFileWithUrl:(NSString *)fileUrl completion:(MWDownloadCompletion)completion{
    MWDownloadTask *task = [MWDownloadTask taskWithUrl:fileUrl priority:(MWDownloadPriorityHighest) cacheTask:NO progress:nil completion:completion];
    [self.tvWallGroup startTask:task];
}


#pragma mark - 下载相亲房动效

- (MWDownloadGroup *)matchMarkingGroup {
    if (!_matchMarkingGroup) {
        _matchMarkingGroup = [MWDownloadGroup groupWithName:@"matchMarkingGroup" maxConcurrentCount:3];
    }
    return _matchMarkingGroup;
}

- (void)preloadingMatchMarkingAnimation:(NSNotification *)noti {
    if (!GCModuleService.isNetWorkReachable) return;
    if (self.preloadMatchMarking) return;
    id obj = noti.object;
    if (!obj) return;
    NSDictionary *dic = [obj yy_modelToJSONObject];
    
    // 避免重复触发下载，这里先置为YES
    self.preloadMatchMarking = YES;
    dispatch_async(dispatch_get_global_queue(0, 0), ^{
        
//        // 遍历礼物列表 构造下载任务
        NSMutableArray <MWDownloadTask *> *aniTasks = NSMutableArray.array;
        NSArray *allGift = [dic valueForKey:@"items"];
        for (NSDictionary *dic in allGift) {
            if ([dic.allKeys containsObject:@"url"]) {
                NSString *str = [dic valueForKey:@"url"];
                if (str.length) {
                    MWDownloadTask *task = [MWDownloadTask taskWithUrl:str priority:(MWDownloadPriorityLow) cacheTask:YES progress:nil completion:nil];
                    [aniTasks addObject:task];
                }
            }
        }

        // 添加下载失败的任务
        NSArray *failedArray = [MWDownloadGroup failedTasksForGroup:@"matchMarkingGroup"];
        for (NSString *url in failedArray) {
            MWDownloadTask *task = [MWDownloadTask taskWithUrl:url priority:(MWDownloadPriorityLow) cacheTask:YES progress:nil completion:nil];
            [aniTasks addObject:task];
        }

        // 开始加入队列下载
        MWLog(@"-------------------------- 开始预下载相亲房动效：count = %ld --------------------------", aniTasks.count);
        WeakSelf(self);
        [self.giftGroup startTasks:aniTasks completion:^(NSArray<NSString *> *successTasks, NSArray *failedTasks) {
            MWLog(@"-------------------------- 预下载相亲房动效结束，successCount = %ld, failedCount = %ld --------------------------", successTasks.count, failedTasks.count);
            if (failedTasks.count) {
                weakself.preloadMatchMarking = NO;
            }
        }];
    });
//}
}

@end
