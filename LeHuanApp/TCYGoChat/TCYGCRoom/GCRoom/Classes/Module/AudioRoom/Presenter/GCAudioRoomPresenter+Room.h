//
//  GCAudioRoomPresenter+Room.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  房间控制逻辑

#import "GCAudioRoomPresenter.h"
#import "QX9_GCRoomSelectOwnerView_MY7.h"

@interface GCAudioRoomPresenter (Room)

/// 加入服务器房间和声网房间
- (void)joinRoom:(BOOL)pushVcIfSuccess mode:(GCRoomMode)mode;

/// 离开服务器房间和声网房间，并释放控制器
- (void)leaveRoom:(GCLeaveRoomOption)option newOwnerId:(int64_t)newOwnerId completion:(MWResponseBlock)completion;

/// 收起房间进入后台，房间不释放
- (void)onBackgroundRoomMode;

/// 房间进入前台
- (void)onForegroundRoomMode;

/// 房间切换模式
- (void)updateRoomMode;

/// 收到房间被关闭、封禁的通知
- (void)didReceivedRoomClose;

/// 显示指定房主的弹窗
- (void)showSelectOwnerView:(NSArray *)members;

@end



