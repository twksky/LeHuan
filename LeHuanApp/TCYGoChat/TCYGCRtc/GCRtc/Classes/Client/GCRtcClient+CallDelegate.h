//
//  GCRtcClient+CallDelegate.h
//  GCRtc
//
//  Created by alfie on 2022/2/22.
//
//  用户交互事件的处理，实现<GCCallViewDelegate, GCCallFloatViewDelegate>

#import "GCRtcClient.h"
#import "GCRtcClient+Extension.h"

extern BOOL Global_F_haveIn;
extern MWToast *Global_F_toast;

@interface GCRtcClient (CallDelegate) <QX9_GCCallViewDelegate_MY7, QX9_GCCallFloatViewDelegate_MY7>

/// 通话->缩小成浮窗
- (void)animateToFloatView;

/// 浮窗->放大通话页面
- (void)animateToCallView;

- (void)joinRoom:(NSNotification *)notification;//收到type3

@end



