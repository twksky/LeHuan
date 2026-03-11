//
//  MWPlayerItem.h
//  MWPlayer
//
//  Created by apple on 2022/1/25.
//
//  视频数据Item

#import <Foundation/Foundation.h>
#import "MWPlayerDefine.h"

@interface MWPlayerItem : NSObject

/** 音频/视频 下载地址 */
@property (nonatomic, copy) NSString         *url;

/** 视频封面图地址 */
@property (nonatomic, copy) NSString         *coverUrl;

/** 时长 */
@property (nonatomic, assign) int            duration;

/** 播放进度 */
@property (nonatomic, assign) float          progress;

/// 获取播放器状态
- (MWPlayerStatus)status;

@end


