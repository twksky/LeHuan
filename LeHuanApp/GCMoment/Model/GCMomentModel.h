//
//  GCMomentModel.h
//  LeHuanApp
//
//  Created by twksky on 2025/2/25.
//

#import <Foundation/Foundation.h>
#import "TAUserModel.h"
#import "GCMomentDefines.h"

@class QX9_GCMomentModel_MY7;

typedef NS_ENUM(NSUInteger, GCMomentCommentType) {
    GCMomentCommentTypeNone,
    GCMomentCommentTypeText = 1, //文本
};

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
@property (nonatomic, strong) TAUserModel *owner;
//被回复者
@property (nonatomic, strong) TAUserModel *targetUserInfo;
//是否为沙发（自定义）
@property (nonatomic, assign) BOOL isSofa;
//是否为楼主（自定义）
@property (nonatomic, assign) BOOL isSelf;

@end

@interface GCMomentCommentListModel : NSObject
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


@interface QX9_GCMomentDetailModel_MY7 : NSObject
//动态内容
@property (nonatomic, strong) QX9_GCMomentModel_MY7 *moment;
//是否已关注动态所有者
@property (nonatomic, assign) BOOL followed;
//是否已屏蔽
@property (nonatomic, assign) BOOL blocked;
@end


@interface QX9_GCMomentPraiseModel_MY7 : NSObject
//用户信息
@property (nonatomic, strong) TAUserModel *user;
//点赞事件戳
@property (nonatomic, assign) int64_t timestamp;
@end

@interface QX9_GCMomentPraiseListModel_MY7 : NSObject
//用户表
@property (nonatomic, copy) NSArray<QX9_GCMomentPraiseModel_MY7 *> *items;
//下一页的position参数
@property (nonatomic, assign) int64_t nextPos;
//是否还有下一页
@property (nonatomic, assign) BOOL hasNext;
@end

typedef NS_ENUM(NSUInteger, GCMomentContentType) {
    GCMomentContentTypeNone,
    GCMomentContentTypeText = 1,      //文本
    GCMomentContentTypePhoto = 2,     //图片
    GCMomentContentTypeTextPhoto = 3, //文本+图片
    GCMomentContentTypeVideo = 4,     //视频
    GCMomentContentTypeTextVideo = 5, //文本+视频
    GCMomentContentTypeSignature = 1024, //签名
};

@class GCMomentSignatureModel;

@interface QX9_GCMomentModel_MY7 : NSObject
//用户id
@property (nonatomic, assign) int64_t userId;
//动态id
@property (nonatomic, assign) int64_t momentId;
//创建时间
@property (nonatomic, assign) int64_t createTime;
//动态类型
@property (nonatomic, assign) GCMomentContentType contentType;
//动态文本
@property (nonatomic, copy) NSString *text;
//评论数
@property (nonatomic, assign) int32_t commentNum;
//点赞数
@property (nonatomic, assign) int32_t praiseNum;
//游览数
@property (nonatomic, assign) int32_t visitNum;
//转发数
@property (nonatomic, assign) int32_t repostNum;
//状态
@property (nonatomic, assign) GCMomentStatus status;
//是否点赞
@property (nonatomic, assign) BOOL praised;
//图片信息
@property (nonatomic, copy) NSArray<GCPhotoModel *> *pictures;
//视频信息
@property (nonatomic, strong) GCVideoModel *video;
//位置信息
@property (nonatomic, strong) GCLocationModel *location;
//签名信息
@property (nonatomic, strong) GCMomentSignatureModel *signature;
//发布者
@property (nonatomic, strong) TAUserModel *owner;
@end


@interface GCMomentSignatureModel : NSObject
//签名文本
@property (nonatomic, copy) NSString *text;

@end

@interface GCMomentListModel : NSObject
//动态数据列表
@property (nonatomic, copy) NSArray<QX9_GCMomentModel_MY7 *> *items;
//下一页的position参数
@property (nonatomic, assign) int64_t nextPos;
//是否还有下一页
@property (nonatomic, assign) BOOL hasNext;
//总条数（只有个人动态列表有返回）
@property (nonatomic, assign) int64_t total;
@end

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
@property (nonatomic, strong) TAUserModel *actionUser;
//动态信息
@property (nonatomic, strong) QX9_GCMomentModel_MY7 *moment;
//评论信息
@property (nonatomic, strong) QX9_GCMomentCommentModel_MY7 *comment;
@end

@interface GCMomentNotificationListModel : NSObject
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

@interface QX9_GCReqPublishMomentModel_MY7 : NSObject
//动态类型
@property (nonatomic, assign) GCMomentContentType contentType;
//动态文本
@property (nonatomic, copy, nullable) NSString *text;
//动态图片
@property (nonatomic, copy, nullable) NSArray<GCPhotoModel *> *pictures;
//动态视频
@property (nonatomic, strong, nullable) GCVideoModel *video;
//动态位置
@property (nonatomic, strong, nullable) GCLocationModel *location;

@end

@class GCShieldMomentItem;

@interface QX9_GCShieldMomentListModel_MY7 : NSObject

@property (nonatomic, assign) BOOL hasNext;
@property (nonatomic, assign) int64_t nextPos;

/// 屏蔽列表
@property (nonatomic, strong) NSMutableArray <GCShieldMomentItem *> * items;

@end

@interface GCShieldMomentItem : NSObject

/// 动态数据
@property (nonatomic, strong) QX9_GCMomentModel_MY7 * moment;

/// 屏蔽时间
@property (nonatomic, assign) int64_t blockTime;


@end
