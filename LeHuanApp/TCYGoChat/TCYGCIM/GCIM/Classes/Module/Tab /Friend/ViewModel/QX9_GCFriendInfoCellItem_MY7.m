//
//  GCFriendInfoCellItem.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/14.
//

#import "QX9_GCFriendInfoCellItem_MY7.h"
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/NSString+Extension.h>

@implementation QX9_GCFriendInfoCellItem_MY7

- (void)dealloc {
    [self.audioItem removeObserverBlocks];
    [self removeObserverBlocks];
    [MWAudioPlayer stop];
}

/// 修改音频播放状态 播放-停止 停止-播放
- (void)changePlayState {
    if (self.isPlaying) {
        [MWAudioPlayer stop];
    } else {
        [MWAudioPlayer playAudioItem:self.audioItem completion:nil];
    }
}

/// 创建audioItem
/// @param audioUrl 音频地址
/// @param duration 时长
- (void)setupAudioItemWithUrl:(NSString *)audioUrl duration:(int)duration {
    if (audioUrl.length == 0 || duration == 0) {
        return;
    }
    MWAudioItem *audioItem = [MWAudioItem itemWithUrl:audioUrl duration:duration];
    _audioItem = audioItem;
    [self.audioItem removeObserverBlocks];
    @weakify(self);
    [self.audioItem addObserverBlockForKeyPath:GCKeyPath(self.audioItem, status) block:^(id  _Nonnull obj, NSNumber *  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        @strongify(self);
        NSLog(@"%@-%@", self.name,newVal);
        dispatch_async(dispatch_get_main_queue(), ^{
            switch (newVal.integerValue) {
                    // 播放中
                case MWPlayerStatusPlaying: {
                    self.isPlaying = YES;
                    !self.audioStateChangeHandler ?: self.audioStateChangeHandler(YES);
                }
                    break;
                    
                    // 播放/下载失败
                case MWPlayerStatusFailed:
                case MWPlayerStatusNormal: {
                    self.isPlaying = NO;
                    !self.audioStateChangeHandler ?: self.audioStateChangeHandler(NO);
                }
                    break;
                case MWPlayerStatusLoading:
                    GCLog(@"loading audio");
                    break;
                    
                    // 默认状态
                default:
                    break;
            }
        });
    }];
}

- (void)setIconUrl:(NSString *)iconUrl {
    _iconUrl = [iconUrl gc_imageUrlWithQuality:20];
}

@end
