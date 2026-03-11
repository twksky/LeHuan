//
//  GCMomentCommentListModel.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/16.
//
// 动态评论列表model

#import <Foundation/Foundation.h>
#import <GCPublic/GCUserModel.h>
#import "GCMomentDefines.h"

typedef NS_ENUM(NSUInteger, GCMomentCommentType) {
    GCMomentCommentTypeNone,
    GCMomentCommentTypeText = 1, //文本
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentCommentModel_MY7 : NSObject
//评论id
@property (nonatomic, assign) int64_t commentId;
//用户ID
@property (nonatomic, assign) int64_t userId;
//对应动态ID
@property (nonatomic, assign) int64_t momentId;
//评论时间戳（毫秒）
@property (nonatomic, assign) int64_t createTime;
//评论传0，回复别人评论传被回复的人的id
@property (nonatomic, assign) int64_t targetUserId;
//评论传0，回复别人评论传被回复的评论id
@property (nonatomic, assign) int64_t targetCommentId;
//评论类型
@property (nonatomic, assign) GCMomentCommentType contentType;
//评论内容
@property (nonatomic, copy) NSString *content;
//状态
@property (nonatomic, assign) GCMomentStatus status;
//评论者
@property (nonatomic, strong) GCUserModel *owner;
//被回复者
@property (nonatomic, strong) GCUserModel *targetUserInfo;
//是否为沙发（自定义）
@property (nonatomic, assign) BOOL isSofa;
//是否为楼主（自定义）
@property (nonatomic, assign) BOOL isSelf;

@end

@interface TCYGCMomentCommentListModel : NSObject
//评论表
@property (nonatomic, copy) NSArray<QX9_GCMomentCommentModel_MY7 *> *items;
//下一页的position参数
@property (nonatomic, assign) int64_t nextPos;
//是否还有下一页
@property (nonatomic, assign) BOOL hasNext;
@end

@interface GCMomentAddCommentModel: NSObject
//动态id
@property (nonatomic, assign) int64_t momentId;
//评论传0，回复别人评论传被回复的人的id
@property (nonatomic, assign) int64_t targetUserId;
//评论传0，回复别人评论传被回复的评论id
@property (nonatomic, assign) int64_t targetCommentId;
//评论类型
@property (nonatomic, assign) GCMomentCommentType contentType;
//内容
@property (nonatomic, copy) NSString *content;

@end

NS_ASSUME_NONNULL_END
