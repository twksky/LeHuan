//
//  GCRtcClient+Match.h
//  GCRtc
//
//  Created by alfie on 2022/3/2.
//
//  音视频速配逻辑

#import "GCRtcClient.h"
#import "GCRtcClient+Extension.h"

@interface GCRtcClient (Match) <GCRtcMatchViewControllerDelegate>

/// 发起语音速配
- (void)startAudioMatch;

/// 发起视频速配
- (void)startVideoMatch;

/// 开始匹配
- (void)startMatching;

/// 结束语音匹配
- (void)endMatch;



@end



