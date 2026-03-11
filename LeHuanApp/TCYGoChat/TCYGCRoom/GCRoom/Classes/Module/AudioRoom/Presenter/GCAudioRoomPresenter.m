//
//  GCAudioRoomPresenter.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "GCAudioRoomPresenter.h"
#import "GCAudioRoomPresenter+Mic.h"
#import "GCAudioRoomPresenter+ChatBar.h"
#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Engine.h"
#import "GCAudioRoomPresenter+Header.h"
#import "GCAudioRoomPresenter+Cell.h"
#import "GCAudioRoomPresenter+ChatScreen.h"
#import "GCAudioRoomPresenter+Room.h"
#import "QX9_GCAudioRoomMessageTableViewCell_MY7.h"
#import "QX9_GCRoomFactory_MY7.h"
#import "QX9_GCAudioRoomViewController_MY7.h"

@implementation GCAudioRoomPresenter

- (void)dealloc {
    //未push到页面时，依然触发了viewDidLoad，会导致chatBar 内存泄漏
    [self.chatBar removeFromSuperview];
    self.chatBar = nil;
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

#pragma mark - Getter
/// api转发给控制器
- (GCApi *)api {
    return self.viewController.api;
}

/// 音视频引擎
//- (GCRtcEngine *)engine {
//    if (!_engine && GCRtcModuleService.callType == GCCallTypeNone) {
//        _engine =  [GCRtcEngine engineWithType:(GCRtcEngineTypeAudioRoom)];
//        _engine.delegate = self;
//    }
//    return _engine;
//}

- (QX9_GCRtcEngine_MY7 *)engine {
    if (!_engine && GCRtcModuleService.callType == GCCallTypeNone) {
        _engine = QX9_GCRtcEngine_MY7.shareEngine;
        _engine.mode = GCRtcEngineModeAudioRoom;
        _engine.delegate = self;
    }
    return _engine;
}


/// tableView
- (UITableView *)tableView {
    return self.chatScreenView.tableView;
}

/// RoomVM
- (GCAudioRoomViewModel *)roomVm {
    if (!_roomVm) {
        _roomVm = GCAudioRoomViewModel.new;
    }
    return _roomVm;
}

/// 房间背景
- (UIImageView *)backgroundView {
    if (!_backgroundView) {
        _backgroundView = [[UIImageView alloc] initWithFrame:self.viewController.view.bounds];
        [self.viewController.view addSubview:_backgroundView];
    }
    return _backgroundView;
}

/// 头部视图
- (QX9_GCAudioRoomHeaderView_MY7 *)headerView {
    if (!_headerView) {
//        _headerView = [[GCAudioRoomHeaderView alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, 74))];
        _headerView = [[QX9_GCAudioRoomHeaderView_MY7 alloc] initWithFrame:CGRectZero roomModel:self.roomVm.mode];
        _headerView.delegate = self;
        [self.viewController.view addSubview:_headerView];
        [_headerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(StatusBar_H);
            make.left.right.offset(0);
        }];
    }
    return _headerView;
}

/// 麦位视图
- (UIView <GCAudioRoomMicViewProtocol> *)micView {
    if (!_micView) {
        _micView = [QX9_GCRoomFactory_MY7 productMicView:self.roomVm];
        _micView.delegate = self;
        [self.viewController.view addSubview:_micView];
    }
    return _micView;
}

/// 聊天公屏
- (QX9_GCAudioRoomChatScreen_MY7 *)chatScreenView {
    if (!_chatScreenView) {
        CGFloat y = CGRectGetMaxY(self.micView.frame);
        _chatScreenView = [[QX9_GCAudioRoomChatScreen_MY7 alloc] initWithFrame:(CGRectMake(0, y, Screen_W, self.roomVm.room_H - y - self.roomVm.chatBarVm.chatBar_H))];
        _chatScreenView.delegate = self;
        _chatScreenView.tableView.delegate = self;
        _chatScreenView.tableView.dataSource = self;
        [self.viewController.view addSubview:_chatScreenView];
    }
    return _chatScreenView;
}

/// chatBar
- (QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    if (!_chatBar) {
        _chatBar = [[QX9_GCAudioRoomChatBar_MY7 alloc] initWithFrame:(CGRectMake(0, self.roomVm.room_H, Screen_W, self.roomVm.chatBarVm.chatBar_H))];
        [_chatBar attachData:self.roomVm];
        _chatBar.delegate = self;
        [self.viewController.view addSubview:_chatBar];
    }
    return _chatBar;
}

/// 礼物动效
- (GCGiftVapView *)vapView {
    if (!_vapView) {
        _vapView = [[GCGiftVapView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
        _vapView.userInteractionEnabled = NO;
        _vapView.viewLevel = GCRoomViewLevel_GiftAnimation;
        [self.viewController.view addSubview:_vapView];
//        [self.viewController.view sendSubviewToBack:_vapView];
    }
    return _vapView;
}

#pragma mark - UI配置
/// 配置UI
- (void)configSubViews {
    
    // 背景
    [self updateBackgroundImage];
    [self headerView];
    [self micView];
    [self chatScreenView];
    [self chatBar];
    [self addObserveNotification];
    [self addKVO];
}

/// 重置UI（房间切换模式）
- (void)resetSubViews {
    [self updateBackgroundImage];
    MWRemoveView(_headerView);
    MWRemoveView(_micView);
    MWRemoveView(_chatScreenView);
    [self.headerView attachData:self.roomVm];
    [self.micView attachData:self.roomVm];
    [self chatScreenView];
    [self reloadChatBar];
    if ([self.chatScreenView.tableView numberOfRowsInSection:0] > 0) {
        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.chatScreenView.tableView numberOfRowsInSection:0]-1) inSection:0];
        [self.chatScreenView.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
    }
}


#pragma mark - KVO
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    [self.KVOController observe:self.roomVm keyPath:MWProperty(self.roomVm, mode) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateRoomMode];
    }];
}


#pragma mark - Notification
- (void)addObserveNotification {
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(checkTopThreeChange:) name:GCNotification_WillSuccessSendGift object:nil];
}


#pragma mark - 更新UI
/// 结束编辑
- (void)endEditing {
    self.chatBar.status = GCAudioRoomChatBarStatusNormal;
}

/// 更新背景图片
- (void)updateBackgroundImage {
    self.backgroundView.image = self.roomVm.backgroundImage;
}

/// 刷新麦位UI
- (void)reloadMicView {
    if ([self.micView respondsToSelector:@selector(attachData:)]) {
        [self.micView performSelector:@selector(attachData:) withObject:self.roomVm];
    }
//    [self.micView attachData:self.roomVm];

}

/// 刷新ChatBar
- (void)reloadChatBar {
    [self.roomVm updateChatBarItems];
    [self.chatBar attachData:self.roomVm];
}

/// 收到消息时刷新tableView，并判断是否需要滚动到最新一条消息
- (void)reloadTableViewWhenReceivedNewMsg {
    [self reloadTableView];
    if (!self.roomVm.msgs.count) return;
    NSInteger rows = self.roomVm.msgs.count - self.tableView.indexPathsForVisibleRows.lastObject.row;
    if (rows <= 3) {
        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.roomVm.msgs.count - 1 inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:YES];
        if (rows <= 1) [self.chatScreenView showNewMsgBtn:NO];
    } else {
        [self.chatScreenView showNewMsgBtn:YES];
    }
}

/// 刷新tableView，会自动更新tableView布局
- (void)reloadTableView {
    [self.tableView reloadData];
    [self layoutTableView];
}

/// 更新tableView布局
- (void)layoutTableView {
    // tableView自适应
    CGFloat space = self.chatScreenView.height - self.tableView.contentSize.height;
    if (space > 0) {
        // 如果内容没有完全填充，则自适应为内容高度
        self.tableView.frame = CGRectMake(0, space, Screen_W, self.tableView.contentSize.height);
        self.tableView.contentOffset = CGPointMake(0, 0);
        self.tableView.clipsToBounds = NO;
    } else {
        // 内容完全填充则与公屏一致
        self.tableView.frame = self.chatScreenView.bounds;
        self.tableView.contentOffset = CGPointMake(0, self.tableView.contentSize.height - self.tableView.height);
        self.tableView.clipsToBounds = YES;
    }
}

@end
