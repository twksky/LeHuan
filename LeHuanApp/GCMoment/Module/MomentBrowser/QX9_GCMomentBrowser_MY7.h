//
//  GCMomentBrowser.h
//  Pods
//
//  Created by HuanZheng on 2022/2/11.
//
// 动态 图片+视频 浏览器

#import <Foundation/Foundation.h>
#import "GCMomentDefines.h"

@class GCMomentBaseCellItem;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentBrowser_MY7 : NSObject
//数据源
@property (nonatomic, copy) NSArray *dataSource;
//浏览数据类型
@property (nonatomic, assign) GCMomentBrowserType type;
//点赞
@property (nonatomic, copy) void(^praiseActionHandler)(void);
//更多
@property (nonatomic, copy) void(^moreActionHandler)(NSUInteger index);
//转发
@property (nonatomic, copy) void(^forwardActionHanlder)(NSUInteger index);
//心动
@property (nonatomic, copy) void(^likeActionHandler)(void);

/// 通过动态cellItem弹窗浏览器
/// @param item cellItem
/// @param currentIndex 默认展示第几个数据
- (void)browseWithMomentCellItem:(GCMomentBaseCellItem *)item currentIndex:(NSUInteger)currentIndex;

/// 更新自定义UI内容
- (void)updateSupplementView;

/// 跳转
- (void)pushCtl:(UIViewController *)ctl animated:(BOOL)animated;

/// 获取真实的浏览器ctl
- (UIViewController *)getBrowserCtl;

/// 暂停播放视频
- (void)pauseVideo;

@end

NS_ASSUME_NONNULL_END
