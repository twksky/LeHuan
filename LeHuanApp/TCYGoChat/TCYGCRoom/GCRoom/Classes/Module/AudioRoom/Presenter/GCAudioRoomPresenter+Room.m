//
//  GCAudioRoomPresenter+Room.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "GCAudioRoomPresenter+Room.h"
#import "GCAudioRoomPresenter+Float.h"
#import "GCAudioRoomPresenter+Header.h"
#import "GCAudioRoomPresenter+Message.h"
#import "QX9_GCRoomBannedViewController_MY7.h"

@implementation GCAudioRoomPresenter (Room)

#pragma mark - 房间控制
/// 加入房间，并获取声网房间信息
- (void)joinRoom:(BOOL)pushVcIfSuccess mode:(GCRoomMode)mode {
    // 进入的是新房间，需要释放旧的，保存新的
    if (pushVcIfSuccess) {
        GCAudioRoomPresenter *presenter = (GCAudioRoomPresenter *)[GCRoomModuleService.currentRoomVc performSelector:@selector(presenter)]; 
        if (presenter) [presenter leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
        GCRoomModuleService.currentRoomVc = self.viewController;
    }
    // 加入房间，会返回房间信息
    __weak typeof(self) weakSelf = self;
    [[[[self.viewController.api makeSuccessHandler:^(MWResponseModel *response) {
        
        if (pushVcIfSuccess) {
            // 停止第三方APP播放
            [GoChat.audioSessionProxy stopOtherAppPlay];
            [GoChat.currentVc.navigationController pushViewController:weakSelf.viewController animated:YES];
            MWLog(@"-------------------------- 加入房间：%lld --------------------------", weakSelf.roomVm.roomId);
        }
        [weakSelf.roomVm updateFromRoomData:response.data];
        GCRoomChannelModel *channel = weakSelf.roomVm.channel;
        // 加入声网房间
        [weakSelf.engine joinRoom:channel.channelName token:channel.token userId:channel.uid remoteView:nil];
        // 设置声网房间角色（静音或麦下设置为观众角色）
        [weakSelf.engine setRole:(weakSelf.roomVm.localMember.isBroadcast ? GCRtcRoleBroadcaster : GCRtcRoleAudience)];
        // 更新背景
        [weakSelf updateBackgroundImage];
        // 更新头部
        [weakSelf.headerView attachData:weakSelf.roomVm];
        // 更新麦位
        [weakSelf reloadMicView];
        // 更新ChatBar
        [weakSelf reloadChatBar];
        // 更新浮窗
        [weakSelf.roomFloatView attachData:weakSelf.roomVm];
        // 获取送礼前三榜
        [weakSelf getTopThreeRank];
        
        [weakSelf addLocalMsgs];
        //埋点
        if (weakSelf.roomVm.mode != GCRoomModeFamily) {
            if (MWCache.roomFrontSource.length) {
                MWCache.roomFrontSource = @"";
            }
        }
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        // 房间被封禁，展示封禁页面
        if (response.code == GCResponseCodeRoomBanned) {
            weakSelf.roomVm.bannedReason = response.msg;
            [weakSelf onRoomBanned];
            return;
        }
        // 网络没问题，加入失败直接离开房间
        if (GoChat.isSocketLoggedIn) {
            MWToast.showMsg(response.msg);
            [weakSelf leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
            return;
        }
        MWToast.showMsg(response.msg);
        if (pushVcIfSuccess && GCRoomModuleService.currentRoomVc == weakSelf.viewController) {
            GCRoomModuleService.currentRoomVc = nil;
        }
    }] makeHudOption:(MWProgressHudOptionOnlyHud)] joinRoom:self.roomVm.roomId mode:mode];
}

/// 收起房间进入后台，房间不释放
- (void)onBackgroundRoomMode {
    GCRoomModuleService.currentRoomVc = self.viewController;
    [self showRoomFloatView];
    MWLog(@"-------------------------- 房间进入后台模式 --------------------------");
}

/// 房间进入前台
- (void)onForegroundRoomMode {
    [self hideFloatView];
    if (!GCRoomModuleService.currentRoomVc) {
        // 如果房间不存在，则释放资源
        MWLog(@"-------------------------- 点击浮窗错误：房间已释放：%@ --------------------------", self.roomVm.yy_modelToJSONObject);
        return;
    }
    MWLog(@"-------------------------- 房间进入前台模式 --------------------------");
    [GoChat.currentVc.navigationController pushViewController:GCRoomModuleService.currentRoomVc animated:YES];
}

/// 离开房间
- (void)leaveRoom:(GCLeaveRoomOption)option newOwnerId:(int64_t)newOwnerId completion:(MWResponseBlock)completion {
    switch (option) {
            
            // 只离开声网房间
        case GCLeaveRoomOptionEngineRoom: {
            if (_engine) {
                [self.engine leaveRoom];
//                [self.engine destroy];
                self.engine = nil;
            }
        }
            break;
            
            // 只离开服务器房间
        case GCLeaveRoomOptionServiceRoom: {
            // 离开房间...不依赖接口请求结果，本地都要退出
            [[self.api makeCompletionHandler:completion] leaveRoom:self.roomVm.roomId newOwner:newOwnerId mode:self.roomVm.mode];
            // 释放浮窗
            [self hideFloatView];
            // 释放控制器
            GCRoomModuleService.currentRoomVc = nil;
            if (self.viewController.navigationController) {
                [self.viewController.navigationController popViewControllerAnimated:YES];
            }
        }
            break;

            // 离开声网和服务器房间
        default: {
            if (newOwnerId > 0) {
                // 指定房主离开房间...需要依赖接口请求结果
                __weak typeof(self) weakSelf = self;
                [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
                    if (response.isSuccess) [weakSelf onLeaveRoomSuccess];
                    if (completion) completion(response);
                }] leaveRoom:self.roomVm.roomId newOwner:newOwnerId mode:self.roomVm.mode];
            } else {
                // 离开房间...不依赖接口请求结果，直接退出
                [self.api leaveRoom:self.roomVm.roomId newOwner:newOwnerId mode:self.roomVm.mode];
                [self onLeaveRoomSuccess];
            }
        }
            break;
    }
}

/// 成功离开服务器房间
- (void)onLeaveRoomSuccess {
    if (_engine) {
        [self.engine leaveRoom];
//        [self.engine destroy];
        self.engine = nil;
    }
    if (self.roomVm.mode != GCRoomModeFamily) {
        // 埋点已移除
    }

    
    // 释放浮窗
    [self hideFloatView];
    // 关闭弹窗
    [MWAlerter hideAlerterCategory:GCAlerterCategoryAudioRoom];
    MWLog(@"-------------------------- 成功离开房间：%lld --------------------------", self.roomVm.roomId);
    UINavigationController *navigationController = self.viewController.navigationController;
    if (navigationController) {
        if (navigationController.childViewControllers.lastObject == GCRoomModuleService.currentRoomVc) {
            [navigationController popViewControllerAnimated:YES];
        } else {
            NSMutableArray *childViewControllers = navigationController.childViewControllers.mutableCopy;
            if ([childViewControllers containsObject:GCRoomModuleService.currentRoomVc]) {
                [childViewControllers removeObject:GCRoomModuleService.currentRoomVc];
                navigationController.viewControllers = childViewControllers;
            }
        }
    }
    // 释放控制器
    GCRoomModuleService.currentRoomVc = nil;
}

/// 收到房间被关闭、封禁的通知
- (void)didReceivedRoomClose {
    // 收起键盘
    self.chatBar.status = GCAudioRoomChatBarStatusNormal;
    // 弹窗之前先离开声网房间
    [self leaveRoom:GCLeaveRoomOptionEngineRoom newOwnerId:0 completion:nil];
    if (self.roomVm.mode == GCRoomModeFamily) {
        // 家族语聊房，关闭房间
        MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"房间已关闭" msg:@"当前房主已关闭该语聊房" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
            // 离开房间
            [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
        } hideWhenTouchOutside:NO];
        maker.level = GCAlerterLevel_RoomClose;
        if (GoChat.currentVc == self.viewController) {
            maker.style.backgroundColor = nil;
        }
        [MWAlerter alertMaker:maker];
    } else {
        // 娱乐房，房间被封禁
        [self onRoomBanned];
    }
}

/// 房间被封禁
- (void)onRoomBanned {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    [MWAlerter hideAlerterCategory:GCAlerterCategoryAudioRoom];
    QX9_GCRoomBannedViewController_MY7 *vc = QX9_GCRoomBannedViewController_MY7.new;
    vc.reason = self.roomVm.bannedReason;
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
    [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
}

/// 房间切换模式
- (void)updateRoomMode {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    
    [self.roomVm resetMatchMaking];
    [self.roomVm resetAuction];
    // 重置视图
    [self resetSubViews];
    // 移除弹窗
    [MWAlerter hideAlerterCategory:GCAlerterCategoryAudioRoom];
    [GCGiftModuleService hideSendGiftView];
}


#pragma mark - 转让房主
/// 显示指定房主的弹窗
- (void)showSelectOwnerView:(NSArray *)members {

    QX9_GCRoomSelectOwnerView_MY7 *selectOwnerView = [[QX9_GCRoomSelectOwnerView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, 68))];
    [selectOwnerView attachData:members];
    // 弹窗
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"选择一名房主后退出房间" msg:nil leftTitle:@"取消" leftAction:nil rightTitle:@"转移房主并退出" rightAction:^(MWAlerter *alerter) {
        // 转让房主
        [self updateRoomOwner:members[selectOwnerView.selectedIndex] leaveRoom:YES];
    } hideWhenTouchOutside:YES];
    
    maker.style.customView = selectOwnerView;
    maker.style.itemMargin = UIEdgeInsetsMake(30, 0, 30, 0);
    [MWAlerter alertMaker:maker];
}

/// 转让房主，leaveRoom:转让后是否离开房间
- (void)updateRoomOwner:(QX9_GCRoomMember_MY7 *)member leaveRoom:(BOOL)leaveRoom {
    [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:member.memberId completion:nil];
}



@end
