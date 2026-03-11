//
//  GCMomentVideoCellItem.h
//  GCMoment
//
//  Created by HuanZheng on 2022/1/19.
//

#import "TCYGCMomentBaseCellItem.h"
#import "GCMomentCellBrowserProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentVideoModel_MY7 : NSObject
//视频地址
@property (nonatomic, copy) NSString *url;
//预览图地址
@property (nonatomic, copy) NSString *coverUrl;
//长度
@property (nonatomic, assign) CGFloat duration;
//宽
@property (nonatomic, assign) CGFloat width;
//高
@property (nonatomic, assign) CGFloat height;

@end

@interface QX9_GCMomentVideoCellItem_MY7 : GCMomentBaseCellItem<GCMomentCellBrowserProtocol>
//视频model
@property (nonatomic, strong) QX9_GCMomentVideoModel_MY7 *video;
//是否处在播放状态
@property (nonatomic, assign) BOOL isPlaying;
//视频点击回调
@property (nonatomic, copy) void(^videoClickHandler)(QX9_GCMomentVideoCellItem_MY7 *item);

/// 返回视频显示区域大小
- (CGSize)videoContentSize;

/// 开始播放视频
- (void)startPlayVideo;

/// 停止播放视频
- (void)stopPlayVideo;

@end

NS_ASSUME_NONNULL_END
