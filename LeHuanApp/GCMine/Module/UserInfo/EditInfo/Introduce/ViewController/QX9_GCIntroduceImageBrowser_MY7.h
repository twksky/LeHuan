//
//  GCIntroduceImageBrowser.h
//  GCMine
//
//  Created by pst on 2022/3/3.
//
//  编辑资料图片查看器
#import <Foundation/Foundation.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIntroduceImageBrowser_MY7 : NSObject
//数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//获取动画转场View
@property (nonatomic, copy) UIView*(^getTransitionViewHandler)(NSInteger index);
//删除回调
@property (nonatomic, copy) void(^deleteHandler)(NSInteger index);

/// 弹出浏览器
/// @param dataSource 数据源
/// @param currentIndex 默认展示第几个数据
- (void)browseWithDataSource:(NSMutableArray *)dataSource currentIndex:(NSUInteger)currentIndex;
@end

NS_ASSUME_NONNULL_END
