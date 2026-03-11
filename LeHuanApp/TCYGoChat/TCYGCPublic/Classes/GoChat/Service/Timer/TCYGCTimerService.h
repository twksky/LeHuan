//
//  GCTimerService.h
//  GCPublic
//
//  Created by alfie on 2022/2/18.
//
//  处理全局定时相关逻辑

#import <Foundation/Foundation.h>

@class GCMessage;

@interface TCYGCTimerService : NSObject

/// 添加撤回消息的倒计时更新
- (void)addRecallMsg:(GCMessage *)msg;

#pragma mark - 爱神策略
- (void)startReportCupidMatch;
- (void)stopReportCupidMatch;

@end



