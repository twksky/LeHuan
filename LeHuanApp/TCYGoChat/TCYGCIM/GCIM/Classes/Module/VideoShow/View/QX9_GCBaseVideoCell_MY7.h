//
//  QX9_GCBaseVideoCell_MY7.h
//  GCIM
//
//  Created by Apple on 2023/7/5.
//

#import "GKVideoViewCell.h"
#import "QX9_GCVideoListModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCBaseVideoCell_MY7 : GKVideoViewCell


// 点击
@property (nonatomic, copy) void(^topHandler)(void);


///点击事件
@property (nonatomic, copy) void(^backHandler)(void);

@property (nonatomic, copy) void(^videoCallHandler)(void);

// 更新数据
- (void)updateData:(QX9_GCVideoListModel_MY7 *)model;

- (void)scrollViewBeginDragging;
- (void)scrollViewDidEndDragging;



- (void)playVideo:(void(^)(NSError *error))completion;

- (void)pauseVideo;

- (void)prepareVideo;



@end

NS_ASSUME_NONNULL_END
