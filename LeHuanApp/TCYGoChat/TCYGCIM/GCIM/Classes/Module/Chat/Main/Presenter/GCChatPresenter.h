//
//  GCChatPresenter.h
//  GCIM
//
//  Created by alfie on 2022/1/12.
//
//  聊天Presenter

#import <Foundation/Foundation.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCChatViewModel.h>
#import <GCPublic/GCGiftVapView.h>
#import <AFModule/AFTimer.h>

#import "QX9_GCChatBar_MY7.h"
#import "GCMessageTableViewCell.h"
#import "QX9_GCChatNavigationView_MY7.h"
#import "QX9_GCChatCardView_MY7.h"
#import "QX9_GCChatBottomIceBreakView_MY7.h"
#import "QX9_GCAirDropFloatView_MY7.h"
#import "QX9_GCChatActivityFloatView_MY7.h"
#import "QX9_GCChatHotestAudioRoomView_MY7.h"
#import "HorseRaceLampView.h"
#import <AFBrowser/AFPlayerView.h>
#import "GCShitiBannerView.h"
#import "wishProtoView.h"

@interface GCChatPresenter : NSObject {
    AFTimer *_timer;
    QX9_GCAirDropFloatView_MY7 *_airDropFloatView;
}

/** 控制器 */
@property (nonatomic, weak) UIViewController          *viewController;
    
/** 导航栏 */
@property (nonatomic, strong) QX9_GCChatNavigationView_MY7    *navigationView;

/** 跑马灯*/
@property (nonatomic, strong) HorseRaceLampView *horseRaceLampView;

/** tableView */
@property (nonatomic, strong) UITableView             *tableView;

/** chatBar */
@property (nonatomic, strong) QX9_GCChatBar_MY7               *chatBar;

/** 用户信息卡片 */
@property (nonatomic, strong) QX9_GCChatCardView_MY7          *cardView;

/** 空投悬浮窗 */
@property (nonatomic, strong) QX9_GCAirDropFloatView_MY7      *airDropFloatView;

/** 活动浮窗 */
@property (nonatomic, strong) QX9_GCChatActivityFloatView_MY7 *activityFloatView;

///连击浮窗
@property (nonatomic, weak) UIView *comboView;

///连击动画
@property (nonatomic, strong) UIView *comboAnimationView;

@property (nonatomic, strong) QX9_GCChatHotestAudioRoomView_MY7 *hotRoomView;

/** 礼物动效播放 */
@property (nonatomic, strong) GCGiftVapView           *vapView;

/** 底部破冰提示语*/
@property (nonatomic, strong) QX9_GCChatBottomIceBreakView_MY7 *iceBreakView;

@property (nonatomic, strong) GCShitiBannerView *shitiView;

/** ViewModel */
@property (nonatomic, strong) GCChatViewModel  *chatVm;


/**
 * vip 入口
 **/
@property (nonatomic, strong) UIImageView *floatVipImg;

// 下一条未读消息
@property (nonatomic, strong) UIButton *unreadMessageBtn;



/** 播放器 */
@property (nonatomic, strong) AFPlayerView      *playerView;

@property (nonatomic, strong) UIView *playerContainer;

/** 定时器 */
@property (nonatomic, strong) AFTimer          *timer;

///需要添加的cell indexpaths
@property (nonatomic, strong) NSMutableArray *addedIndexPaths;


@property (nonatomic, assign) int64_t loadMsgLastTime;

@property (nonatomic, strong) NSMutableArray *receiveMsgs;

@property (nonatomic, strong) wishProtoView *wishView;

/// 配置UI
- (void)configSubViews;

/// 更新UI
- (void)updateSubViews;

/// 显不显示通知
- (void)checkShowPushTips;

/// 结束编辑
- (void)endEditing;

/// 保存消息视频
- (void)configSaveVideoPath:(NSString *)videoPath;

/// 展示头部卡片
- (void)showCardView;

/// 显示置顶消息
- (void)showTopMsgWithMsg:(GCMessage *)msg;

///显示 @我的提示
- (void)showAtTipWithMsg:(GCMessage *)msg;

- (void)hideHotAudioRoom;

///礼物连击
- (void)receiveStartSendGiftCombo:(NSNotification *)noti;
///判断是否需要直接拨打语音通话
- (void)checkCallAudioEnter;

- (void)configIceBreakView;
- (void)configShitiView;
/// 配置聊天背景
- (void)configBackGroupView ;
#pragma mark - tableview 更新

- (void)reloadTableView;
- (void)reloadTableView:(NSNotification *)noti;

- (void)addCellWithIdx:(NSInteger)index;

- (void)addCellWithIndexPaths:(NSArray <NSIndexPath *>*)indexPaths;

- (void)updateCellWithIndex:(NSInteger)index;

- (void)updateFloatVipImg;

#pragma mark - 通知
- (void)receiveVideoChatRechargeSuccess:(NSNotification *)note;

- (void)updateCardView:(NSArray *)pic;

// 添加播放控件
- (void)configPlayerView;

- (void)playerVideo;

- (void)pauseVideo;


- (void)showNextLevelTips;


@end



