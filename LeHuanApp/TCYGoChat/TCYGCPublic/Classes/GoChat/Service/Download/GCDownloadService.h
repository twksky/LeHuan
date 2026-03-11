//
//  GCDownloadService.h
//  GCPublic
//
//  Created by alfie on 2022/2/20.
//
//  下载服务

#import <Foundation/Foundation.h>
#import <MWApi/MWDownloadGroup.h>


@interface GCDownloadService : NSObject

/// 预下载所有礼物，低优先级
- (void)preloadingGifts;

/// 主动下载某个礼物，高优先级
- (void)loadingGift:(NSString *)giftUrl completion:(MWDownloadCompletion)completion;

/// 预下载视频
- (void)preloadingVideo:(NSString *)videoUrl;

/// 下载视频
- (void)loadingVideo:(NSString *)videoUrl progress:(void (^)(NSProgress *))progress completion:(void (^)(NSString *url, NSError *error))completion;

/// 下载电视墙json动画，高优先级
- (void)downloadTVJsonFileWithUrl:(NSString *)fileUrl completion:(MWDownloadCompletion)completion;

@end



