//
//  GCMomentDetailListContainer.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/15.
//
//动态详情-底部两个列表容器

#import <UIKit/UIKit.h>
#import "QX9_GCMomentPraiseListView_MY7.h"
#import "QX9_GCMomentDetailTabBar_MY7.h"
#import "QX9_GCMomentCommentListView_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentDetailListContainer_MY7 : UIView
//顶部tab
@property (nonatomic, strong) QX9_GCMomentDetailTabBar_MY7 *topBar;
//点赞列表
@property (nonatomic, strong) QX9_GCMomentPraiseListView_MY7 *praiseListView;
//评论列表
@property (nonatomic, strong) QX9_GCMomentCommentListView_MY7 *commentListView;
//动态id
@property (nonatomic, assign) int64_t momentId;
//用户id
@property (nonatomic, assign) int64_t userId;

/// 刷新数据
- (void)refreshData;

/// 设置评论表和点赞表能否滚动
- (void)setSubViewCanScroll:(BOOL)canScroll;

/// 主动选择tab
- (void)setSelectIndex:(NSInteger)index;

@end

NS_ASSUME_NONNULL_END
