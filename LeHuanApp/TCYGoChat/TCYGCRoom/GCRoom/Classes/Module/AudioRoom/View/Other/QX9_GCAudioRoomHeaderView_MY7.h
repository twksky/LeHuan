//
//  GCAudioRoomHeaderView.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//  语音房头部视图

#import <UIKit/UIKit.h>
#import "GCAudioRoomViewModel.h"

@class QX9_GCAudioRoomHeaderView_MY7;

@protocol QX9_GCAudioRoomHeaderViewDelegate_MY7 <NSObject>

/// 点击公告
- (void)announcementActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView;

/// 点击收起按钮
- (void)backActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView;

/// 点击在线人数
- (void)onlineNumActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView;

/// 点击榜单
- (void)rankListActionOnHeaderView:(QX9_GCAudioRoomHeaderView_MY7 *)headerView;

@end

@interface QX9_GCAudioRoomHeaderView_MY7 : UIView

/** 代理 */
@property (nonatomic, weak) id <QX9_GCAudioRoomHeaderViewDelegate_MY7> delegate;


- (instancetype)initWithFrame:(CGRect)frame roomModel:(GCRoomMode)model;


/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data;

@end



