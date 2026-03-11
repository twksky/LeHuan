//
//  GCAudioRoomPresenter+Setting.h
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//
//  房间设置逻辑

#import "GCAudioRoomPresenter.h"
#import "QX9_GCAudioRoomAnnouncementView_MY7.h"

@interface GCAudioRoomPresenter (Setting) <QX9_GCAudioRoomSettingViewDelegate_MY7, QX9_GCAudioRoomAnnouncementViewDelegate_MY7>

/// 显示设置弹窗
- (void)showSettingView;

@end



