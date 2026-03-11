//
//  GCMomentBrowserSupplementView.h
//  GCMoment
//
//  Created by HuanZheng on 2022/2/12.
//
// 动态浏览器自定义view

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentBrowserSupplementView_MY7 : UIView
//个数指示
@property (nonatomic, strong) UIPageControl *pageControl;
//是否展示内容
@property (nonatomic, assign) BOOL showSubViews;
//返回事件回调
@property (nonatomic, copy) void(^backActionHandler)(void);
//右边更多按钮点击回调
@property (nonatomic, copy) void(^rightActionHandler)(void);
//喜欢按钮点击回调
@property (nonatomic, copy) void(^likeActionHandler)(void);
//转发按钮点击回调
@property (nonatomic, copy) void(^forwardActionHandler)(void);
//点赞按钮点击回调
@property (nonatomic, copy) void(^praiseActionHandler)(void);

//更新点赞状态
- (void)updateWithPraiseNum:(NSUInteger)praiseNum
                  isPraised:(BOOL)isPraised
                    pageNum:(NSUInteger)pageNum
                      liked:(BOOL)liked
                showLikeBtn:(BOOL)showLikeBtn;

@end

NS_ASSUME_NONNULL_END
