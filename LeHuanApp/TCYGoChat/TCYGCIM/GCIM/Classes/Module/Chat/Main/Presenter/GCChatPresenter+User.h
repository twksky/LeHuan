//
//  GCChatPresenter+User.h
//  GCIM
//
//  Created by alfie on 2022/1/18.
//
//  处理用户相关逻辑

#import "GCChatPresenter.h"

@class QX9_GCRedPacket_MY7;
@interface GCChatPresenter (User)

/// 请求用户信息，更新到本地
- (void)requestUserInfo;

- (void)configShitiView;

///获取置顶消息
- (void)requestFamilyTopMsg;

///游客进入家族
- (void)visitorEnterFamily;

///游客离开家族
- (void)visitorLeaveFamily;

- (void)requestFamilyInfo;

///家族内未领取的红包
- (void)requestFamilyUnreceiveRedPacket;




- (void)didReceivedMessageFamilyChange:(NSNotification *)notification;

- (void)didReceivedMemberChange:(NSNotification *)notification;

- (void)showRedPacket:(QX9_GCRedPacket_MY7 *)redPacket complete:(void (^)(BOOL success))compelte;

// 认证提示
- (void)alertAuthentication;

@end



