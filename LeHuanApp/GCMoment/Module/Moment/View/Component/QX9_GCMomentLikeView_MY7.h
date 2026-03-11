//
//  GCMomentLikeView.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态-列表-心动

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentLikeView_MY7 : UIView
//点击回调
@property (nonatomic, copy) void(^clickHandler)(void);
//是否为喜欢
@property (nonatomic, assign) BOOL isLiked;
@end

NS_ASSUME_NONNULL_END
