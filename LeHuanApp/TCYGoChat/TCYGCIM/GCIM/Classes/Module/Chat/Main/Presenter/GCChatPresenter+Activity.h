//
//  GCChatPresenter+Activity.h
//  GCIM
//
//  Created by alfie on 2022/3/29.
//
//  处理活动逻辑

#import "GCChatPresenter.h"

@interface GCChatPresenter (Activity) <GCChatActivityFloatViewDelegate>

/// 收到飘屏消息通知
- (void)didReceivedGlobalNoticeMsg:(GCMessage *)msg;

/// 获取浮窗活动数据
- (void)getActivityData;

/// 获取Chatbar更多面板的活动数据
- (void)getChatBarActivities;

/// 点击活动
- (void)didSelectedActivityAction:(QX9_GCChatActivityModel_MY7 *)activity;

@end



