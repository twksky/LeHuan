//
//  GCRtcClient+Alerter.h
//  GCRtc
//
//  Created by alfie on 2022/7/7.
//
//  弹窗逻辑

#import "GCRtcClient.h"

@interface GCRtcClient (ReportEvent)

// 服务器异常通知
- (void)reportSeverExceptEvent;

// 对方拒绝埋点
- (void)reportRemoteRejectEvent;


- (void)reportCancelEvent;

// 通话时长
- (void)reportVideoTimeEvent;

// 超时未接听
- (void)reportNoResponseEvent;

// 成功接听
- (void)reportAcceptSuccessEvent;

// 主动挂断
- (void)reportHangUpActiveEvent;

@end



