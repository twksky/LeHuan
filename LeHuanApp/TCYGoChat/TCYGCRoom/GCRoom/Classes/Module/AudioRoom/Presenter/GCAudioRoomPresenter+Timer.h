//
//  GCAudioRoomPresenter+Timer.h
//  GCRoom
//
//  Created by alfie on 2022/4/29.
//
//  处理定时器相关逻辑

#import "GCAudioRoomPresenter.h"

@interface GCAudioRoomPresenter (Timer)

/// 添加定时器事件源
- (void)addTimerAction:(GCAudioRoomTimerActions)action;

/// 移除定时器事件源
- (void)removeTimerAction:(GCAudioRoomTimerActions)action;

@end



