//
//  GCMomentListViewController.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态列表

#import "LHBaseTableViewController.h"

typedef NS_ENUM(NSUInteger, GCMomentListType) {
    GCMomentListTypeNone,
    GCMomentListTypeTheSameCity,  //同城
    GCMomentListTypeRecommend,    //推荐（全部）
    GCMomentListTypeAttention,    //关注
};

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentListViewController_MY7 : LHBaseTableViewController
//展示数据类型
@property (nonatomic, assign) GCMomentListType type;
//重新刷新数据回调
@property (nonatomic, copy) void(^didRefreshHandler)(void);
/// 判断是否超时需要更新
- (void)refreshIfNeed;

@end

NS_ASSUME_NONNULL_END
