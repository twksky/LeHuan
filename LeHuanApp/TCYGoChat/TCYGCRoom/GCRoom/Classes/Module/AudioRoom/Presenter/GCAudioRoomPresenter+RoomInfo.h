//
//  GCAudioRoomPresenter+RoomInfo.h
//  GCRoom
//
//  Created by alfie on 2022/4/2.
//
//  房间信息相关逻辑

#import "GCAudioRoomPresenter.h"
#import "QX9_GCAudioRoomInfoView_MY7.h"
#import "QX9_GCAudioRoomBackgroundSettingView_MY7.h"
#import "QX9_GCAudioRoomNameSettingView_MY7.h"

@interface GCAudioRoomPresenter (RoomInfo) <QX9_GCAudioRoomInfoViewDelegate_MY7, QX9_GCAudioPlayRoomInfoViewDelegate_MY7, QX9_GCAudioRoomBackgroundSettingViewDelegate_MY7,QX9_GCAudioRoomNameSettingViewDelegate_MY7>

/// 弹出房间信息弹窗
- (void)showRoomInfoView;

/// 清空房间成员的热度
- (void)clearMemberHot;


@end



