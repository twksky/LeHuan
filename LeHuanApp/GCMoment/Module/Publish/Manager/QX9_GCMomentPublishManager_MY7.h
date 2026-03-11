//
//  GCMomentPublishManager.h
//  Pods
//
//  Created by HuanZheng on 2022/2/13.
//
// 发布动态管理类

#import <Foundation/Foundation.h>

@class QX9_GCReqPublishMomentModel_MY7;
@class PHAsset;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentPublishManager_MY7 : NSObject

/// 单例
+ (nonnull QX9_GCMomentPublishManager_MY7 *)shareInstance;

/// 相册选择资源
- (void)startByPickImagesFromVC:(UIViewController *)viewController;

/// 发布图片动态
/// @param model 请求model
/// @param photos 图片数组
/// @param completion 回调
- (void)publishMomentWithModel:(QX9_GCReqPublishMomentModel_MY7 *)model photos:(NSArray<UIImage *> *)photos completion:(void (^)(BOOL isSuccess, NSString *errStr))completion;

/// 发布视频动态
/// @param model 请求model
/// @param video 视频asset
/// @param cover 视频封面
/// @param completion 回调
- (void)publishMomentWithModel:(QX9_GCReqPublishMomentModel_MY7 *)model
                         video:(PHAsset *)video
                         cover:(UIImage *)cover
                    completion:(void (^)(BOOL isSuccess, NSString *errStr))completion;

/// 设置视频写入沙盒路径缓存
+ (void)setVideoOutputCache:(PHAsset *)videoAsset localPath:(NSString *)localPath;

/// 获取视频导出到沙盒路径缓存
+ (NSString *)getVideoOutputCacheWithAsset:(PHAsset *)videoAsset;

/// 发布动态
/// @param model 动态内容
/// @param completion 回调
- (void)publishMomentWithModel:(QX9_GCReqPublishMomentModel_MY7 *)model completion:(void(^)(BOOL isSuccess, NSString *errStr))completion;
@end

NS_ASSUME_NONNULL_END
