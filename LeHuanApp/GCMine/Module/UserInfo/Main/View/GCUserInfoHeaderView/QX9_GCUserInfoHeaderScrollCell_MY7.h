//
//  GCUserInfoHeaderScrollCell.h
//  GCMine
//
//  Created by HuanZheng on 2022/7/8.
//
// 自动滚动图片cell

#import <UIKit/UIKit.h>

@class GCVideoRecommendModel, AFPlayerView;


@interface QX9_GCUserInfoHeaderScrollCell_MY7 : UICollectionViewCell

/// 刷新cell数据
- (void)reloadCellWithImgUrl:(NSString *_Nullable)imgUrl videoInfo:(GCVideoRecommendModel *_Nullable)videoInfo;

/// 开始播放
- (void)startVideoPlayer;

/// 暂停播放
- (void)pauseVideoPlayer;

- (void)stopVideo;

@end



