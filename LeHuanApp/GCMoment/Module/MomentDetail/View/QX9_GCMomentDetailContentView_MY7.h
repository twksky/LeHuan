//
//  GCMomentDetailContentView.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/21.
//
// 动态详情手势处理容器

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentDetailContentView_MY7 : UITableView<UIGestureRecognizerDelegate>
//悬浮临界偏移
@property (nonatomic, assign) CGFloat criticalOffset;
//自身是否允许滚动
@property (nonatomic, assign) BOOL canScroll;
//子view是否允许滚动
@property (nonatomic, assign) BOOL subViewCanScroll;
@end

NS_ASSUME_NONNULL_END
