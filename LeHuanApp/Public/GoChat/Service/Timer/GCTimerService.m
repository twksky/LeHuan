//
//  GCTimerService.m
//  GCPublic
//
//  Created by apple on 2022/2/18.
//

#import "GCTimerService.h"
#import "GCDatabase.h"
#import "GCPublic.h"
#import "GCDataSource.h"

@interface GCTimerService ()

/** 撤回消息数组 */
@property (nonatomic, strong) NSMutableArray <GCMessage *>  *recallMsgs;

@end


@implementation GCTimerService

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        self.recallMsgs = NSMutableArray.array;
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationWillEnterForegroundNotification) name:UIApplicationWillEnterForegroundNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationDidEnterBackgroundNotification object:nil];
    }
    return self;
}


#pragma mark - 进入前台，重新执行任务
- (void)applicationWillEnterForegroundNotification {
    for (GCMessage *msg in self.recallMsgs) {
        [self addRecallMsg:msg];
    }
}


#pragma mark - 进入后台，取消任务
- (void)applicationDidEnterBackgroundNotification {

}


#pragma mark - 上报爱神匹配

- (void)startReportCupidMatch {
    [self stopReportCupidMatch];
    if (MWCache.user) {
        [self performSelector:@selector(reportCupidMatch) withObject:nil afterDelay:10 *60];
    }
}

- (void)reportCupidMatch {
    [self startReportCupidMatch];
}

- (void)stopReportCupidMatch {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(reportCupidMatch) object:nil];
}

#pragma mark - 撤回消息
/// 添加撤回消息的倒计时更新，先简单处理倒计时功能，后续再优化
//- (void)addRecallMsg:(GCMessage *)msg {
//    GCRecallMessageContent *content = msg.content;
//    int64_t delay = content.editExpiredTimestamp - NSDate.date.timeIntervalSince1970 * 1000;
//    /// 更新编辑状态
//    if (delay <= 0 || delay > GCKey_RecallEditDuration) {
//        [self updateEditEnableForRecallMsg:msg];
//    } else {
//        if (![self.recallMsgs containsObject:msg]) {
//            [self.recallMsgs addObject:msg];
//        }
//        [self performSelector:@selector(updateEditEnableForRecallMsg:) withObject:msg afterDelay:delay/1000.0];
//    }
//}
///// 更新消息的撤回编辑功能
//- (void)updateEditEnableForRecallMsg:(GCMessage *)msg {
//    
//    GCRecallMessageContent *content = msg.content;
//    content.editEnable = NO;
//    MWDS_Sync(content, editEnable);
//    [GCDatabase updateMessage:msg property:@"content"];
//    if ([self.recallMsgs containsObject:msg]) {
//        [self.recallMsgs removeObject:msg];
//    }
//}



@end

