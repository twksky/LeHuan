//
//  GCMomentNotificationModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/22.
//
// 动态通知相关model

#import <Foundation/Foundation.h>
#import "QX9_GCMomentModel_MY7.h"
#import "TCYGCMomentCommentListModel.h"
#import "GCMomentDefines.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentNotificationModel_MY7 : NSObject
//互动人
@property (nonatomic, assign) int64_t actionUserId;
//通知类型
@property (nonatomic, assign) GCMomentNotifyType actionType;
//行为所产生记录id
@property (nonatomic, assign) int64_t actionObjectId;
//产生数据对应的id
@property (nonatomic, assign) int64_t objectId;
//产生数据源类型
@property (nonatomic, assign) GCMomentNotifySrcType objectType;
//时间戳，毫秒
@property (nonatomic, assign) int64_t timestamp;
//互动用户信息
@property (nonatomic, strong) GCUserModel *actionUser;
//动态信息
@property (nonatomic, strong) QX9_GCMomentModel_MY7 *moment;
//评论信息
@property (nonatomic, strong) QX9_GCMomentCommentModel_MY7 *comment;
@end

@interface TCYGCMomentNotificationListModel : NSObject
//动态数据列表
@property (nonatomic, copy) NSArray<QX9_GCMomentNotificationModel_MY7 *> *items;
//下一页的position参数
@property (nonatomic, assign) int64_t nextPos;
//是否还有下一页
@property (nonatomic, assign) BOOL hasNext;
@end

@interface GCMomentNotificationMark : NSObject
// 是否有未读通知
@property (nonatomic, assign) BOOL hasUnread;
//未读通知数量
@property (nonatomic, assign) int32_t count;
//是否有红点
@property (nonatomic, assign) BOOL hasRedDot;
@end

NS_ASSUME_NONNULL_END
