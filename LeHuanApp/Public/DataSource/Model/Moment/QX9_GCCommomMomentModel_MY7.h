//
//  QX9_GCCommomMomentModel_MY7.h
//  AFBrowser
//
//  Created by Apple on 2024/3/5.
//

#import <Foundation/Foundation.h>
#import "GCPhotoModel.h"
#import "GCVideoModel.h"
#import "GCLocationModel.h"
#import "TAUserModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCommomMomentModel_MY7 : NSObject

//用户id
@property (nonatomic, assign) int64_t userId;
//动态id
@property (nonatomic, assign) int64_t momentId;
//创建时间
@property (nonatomic, assign) int64_t createTime;
//动态类型
@property (nonatomic, assign) NSInteger contentType;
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
@property (nonatomic, assign) NSInteger status;
//是否点赞
@property (nonatomic, assign) BOOL praised;
//图片信息
@property (nonatomic, copy) NSArray<GCPhotoModel *> *pictures;
//视频信息
@property (nonatomic, strong) GCVideoModel *video;
//位置信息
@property (nonatomic, strong) GCLocationModel *location;
//签名信息
//@property (nonatomic, strong) GCMomentSignatureModel *signature;
//发布者
@property (nonatomic, strong) TAUserModel *owner;
@end

NS_ASSUME_NONNULL_END
