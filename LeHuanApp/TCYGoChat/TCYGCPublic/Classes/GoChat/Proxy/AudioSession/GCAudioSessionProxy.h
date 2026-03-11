//
//  GCAudioSessionProxy.h
//  GCPublic
//
//  Created by alfie on 2022/1/25.
//
//  AVAudioSession的管理类

#import <Foundation/Foundation.h>
#import <MWPlayer/MWAudioPlayer.h>

@interface GCAudioSessionProxy : NSObject <MWAudioPlayerDelegate>

/// 停止第三方APP播放
- (void)stopOtherAppPlay;

/// 震动
- (void)vibrate;


@end

