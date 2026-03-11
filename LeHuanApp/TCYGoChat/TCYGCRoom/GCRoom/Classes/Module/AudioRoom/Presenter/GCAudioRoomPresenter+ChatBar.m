//
//  GCAudioRoomPresenter+ChatBar.m
//  GCRoom
//
//  Created by alfie on 2022/3/30.
//

#import "GCAudioRoomPresenter+ChatBar.h"
#import "GCAudioRoomPresenter+Setting.h"
#import "GCAudioRoomPresenter+RoomInfo.h"
#import "GCAudioRoomPresenter+Mic.h"
#import "QX9_GCAudioRoomSettingView_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "GCAudioRoomPresenter+Message.h"
#import "QX9_GCRoomOnMicRequestListViewController_MY7.h"

@implementation GCAudioRoomPresenter (ChatBar)

#pragma mark - GCAudioRoomChatBarDelegate
/// chatBar 状态变化回调
- (void)chatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar didChangeStatus:(GCAudioRoomChatBarStatus)status {
    // tableView定位到最下方
    if (self.roomVm.msgs.count > 0) {
        [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:MAX(self.roomVm.msgs.count - 1, 0) inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:YES];
    }
}

/// chatBar Frame变化回调
- (void)chatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar didChangeFrame:(CGRect)frame {
    switch (chatBar.status) {
            // 键盘收起状态
        case GCAudioRoomChatBarStatusNormal: {
            // 展示头部和麦位视图
            if (self.micView.alpha < 1) {
                self.micView.alpha = 1;
//                self.headerView.y = StatusBar_H;
                [self.headerView mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.top.offset(StatusBar_H);
                }];
            }
            CGFloat y = CGRectGetMaxY(self.micView.frame);
            self.chatScreenView.frame = CGRectMake(0, y, Screen_W, self.roomVm.room_H - y - self.roomVm.chatBarVm.chatBar_H);
        }
            break;
            
            // 其他状态
        default: {
            // 隐藏头部和麦位视图
            if (self.micView.alpha > 0) {
                self.micView.alpha = 0;
                [self.headerView mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.top.offset(-(StatusBar_H +self.headerView.height));
                }];

//                self.headerView.y = - self.headerView.height;
            }
            // 公屏顶部间距固定，高度自适应
            CGFloat topInset = StatusBar_H + self.headerView.height;
            CGFloat chatScreen_H = (self.roomVm.room_H - topInset - self.roomVm.chatBarVm.input_H - self.roomVm.chatBarVm.supplement_H);
            self.chatScreenView.frame = CGRectMake(0, topInset, Screen_W, chatScreen_H);
        }
            break;
    }
    [self layoutTableView];
}

/// 发送文本消息
- (void)chatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar sendTextMessage:(NSString *)text {
    [self sendTextMessage:text];
}

/// 点击输入框
- (void)inputActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    self.chatBar.status = GCAudioRoomChatBarStatusKeyboard;
}

/// 点击表情
- (void)emojiActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    self.chatBar.status = (self.chatBar.status == GCAudioRoomChatBarStatusEmoji) ? GCAudioRoomChatBarStatusKeyboard : GCAudioRoomChatBarStatusEmoji;
}

/// 点击礼物
- (void)giftActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    NSMutableArray *users = NSMutableArray.new;
    for (GCRoomMicModel *micMem in self.roomVm.onMemberMics) {
        if (micMem.member.user.userId > 0) {
            micMem.member.user.micId = micMem.micId;
            [users addObject:micMem.member.user];
        }
    }
    [GCGiftModuleService showAudioRoomWithModel:self.roomVm.room.mode roomId:self.roomVm.roomId reciverId:0 conversationId:self.roomVm.room.familyId conversationType:self.roomVm.room.mode == GCRoomModeFamily ? GCConversationTypeAudioRoom : GCConversationTypePlayAudioRoom micUsers:users inView:self.viewController.view];

    if (self.roomVm.mode != GCRoomModeFamily) {
        NSString *trackStr = self.roomVm.mode == GCRoomModeAuction ? GCTrack_qxapp_AuctionRoom_button_click : GCTrack_qxapp_DateRoom_button_click;
        NSString *trackBtnName = self.roomVm.mode == GCRoomModeAuction ? @"拍拍房间礼物":@"相亲交友房间礼物";
        NSString *progress = self.roomVm.mode == GCRoomModeAuction ? self.roomVm.auctionStatusName : self.roomVm.matchMarkingStatusName;
    }
    
    
//    [GCGiftModuleService showWithReciverId:0 conversationId:self.roomVm.room.familyId conversationType:GCConversationTypeAudioRoom roomId:self.roomVm.room.roomId familyMembers:users inView:self.viewController.view];
}

/// 点击静音
- (void)muteActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    [self muteMic:!self.roomVm.localMember.mic.isMute];
}

/// 点击上麦申请列表
- (void)onMicRequestsActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    QX9_GCRoomOnMicRequestListViewController_MY7 *requestVc = QX9_GCRoomOnMicRequestListViewController_MY7.new;
    requestVc.roomId = self.roomVm.roomId;
    requestVc.isAdminMode = self.roomVm.localMember.isOwnerOrAdmin;
    __weak typeof(self) weakSelf = self;
    // 跳转用户详情
    requestVc.jump2UserDetailHandler = ^(int64_t userId) {
        UIViewController *ctl = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeNone];
        [weakSelf.viewController.navigationController pushViewController:ctl animated:YES];
    };
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:requestVc cornerRadius:24 height:Screen_W * 386 / 375.0 toParentVc:self.viewController];
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
}

/// 点击上下麦
- (void)micActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    if (self.roomVm.localMember.mic) {
        if (self.roomVm.localMember.isLeave) {
            // 暂离状态，属于上麦
            [self onMicOrRequestOnMic:nil];
        } else if (self.roomVm.mode == GCRoomModeMatchMaking && self.roomVm.room.matchMakingStatus != GCRoomMatchMakingStatusPrepare && !self.roomVm.localMember.isHost) {
            // 相亲房-非准备阶段 && 非主持人 下麦需要二次确认
            MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:@"下麦后将退出本次交友游戏，是否确认下麦？" leftTitle:@"取消" leftAction:nil rightTitle:@"确认" rightAction:^(MWAlerter *alerter) {
                [self offMic:self.roomVm.localMember.mic];
            } hideWhenTouchOutside:YES];
            maker.style.backgroundColor = nil;
            maker.alerterCategory = GCAlerterCategoryAudioRoom;
            [MWAlerter alertMaker:maker];
        } else {
            // 下麦
            [self offMic:self.roomVm.localMember.mic];
        }
    } else {
        // 上麦
        [self onMicOrRequestOnMic:nil];
    }
}

/// 点击更多（房间设置）
- (void)moreActionOnChatBar:(QX9_GCAudioRoomChatBar_MY7 *)chatBar {
    [self showSettingView];
}


@end
