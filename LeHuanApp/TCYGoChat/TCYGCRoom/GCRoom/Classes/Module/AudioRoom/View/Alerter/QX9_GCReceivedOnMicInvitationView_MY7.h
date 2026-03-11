//
//  GCReceivedOnMicInvitationView.h
//  GCRoom
//
//  Created by alfie on 2022/4/24.
//
//  收到上麦邀请的弹窗

#import <UIKit/UIKit.h>

@class QX9_GCReceivedOnMicInvitationView_MY7, GCMessage;

@protocol QX9_GCReceivedOnMicInvitationViewDelegate_MY7 <NSObject>

/// 点击取消
- (void)cancelActionOnInvitationView:(QX9_GCReceivedOnMicInvitationView_MY7 *)invitationView;

/// 点击同意
- (void)acceptActionOnMicInvitationView:(QX9_GCReceivedOnMicInvitationView_MY7 *)invitationView;

@end


@interface QX9_GCReceivedOnMicInvitationView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCReceivedOnMicInvitationViewDelegate_MY7>   delegate;

/** 消息 */
@property (nonatomic, strong) GCMessage           *msg;

/// 绑定数据
- (void)attachData:(GCMessage *)data;

/// 更新倒计时
- (void)updateTime:(int)time;

@end



