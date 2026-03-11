//
//  GCRecommendApplyPhotoView.h
//  Pods
//
//  Created by HuanZheng on 2022/7/6.
//
//交友互动-视频推荐申请 图片/视频 View

#import <UIKit/UIKit.h>

/// 状态类型
typedef NS_ENUM(NSUInteger, GCRecommendApplyPhotoViewStatus) {
    GCRecommendApplyPhotoViewStatusNone,      //空状态
    GCRecommendApplyPhotoViewStatusUploading, //上传中状态
    GCRecommendApplyPhotoViewStatusReady,     //上传成功后状态
};

/// 内容类型
typedef NS_ENUM(NSUInteger, GCRecommendApplyPhotoViewType) {
    GCRecommendApplyPhotoViewTypeImage,   //图片
    GCRecommendApplyPhotoViewTypeVideo,   //视频
};



NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCRecommendApplyPhotoView_MY7 : UIView
//状态
@property (nonatomic, assign) GCRecommendApplyPhotoViewStatus status;
//类型
@property (nonatomic, assign) GCRecommendApplyPhotoViewType type;
//显示图片
@property (nonatomic, strong) UIImageView *imageView;
//点击回调
@property (nonatomic, copy) void(^didClickHandler)(void);


/// 设置上传进度
- (void)setUploadProgress:(CGFloat)progress;

@end

NS_ASSUME_NONNULL_END
