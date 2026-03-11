//
//  SDCycleScrollView+Addition.h
//  AFBrowser
//
//  Created by Yufei on 2022/3/11.
//

#import <SDCycleScrollView/SDCycleScrollView.h>

NS_ASSUME_NONNULL_BEGIN
@protocol SDCycleScrollViewCusDelegate <NSObject>

@optional

/// 拖动开始
/// @param scrollView scrollView
- (void)cusScrollViewWillBeginDragging:(UIScrollView *)scrollView;

/// 拖动结束
/// @param scrollView scrollView
/// @param decelerate decelerate
- (void)cusScrollViewDidEndDragging:(UIScrollView *)scrollView willDecelerate:(BOOL)decelerate;

@end

@interface SDCycleScrollView (Addition)

@property (nonatomic, assign) id<SDCycleScrollViewCusDelegate> cusDelegate;


@end

NS_ASSUME_NONNULL_END
