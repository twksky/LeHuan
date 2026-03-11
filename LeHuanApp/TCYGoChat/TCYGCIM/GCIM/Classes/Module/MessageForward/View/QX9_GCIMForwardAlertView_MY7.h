//
//  GCIMForwardAlertView.h
//  Pods
//
//  Created by HuanZheng on 2022/2/23.
//
// 转发弹窗

#import <UIKit/UIKit.h>
#import "QX9_GCIMForwardAlertViewModel_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCIMForwardAlertView_MY7 : UIView
//viewmodel
@property (nonatomic, strong) QX9_GCIMForwardAlertViewModel_MY7 *viewModel;


/// 初始化
- (instancetype)initWithFrame:(CGRect)frame viewModel:(QX9_GCIMForwardAlertViewModel_MY7 *)viewModel;
- (instancetype)initWithFrame:(CGRect)frame NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;

@end

NS_ASSUME_NONNULL_END
