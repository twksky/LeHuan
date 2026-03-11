//
//  GCAudioRoomPresenter+User.h
//  GCRoom
//
//  Created by alfie on 2022/4/2.
//
//  处理用户相关逻辑

#import "GCAudioRoomPresenter.h"
#import "QX9_GCAudioRoomUserInfoViewController_MY7.h"

@interface GCAudioRoomPresenter (User) <QX9_GCAudioRoomUserInfoDelegate_MY7>

/// 展示用户信息弹窗
- (void)showUserInfoView:(int64_t)userId;


///// 收到房间信息变化
//- (void)onRoomInfoUpdate:(GCMessage *)msg;
//
///// 收到房间信息变化
//- (void)onRoomInfoUpdate:(GCMessage *)msg;
//
///// 收到房间信息变化
//- (void)onRoomInfoUpdate:(GCMessage *)msg;


@end



