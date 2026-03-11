//
//  MWAudioItem.h
//  MWPlayer
//
//  Created by apple on 2022/1/24.
//
//  音频数据

#import <Foundation/Foundation.h>
#import "MWPlayerDefine.h"

@interface MWAudioItem : NSObject

/** 音频/视频 下载地址 */
@property (nonatomic, copy) NSString         *url;

/** 时长，毫秒 */
@property (nonatomic, assign) int64_t        duration;

/** 已播放时长，毫秒 */
@property (nonatomic, assign) int64_t        currentTime;

/** 播放进度 */
@property (nonatomic, assign) float          progress;

/** 是否允许使用AudioSession来自动切换音频输出，默认YES */
@property (nonatomic, assign) BOOL           usingAudioSessionOutput;

/** userInfo，自定义参数 */
@property (strong, nonatomic) id             userInfo;

/** userInfo，自定义参数，弱引用 */
@property (weak, nonatomic) id               weakUserInfo;

@property (nonatomic, assign)BOOL loopsPlayer;


/// 构造item
+ (instancetype)itemWithUrl:(NSString *)url duration:(int)duration;

/// 获取播放器状态
- (MWPlayerStatus)status;

/// 是否正在播放
- (BOOL)isPlaying;

@end



