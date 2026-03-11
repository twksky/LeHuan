//
//  GCPhotoListView.h
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/21.
//
// 动态-图片列表

#import <UIKit/UIKit.h>
#import "TCYGCPhotoListViewModel.h"
#import "GCMomentCellBrowserProtocol.h"

NS_ASSUME_NONNULL_BEGIN

@interface TCYGCPhotoListView : UIView<GCMomentCellBrowserProtocol>
//viewModel
@property (nonatomic, strong) GCPhotoListViewModel *viewModel;
//布局配置
@property (nonatomic, strong) GCPhotoListLayoutConfiguration *config;

/// 初始化
- (instancetype)initWithFrame:(CGRect)frame config:(GCPhotoListLayoutConfiguration *)config;
/// 通过viewModel 刷新
- (void)reloadWithViewModel:(GCPhotoListViewModel *)viewModel;

@end

NS_ASSUME_NONNULL_END
