//
//  GCAudioRoomPresenter.h
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//
//
//  语音房Presenter

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCRtcEngine_MY7.h>
#import <GCPublic/GCGiftVapView.h>
#import <AFModule/AFTimer.h>
#import "QX9_GCAudioRoomMessageTableViewCell_MY7.h"
#import "QX9_GCAudioRoomTVTableViewCell_MY7.h"
#import "QX9_GCAudioRoomHeaderView_MY7.h"
#import "QX9_GCAudioRoomMicView_MY7.h"
#import "QX9_GCAudioRoomPaipaiView_MY7.h"
#import "QX9_GCAudioRoomChatScreen_MY7.h"
#import "QX9_GCAudioRoomChatBar_MY7.h"
#import "GCAudioRoomViewModel.h"
#import "QX9_GCAudioRoomSettingView_MY7.h"
#import "QX9_GCRoomFloatView_MY7.h"
#import "QX9_GCAudioRoomInfoView_MY7.h"
#import "QX9_GCReceivedOnMicInvitationView_MY7.h"
#import "QX9_GCAudioPlayRoomInfoView_MY7.h"
#import "QX9_GCReceiveBeGuestInvitationView_MY7.h"

@interface GCAudioRoomPresenter : NSObject {
    AFTimer *_timer;
    QX9_GCRtcEngine_MY7 *_engine;
}

/** rtc引擎 */
@property (nonatomic, strong) QX9_GCRtcEngine_MY7           *engine;

/** 控制器 */
@property (nonatomic, weak) UIViewController        *viewController;

/** 房间背景 */
@property (nonatomic, strong) UIImageView           *backgroundView;

/** 头部视图 */
@property (nonatomic, strong) QX9_GCAudioRoomHeaderView_MY7 *headerView;

/** 麦位视图 */
@property (nonatomic, strong) UIView <GCAudioRoomMicViewProtocol> *micView;

/** 聊天公屏 */
@property (nonatomic, strong) QX9_GCAudioRoomChatScreen_MY7 *chatScreenView;

/** 底部聊天工具栏 */
@property (nonatomic, strong) QX9_GCAudioRoomChatBar_MY7    *chatBar;

/** 礼物动效播放 */
@property (nonatomic, strong) GCGiftVapView         *vapView;

/** 记录当前的房间浮窗 */
@property (nonatomic, weak) QX9_GCRoomFloatView_MY7         *roomFloatView;

/** 记录当前的房间设置弹窗 */
@property (nonatomic, weak) QX9_GCAudioRoomSettingView_MY7  *settingView;

/** 记录当前的邀请上麦弹窗 */
@property (nonatomic, weak) QX9_GCReceivedOnMicInvitationView_MY7  *onMicInvitationView;

/** 记录当前正在播放动画的View */
@property (nonatomic, weak) MWAnimationView         *animationView;

/* 房间信息弹窗 */
@property(nonatomic,strong) QX9_GCAudioRoomInfoView_MY7     *roomInfo;

/* 娱乐房房间信息设置弹窗 */
@property(nonatomic,strong) QX9_GCAudioPlayRoomInfoView_MY7 *playRoomInfo;

/** 定时器 */
@property (nonatomic, strong) AFTimer               *timer;

/** ViewModel */
@property (nonatomic, strong) GCAudioRoomViewModel  *roomVm;

/// tableView
- (UITableView *)tableView;

/// 配置UI
- (void)configSubViews;

/// 重置UI（房间切换模式）
- (void)resetSubViews;

/// 结束编辑
- (void)endEditing;

/// 更新背景图片
- (void)updateBackgroundImage;

/// 刷新麦位UI
- (void)reloadMicView;

/// 刷新ChatBar
- (void)reloadChatBar;

/// 刷新tableView，会自动更新tableView布局
- (void)reloadTableView;

/// 收到消息时刷新tableView，并判断是否需要滚动到最新一条消息
- (void)reloadTableViewWhenReceivedNewMsg;

/// 更新tableView布局
- (void)layoutTableView;


@end



