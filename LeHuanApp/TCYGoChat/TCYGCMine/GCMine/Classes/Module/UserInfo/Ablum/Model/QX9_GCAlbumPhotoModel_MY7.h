//
//  GCPhotoModel.h
//  GCMine
//
//  Created by Yufei on 2022/2/15.
//
// 相册图片模型
#import <Foundation/Foundation.h>
#import "TCYGCVideoRecommendModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCAlbumPhotoModel_MY7 : NSObject
/// 排序使用
@property (nonatomic, assign) int64_t albumId;
/// 图片地址
@property (nonatomic, copy) NSString * src;
/// 是否为本人
@property (nonatomic, assign) BOOL isSelf;
/// 位置
@property (nonatomic, assign) int64_t position;
///是否为视频
@property (nonatomic, assign) BOOL isVideo;
///状态 0：审核中 1：正常
@property (nonatomic, assign) NSInteger status;
///视频
@property (nonatomic, strong) GCRecommendVideoInfo *videoInfo;

@end

NS_ASSUME_NONNULL_END
