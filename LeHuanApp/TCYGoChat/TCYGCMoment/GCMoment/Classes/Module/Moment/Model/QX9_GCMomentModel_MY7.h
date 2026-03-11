//
//  GCMomentModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/10.
//
// 动态列表相关model

#import <Foundation/Foundation.h>
#import <GCPublic/GCPhotoModel.h>
#import <GCPublic/GCVideoModel.h>
#import <GCPublic/GCLocationModel.h>
#import <GCPublic/GCUserModel.h>
#import "GCMomentDefines.h"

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

NS_ASSUME_NONNULL_BEGIN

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
@property (nonatomic, strong) GCUserModel *owner;
@end


@interface TCYGCMomentSignatureModel : NSObject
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

NS_ASSUME_NONNULL_END
