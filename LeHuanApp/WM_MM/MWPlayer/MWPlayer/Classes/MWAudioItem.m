//
//  MWAudioItem.m
//  MWPlayer
//
//  Created by apple on 2022/1/24.
//

#import "MWAudioItem.h"
#import "MWAudioItem+Extension.h"

@implementation MWAudioItem

#pragma mark - 初始化
- (instancetype)init {
    if (self = [super init]) {
        _usingAudioSessionOutput = YES;
    }
    return self;
}

/// 构造item
+ (instancetype)itemWithUrl:(NSString *)url duration:(int)duration {
    MWAudioItem *item = MWAudioItem.new;
    // 默认不循环播放
    item.loopsPlayer = NO;
    item.url = url;
    item.duration = duration;
    return item;
}


#pragma mark - Setter
- (void)setUrl:(NSString *)url {
    if (_url != url) {
        _url = url;
        if ([MWDownloadGroup isBlockFile:url]) self.status = MWPlayerStatusBlock;
    }
}

/// 更新状态
- (void)updatePlayerStatus:(MWPlayerStatus)status {
    if (self.status == status) return;
    self.status = status;
}

- (void)updateItemStatus:(MWPlayerItemStatus)itemStatus {
    if (self.itemStatus == itemStatus) return;

    switch (itemStatus) { 
        case MWPlayerItemStatusLoaded: {
            if (self.itemStatus < MWPlayerItemStatusLoaded) {
                self.itemStatus = MWPlayerItemStatusLoaded;
            }
        }
            break;
            
        default:
            self.itemStatus = itemStatus;
            break;
    }
}


#pragma mark - Getter

- (NSString *)localPath {
    if (!_localPath && _url.length) {
        if ([_url containsString:NSHomeDirectory()]) {
            _localPath = _url;
        } else if (![NSURL URLWithString:_url].scheme) {
            _localPath = [NSString stringWithFormat:@"%@%@", NSHomeDirectory(), _url];
        } else {
            _localPath = [MWDownloadGroup filePathForUrl:_url];
        }
    }
    return _localPath;
}

/// 是否正在播放
- (BOOL)isPlaying {
    return self.status == MWPlayerStatusPlaying;
}



@end
