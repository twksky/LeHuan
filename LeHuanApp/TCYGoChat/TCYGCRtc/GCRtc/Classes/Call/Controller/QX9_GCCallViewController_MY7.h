//
//  GCCallViewController.h
//  GCRtc
//
//  Created by alfie on 2022/2/1.
//
//  音视频通话控制器

#import "GCBaseViewController.h"
#import "GCCallView.h"
#import "GCCallFloatView.h"
#import "GCRtcTransitionAnimator.h"

@interface QX9_GCCallViewController_MY7 : GCBaseViewController

/** callView */
@property (nonatomic, strong) GCCallView  *callView;

/// 构造方法
+ (instancetype)callWithViewModel:(QX9_GCRtcViewModel_MY7 *)viewModel delegate:(id <QX9_GCCallViewDelegate_MY7, QX9_GCCallFloatViewDelegate_MY7>)delegate;

/// dismiss
- (void)dismiss:(GCDismissStyle)dismissStyle completion:(void (^)(void))completion;

/// present
- (void)present:(GCPresentStyle)presentStyle completion:(void (^)(void))completion;

@end


