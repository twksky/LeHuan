//
//  GCReceiveBeGuestInvitationView.h
//  GCRoom
//
//  Created by HuanZheng on 2022/6/24.
//
// 收到嘉宾邀请弹窗

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCReceiveBeGuestInvitationView_MY7, GCMessage;

@protocol QX9_GCReceiveBeGuestInvitationViewDelegate_MY7 <NSObject>

/// 点击取消
- (void)cancelActionBeGuestInvitationView:(QX9_GCReceiveBeGuestInvitationView_MY7 *)invitationView;

/// 点击同意
- (void)acceptActionBeGuestInvitationView:(QX9_GCReceiveBeGuestInvitationView_MY7 *)invitationView;

@end

@interface QX9_GCReceiveBeGuestInvitationView_MY7 : UIView
/** 代理 */
@property (nonatomic, weak) id <QX9_GCReceiveBeGuestInvitationViewDelegate_MY7>   delegate;

@end

NS_ASSUME_NONNULL_END
