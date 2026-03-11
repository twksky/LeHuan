//
//  GCRtcClient+Timer.h
//  GCRtc
//
//  Created by alfie on 2022/2/24.
//

#import "GCRtcClient.h"

@interface GCRtcClient (Timer)

/// 更新通话时长
- (void)updateCallTime;

/// 上报通话时长
- (void)reportCallTime;

@end



