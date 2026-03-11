//
//  GCEventUploadModel.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/14.
//
// 记录事件上报的时间

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEventUploadModel_MY7 : NSObject
/*
 ce_task_square=200 // 聊天广场互动(任务)
 ce_task_private_msg=201 // 私信美女(任务)
 */
/// 事件类型
@property (nonatomic, assign) GCEventType event;

/// 下次可上报此事件的时间戳
@property (nonatomic, assign) int64_t nextReportTime;



@end

NS_ASSUME_NONNULL_END
