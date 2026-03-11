//
//  GCAudioRoomPresenter+User.m
//  GCRoom
//
//  Created by alfie on 2022/4/2.
//

#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Mic.h"
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/GCUserDetailModel.h>
#import <GCPublic/GCUserInfoPopView.h>
#import <GCPublic/GCDataBase.h>
#import "QX9_GCRoomAuctionedListViewController_MY7.h"

@implementation GCAudioRoomPresenter (User)

#pragma mark - 展示用户信息弹窗
- (void)showUserInfoView:(int64_t)userId {
    if (userId == 0) return;
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        QX9_GCAudioRoomUserInfoViewController_MY7 *userVc = QX9_GCAudioRoomUserInfoViewController_MY7.new;
        userVc.roomVm = weakself.roomVm;
        userVc.delegate = weakself;
        float height = 320+36+34+10+SafeArea_H;

        if (response.isSuccess) {
            GCUserDetailModel *userDetail = response.data;
            
            userVc.user = userDetail.user;
            if (!weakself.roomVm.localMember.isOwnerOrAdmin || userId == MWCache.user.userId) {
                height -= 34;
            }
            if (userDetail.user.privacy.hideWealth && userDetail.user.noble.nobleId <= 0 && userId != MWCache.user.userId) {
                height -= (44+12);
            }
            if (userDetail.family.familyId <= 0 ) {
                height -= 64;
            }

            int line = [GCUserInfoPopView userBaseInfoLineWithUser:userDetail.user];
            if (line < 1) {
                height -= 26;
            }
        } else {
            userVc.user = nil;
            MWToast.showMsg(response.msg);
        }

        userVc.popViewH = height;
        MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:userVc cornerRadius:24 height:height toParentVc:weakself.viewController];
        maker.alerterId = GCAlerterId_RoomUser;
        maker.alerterCategory = GCAlerterCategoryAudioRoom;
        [MWAlerter alertMaker:maker];

    }] getUserInfoDetailWithUserId:userId access:NO];
    
}



#pragma mark - GCAudioRoomUserInfoDelegate
/// 点击家族
- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickFamily:(int64_t)familyId {
    UIViewController *vc = [GCIMModuleService getChatRoomDetaillViewControllerWithRoomId:familyId];
    [self.viewController.navigationController pushViewController:vc animated:YES];
//
//    WeakSelf(self);
//    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
//        if (response.code == GCResponseCodeFailed_FamilyDiss) {
//            MWToast.showMsg(@"家族已不存在了哦");
//        } else {
//            GCFamilyDetailModel *detailModel = response.data;
//            if (detailModel.info.inFamily || detailModel.permission.isPublic) {
//                UIViewController *ctl = [GCIMModuleService getChatViewControllerWithConversationId:familyId type:GCConversationTypeGroupChat];
//                [weakself.viewController.navigationController pushViewController:ctl animated:YES];
//            } else {
//                MWToast.showMsg(@"暂时无法进入哦");
//            }
//        }
//    }] getFamilyInfoWithFamilyId:familyId];
}

- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickGoUserDetail:(int64_t)userId {
    [self.viewController.navigationController pushViewController:[GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeNone] animated:YES];
}

/// 点击用户详情底部按钮
- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickFunctionType:(GCUserInfoFuncType)funcType {

    switch (funcType) {
            // @TA
        case GCUserInfoFuncType_At:
            [self atAction:infoView.user.nickname];
            break;
        
            // 关注
        case GCUserInfoFuncType_Attention:
            [self attentionUserWithId:infoView.userId];
            break;
            
            // 搭讪
        case GCUserInfoFuncType_Accost:
            [self accostionUserWithId:infoView.userId];
            break;
            
            // 私信
        case GCUserInfoFuncType_Chat: {
            UIViewController *vc = [GCIMModuleService getChatViewControllerWithUser:infoView.user];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
            // 送礼
        case GCUserInfoFuncType_SendGift:
            [self sendGiftActionWithUserId:infoView.userId];
            break;
            
            // 邀请上麦
        case GCUserInfoFuncType_InviteUpMic:
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self inviteMemberOnMic:infoView.userId];
            break;
            
            // 请下麦
        case GCUserInfoFuncType_DnMic: {
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self removeMemberFromMic:infoView.userId];
        }
            break;
            
            // 闭麦
        case GCUserInfoFuncType_CloseMic:
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self muteMemberFromMic:infoView.userId];
            break;
          
            // 踢出语聊房
        case GCUserInfoFuncType_KickoutAudioRoom:
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self removeMember:infoView.userId];
            break;
            
            // 邀请成为嘉宾
        case GCUserInfoFuncType_InviteSpecialGuest:
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self inviteMemberBeGuest:infoView.userId];
            break;
            
            //邀请下嘉宾
        case GCUserInfoFuncType_DnSpecialGuest:
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self removeMemberFromMic:infoView.userId];
            break;
            
        default:
            break;
    }
}

/// 查看拍拍成绩
- (void)audioRoomUserInfo:(QX9_GCAudioRoomUserInfoViewController_MY7 *)infoView didClickAuctionHistory:(int64_t)userId {
    QX9_GCRoomAuctionedListViewController_MY7 *vc = QX9_GCRoomAuctionedListViewController_MY7.new;
    vc.userId = userId;
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:vc cornerRadius:16 height:392 - 34 + SafeArea_H toParentVc:self.viewController];
    maker.alerterId = GCAlerterId_AuctionedRelationListVC;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
}

#pragma mark - 点击事件
/// @TA
- (void)atAction:(NSString *)nickname {
    if (!nickname.length) return;
    [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
    self.chatBar.inputText = [NSString stringWithFormat:@"%@@%@ ", self.chatBar.inputText, nickname];
    self.chatBar.status = GCAudioRoomChatBarStatusKeyboard;
}

/// 送礼
- (void)sendGiftActionWithUserId:(int64_t)userId {
    NSMutableArray *users = NSMutableArray.new;
    for (GCRoomMicModel *micMem in self.roomVm.onMemberMics) {
        if (micMem.member.user.userId > 0) {
            micMem.member.user.micId = micMem.micId;
            [users addObject:micMem.member.user];
        }
    }
    [GCGiftModuleService showAudioRoomWithModel:self.roomVm.room.mode roomId:self.roomVm.roomId reciverId:userId conversationId:self.roomVm.room.familyId conversationType:self.roomVm.room.mode == GCRoomModeFamily ? GCConversationTypeAudioRoom : GCConversationTypePlayAudioRoom micUsers:users inView:self.viewController.view];

//    [GCGiftModuleService showWithReciverId:userId conversationId:self.roomVm.room.familyId conversationType:GCConversationTypeAudioRoom roomId:self.roomVm.room.roomId familyMembers:users inView:self.viewController.view];
}

/// 踢出语聊房
- (void)removeMember:(int64_t)memberId {
    if (!memberId) {
        MWLog(@"-------------------------- 【Error】removeMember，memberId == 0 --------------------------");
        return;
    }
    __weak typeof(self) weakSelf = self;
    [[[self.viewController.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        GCRoomMicModel *mic = [weakSelf.roomVm getMicWithUserId:memberId];
        if (weakSelf.roomVm.mode == GCRoomModeMatchMaking && weakSelf.roomVm.room.isMatched && mic.datingMicModel) {
            if (mic.member.isLeave) return;
            // 如果是相亲房的心动约会环节，且为配对成功的麦位，则处理为暂离状态
            mic.member.isLeave = YES;
        } else {
            if (mic) {
                [mic.member resetOffMic];
                [mic resetOffMic];
            }
        }
        //通知更新在线用户列表
        NSDictionary *info = @{
            @"roomId": @(self.roomVm.roomId),
            @"roomMode": @(self.roomVm.mode),
            @"memberId": @(memberId),
        };
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidKickOutAudioRoomMember object:info];
    }] removeMember:memberId fromRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 搭讪
- (void)accostionUserWithId:(int64_t)userId {

    [[[self.api makeHudOption:MWProgressHudOptionAll] makeSuccessHandler:^(MWResponseModel *response) {
        MWToast.showMsg(@"搭讪成功");
        GCUserModel *user = [GCDatabase getUserWithId:userId];
        if (user) {
            user.liked = YES;
            MWDS_Sync(user, liked);
        }
    }]setHomeListLikeUserWithUserId:userId];
}

/// 关注
- (void)attentionUserWithId:(int64_t)userId {

    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        MWToast.showMsg(@"关注成功");
        GCUserModel *user = [GCDatabase getUserWithId:userId];
        if (user) {
            user.isAttention = YES;
            MWDS_Sync(user, isAttention);
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.showMsg(response.msg);
    }] payAttentionUserWithUserId:userId];

}

@end
