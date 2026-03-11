//
//  GCReportViewController.h
//  GCReport
//
//  Created by 麦迪逊 on 2022/1/12.
//
//  举报控制器
#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>
NS_ASSUME_NONNULL_BEGIN
@class GCMessage;

@interface QX9_GCReportViewController_MY7 : GCBaseViewController

/** 举报结果*/
@property (nonatomic, copy) void(^reportResultBlock)(BOOL isSuccess);
/**
 *  参数
 */
/** 举报类型 */
@property (nonatomic, assign) GCReportTargetType targetType;
/** 被举报对象的类型id（例如：动态id、评论id等） */
@property (nonatomic, assign) int64_t targetId;
/** 被举报对象的userId */
@property (nonatomic, assign) int64_t beReportedUserId;
/** message(消息前后5条) */
@property (nonatomic, strong) GCMessage *message;
/** 举报原因id */
@property (nonatomic, assign) int64_t reasonId;
@end

NS_ASSUME_NONNULL_END
