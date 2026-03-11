//
//  GCMomentInteractView.h
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//
// 动态-列表-底部(点赞、评论、转发)

#import <UIKit/UIKit.h>
#import "TCYGCMomentInteracViewModel.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMomentInteractView_MY7 : UIView
//对应model
@property (nonatomic, strong) GCMomentInteracViewModel *viewModel;

/// 通过viewModel刷新
- (void)reloadWithViewModel:(GCMomentInteracViewModel *)viewModel;

@end

NS_ASSUME_NONNULL_END
