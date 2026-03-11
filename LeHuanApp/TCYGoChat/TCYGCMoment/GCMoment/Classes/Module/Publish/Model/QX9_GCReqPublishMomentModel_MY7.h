//
//  GCReqPublishMomentModel.h
//  Pods
//
//  Created by HuanZheng on 2022/2/13.
//
// 发布动态请求model

#import <Foundation/Foundation.h>
#import "QX9_GCMomentModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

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

NS_ASSUME_NONNULL_END
