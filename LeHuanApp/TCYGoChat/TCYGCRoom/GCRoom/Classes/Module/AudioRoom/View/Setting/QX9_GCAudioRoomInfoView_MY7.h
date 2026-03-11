//
//  GCAudioRoomInfoView.h
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/2.
//
//  语音房-房间信息视图

#import <UIKit/UIKit.h>

@class QX9_GCAudioRoomInfoView_MY7, GCAudioRoomViewModel;

@protocol QX9_GCAudioRoomInfoViewDelegate_MY7 <NSObject>

/// 点击房间名称
- (void)roomNameActionOnInfoView:(QX9_GCAudioRoomInfoView_MY7 *)infoView;

/// 点击房间权限
- (void)roomPerssionActionOnInfoView:(QX9_GCAudioRoomInfoView_MY7 *)infoView;

/// 点击房间背景
- (void)roomBackgroundImageActionOnInfoView:(QX9_GCAudioRoomInfoView_MY7 *)infoView;

@end

@interface QX9_GCAudioRoomInfoView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomInfoViewDelegate_MY7>  delegate;

/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;

@end



