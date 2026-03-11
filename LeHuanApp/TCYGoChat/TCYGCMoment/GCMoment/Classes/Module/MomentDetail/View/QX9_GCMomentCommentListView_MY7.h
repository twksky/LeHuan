//
//  GCMomentCommentListView.h
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//
// 动态详情评论列表

#import <UIKit/UIKit.h>

@class QX9_GCMomentCommentModel_MY7;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentCommentListView_MY7 : UIView
// 数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
// 动态详情id
@property (nonatomic, assign) int64_t momentId;
// 用户id
@property (nonatomic, assign) int64_t userId;
// 是否能够滚动
@property (nonatomic, assign) BOOL canScroll;
/// 点击cell回调
@property (nonatomic, copy) void(^didSelectRowHandler)(QX9_GCMomentCommentModel_MY7 *model);
/// 长按cell回调
@property (nonatomic, copy) void(^longPressRowHandler)(QX9_GCMomentCommentModel_MY7 *model);
/// 头像点击回调
@property (nonatomic, copy) void(^avatarClickHandler)(QX9_GCMomentCommentModel_MY7 *model);
/// 回复者被点击回调
@property (nonatomic, copy) void(^replyNameClickHandler)(QX9_GCMomentCommentModel_MY7 *model);


/// 滚动到顶部回调
@property (nonatomic, copy) void(^alreadyScrollTopHandler)(void);

/// 刷新数据
- (void)refreshData;

/// 删除评论
- (void)deleteComentWithModel:(QX9_GCMomentCommentModel_MY7 *)model;
@end

NS_ASSUME_NONNULL_END
