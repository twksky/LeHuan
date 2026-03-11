//
//  GCRtcMatchViewController.h
//  GCRtc
//
//  Created by alfie on 2022/3/2.
//
//  音视频速配控制器

#import "GCBaseViewController.h"
#import <GCPublic/GCPublic.h>

@class QX9_GCRtcMatchViewController_MY7;

@protocol GCRtcMatchViewControllerDelegate <NSObject>

/// 退出页面，isBackgroundMatch：是否后台等待
- (void)exitActionOnMatchViewController:(QX9_GCRtcMatchViewController_MY7 *)matchVc isBackgroundMatch:(BOOL)isBackgroundMatch;


@end


@interface QX9_GCRtcMatchViewController_MY7 : GCBaseViewController

/** 代理 */
@property (nonatomic, weak) id <GCRtcMatchViewControllerDelegate>  delegate;

/** 类型 */
@property (nonatomic, assign) GCCallType    matchType;

@end



