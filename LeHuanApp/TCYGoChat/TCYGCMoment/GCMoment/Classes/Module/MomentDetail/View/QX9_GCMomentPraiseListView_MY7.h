//
//  GCMomentPraiseListView.h
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//
// 动态详情点赞列表

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentPraiseListView_MY7 : UIView
// 数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
// 动态详情id
@property (nonatomic, assign) int64_t momentId;
// 用户id
@property (nonatomic, assign) int64_t userId;
// 是否能够滚动
@property (nonatomic, assign) BOOL canScroll;
/// 点击cell回调
@property (nonatomic, copy) void(^didSelecRowHandler)(int64_t userId);
/// 滚动到顶部回调
@property (nonatomic, copy) void(^alreadyScrollTopHandler)(void);
/// 刷新数据
- (void)refreshData;

@end

NS_ASSUME_NONNULL_END
