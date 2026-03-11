//
//  GCChatPresenter+AirDrop.h
//  GCIM
//
//  Created by alfie on 2022/3/25.
//
//  处理空投业务逻辑

#import "GCChatPresenter.h"

@interface GCChatPresenter (AirDrop) <GCAirDropFloatViewDelegate>

/// 点击空投消息
- (void)selectedAirDropMessage:(GCMessage *)msg;

/// 空投倒计时事件
- (void)onAirDropTimerAction;

/// 获取空投队列
- (void)getUnreceivedAirDrops;

/// 添加一个空投到队列，updateFloatView：添加完成后是否更新浮窗
- (void)addAirDrop:(GCAirDropMessageContent *)content updateFloatView:(BOOL)updateFloatView;

/// 收到空投被领取完的通知
- (void)didReceivedAirDropDone:(NSNotification *)notification;

/// 更新空投浮窗
- (void)updateAirDropFloatView;

/// 将空投浮窗置于最前，避免被遮挡
- (void)bringAirDropFloatViewToFront;

@end



