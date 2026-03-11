//
//  GCInteractionVideoCollectionViewCell.h
//  GCInteraction
//
//  Created by alfie on 2022/7/7.
//
//  互动交友 - 视频Tab - Cell

#import <UIKit/UIKit.h>

@interface QX9_GCInteractionVideoCollectionViewCell_MY7 : UICollectionViewCell

/// 绑定数据
- (void)attachData:(id)data atIndexPath:(NSIndexPath *)indexPath;

/// 播放视频
- (void)playVideo:(void(^)(NSError *error))completion;

/// 暂停视频
- (void)pauseVideo;

@end



