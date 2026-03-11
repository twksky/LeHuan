//
//  GCMomentPublishBrowser.h
//  Pods
//
//  Created by HuanZheng on 2022/2/17.
//

#import <Foundation/Foundation.h>
#import "GCMomentDefines.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentPublishBrowser_MY7 : NSObject
//数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//浏览数据类型
@property (nonatomic, assign) GCMomentBrowserType type;
//获取动画转场View
@property (nonatomic, copy) UIView*(^getTransitionViewHandler)(NSInteger index);
//删除回调
@property (nonatomic, copy) void(^deleteHandler)(NSInteger index);

/// 弹出浏览器
/// @param dataSource 数据源
/// @param currentIndex 默认展示第几个数据
/// @param type 浏览类型
- (void)browseWithDataSource:(NSArray *)dataSource currentIndex:(NSUInteger)currentIndex type:(GCMomentBrowserType)type;
@end

NS_ASSUME_NONNULL_END
