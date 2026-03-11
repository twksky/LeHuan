//
//  GCAudioRoomPresenter+Float.h
//  GCRoom
//
//  Created by alfie on 2022/4/20.
//
//  处理悬浮窗逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Float) <QX9_GCRoomFloatViewDelegate_MY7>

/// 显示浮窗
- (void)showRoomFloatView;

/// 隐藏浮窗
- (void)hideFloatView;

@end



