//
//  GCVideoRecommendModel.h
//  Pods
//
//  Created by HuanZheng on 2022/7/9.
//

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
#import <AFBrowser/AFBrowserItem.h>

@class AFPlayerView;

@interface GCRecommendVideoInfo : NSObject

/** 视频封面 */
@property (nonatomic, copy) NSString            *cover;

/** 视频地址 */
@property (nonatomic, copy) NSString            *url;

/** 时长 */
@property (nonatomic, assign) int64_t           duration;

/** 宽度 */
@property (nonatomic, assign) int64_t           width;

/** 高度 */
@property (nonatomic, assign) int64_t           height;

/** 裁剪样式/填充方式 */
@property (nonatomic, assign) GCVideoClipStyle  clipStyle;

/** 视频首帧 */
@property (nonatomic, copy) NSString            *firstFrame;

/** 封面取色 */
@property (nonatomic, copy) NSString            *color;

/** 对应的视频播放模型 */
@property (nonatomic, strong) AFBrowserVideoItem   *browserItem;

/** 播放器，由于轮播图的特殊复用机制，不能在Cell上直接复用（会产生错乱），因此将播放器写到模型中 */
@property (nonatomic, strong) AFPlayerView         *playerView;

@end

@interface GCRecommendApplyModel : NSObject
//视频信息
@property (nonatomic, strong) GCRecommendVideoInfo *passVideo;
//最新申请视频信息
@property (nonatomic, strong) GCRecommendVideoInfo *latestApplyVideo;
//申请状态
@property (nonatomic, assign) GCApplyVideoRecommendStatus latestApplyStatus;
//启动后是否加载数据成功过
@property (nonatomic, assign) BOOL isUpdateSuccess;
@end



