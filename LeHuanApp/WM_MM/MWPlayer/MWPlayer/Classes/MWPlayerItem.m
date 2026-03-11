//
//  MWPlayerItem.m
//  MWPlayer
//
//  Created by apple on 2022/1/25.
//

#import "MWPlayerItem.h"

@implementation MWPlayerItem

/// 是否正在播放
- (BOOL)isPlaying {
    return self.status == MWPlayerStatusPlaying;
}


@end
