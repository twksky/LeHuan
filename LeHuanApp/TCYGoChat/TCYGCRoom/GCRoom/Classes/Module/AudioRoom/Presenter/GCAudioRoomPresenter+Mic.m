//
//  GCAudioRoomPresenter+Mic.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "GCAudioRoomPresenter+Mic.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <MWUIKit/MWSystemTool.h>
#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Engine.h"
#import "GCAudioRoomPresenter+Timer.h"

@implementation GCAudioRoomPresenter (Mic)

#pragma mark - 请求麦克风权限
- (void)requestMicrophonePermission:(void(^)(BOOL granted, BOOL open))completion {
    [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Microphone completion:^(BOOL granted, BOOL firstTime) {
        // 同意权限
        if (granted) {
            completion(granted, NO);
            return;
        }
        // 首次系统弹窗被拒绝
        if (firstTime) {
            completion(granted, NO);
            return;
        }
        
        // 用户拒绝过，再次弹出自定义弹窗
        [MWAlerter alertTitle:@"无法访问麦克风" msg:GCKey_MicPermissionTip leftTitle:@"忽略" leftAction:^(MWAlerter *alerter) {
            completion(granted, NO);
        } rightTitle:@"去开启" rightAction:^(MWAlerter *alerter) {
            [MWSystemTool openURLToSystemSetting];
            completion(granted, YES);
        } hideWhenTouchOutside:NO];
    }];
}


#pragma mark - 麦位控制
/// 自己上麦
- (void)onMic:(GCRoomMicModel *)mic {
    
    if (!mic) [self trackOnMic:nil];
    
    __weak typeof(self) weakSelf = self;
    __block GCRoomMicModel *onMic = mic;
    BOOL isLeave = self.roomVm.localMember.isLeave;
    [self requestMicrophonePermission:^(BOOL granted, BOOL open) {
        if (!granted) return;
        [[[weakSelf.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
            if (isLeave) {
                // 暂离状态重新上麦
                if (!weakSelf.roomVm.localMember.isLeave) return;
                weakSelf.roomVm.localMember.isLeave = NO;
                weakSelf.roomVm.localMember.mic.isMute = NO;
                [weakSelf reloadChatBar];
            } else {
                if (!onMic) {
                    int64_t micId = [[response.data valueForKey:@"pos"] longLongValue];
                    onMic = [weakSelf.roomVm getMicWithMicId:micId];
                    if (!onMic) {
                        MWLog(@"-------------------------- 上麦错误,response：%@ --------------------------", response.data);
                    }
                }
                
                // 更新数据
                [weakSelf member:weakSelf.roomVm.localMember onMicSuccess:onMic];
            }
            // 切换角色
            [weakSelf.engine setRole:GCRtcRoleBroadcaster];
        }] onMic:mic.micId forRoom:weakSelf.roomVm.roomId mode:weakSelf.roomVm.mode];
    }];
}

/// 自己下麦
- (void)offMic:(GCRoomMicModel *)mic {
    if (!mic.micId) {
        MWLog(@"-------------------------- 【Error】offMic，micId = 0 --------------------------");
        return;
    }
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        if (weakSelf.roomVm.mode == GCRoomModeMatchMaking && weakSelf.roomVm.room.isMatched && weakSelf.roomVm.localMember.mic.datingMicModel) {
            if (weakSelf.roomVm.localMember.isLeave) return;
            // 如果是相亲房的心动约会环节，且自己为配对成功的麦位，则处理为暂离状态
            weakSelf.roomVm.localMember.isLeave = YES;
            [weakSelf reloadChatBar];
        } else {
            [weakSelf member:weakSelf.roomVm.localMember offMicSuccess:mic];
        }
        // 切换角色
        [weakSelf.engine setRole:GCRtcRoleAudience];
    }] member:self.roomVm.localMember.memberId offMic:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 自己麦位静音/取消静音
- (void)muteMic:(BOOL)mute {
    GCRoomMicModel *mic = self.roomVm.localMember.mic;
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        mic.isMute = mute;
        [weakSelf updateMicSpeaking:NO fromMember:mic.member.memberId];
        // 切换角色
        [weakSelf.engine setRole:(weakSelf.roomVm.localMember.isBroadcast ? GCRtcRoleBroadcaster : GCRtcRoleAudience)];
    }] member:self.roomVm.localMember.memberId muteMic:mute micId:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 将用户踢下麦
- (void)removeMemberFromMic:(int64_t)userId {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:userId];
    if (!userId || !mic.micId) {
        MWLog(@"-------------------------- 【Error】removeMemberFromMic，userId = %lld, micId = %lld --------------------------", userId, mic.micId);
        return;
    }
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        if (weakSelf.roomVm.mode == GCRoomModeMatchMaking && weakSelf.roomVm.room.isMatched && mic.datingMicModel) {
            if (mic.member.isLeave) return;
            // 如果是相亲房的心动约会环节，且为配对成功的麦位，则处理为暂离状态
            mic.member.isLeave = YES;
        } else {
            // 更新数据
            [weakSelf member:mic.member offMicSuccess:mic];
        }
    }] member:userId offMic:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 将用户闭麦（静音）
- (void)muteMemberFromMic:(int64_t)userId {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:userId];
    if (!userId || !mic.micId) {
        MWLog(@"-------------------------- 【Error】muteMemberFromMic，userId = %lld, micId = %lld --------------------------", userId, mic.micId);
        return;
    }
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        mic.isMute = YES;
        [weakSelf updateMicSpeaking:NO fromMember:userId];
    }] member:userId muteMic:YES micId:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 麦位上锁/关闭
- (void)lockMic:(GCRoomMicModel *)mic {
    if (!mic.micId) {
        MWLog(@"-------------------------- 【Error】lockMic，micId = 0 --------------------------");
        return;
    }
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        mic.isLock = YES;
    }] lockMic:YES micId:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 麦位解锁/打开
- (void)unlockMic:(GCRoomMicModel *)mic {
    if (!mic.micId) {
        MWLog(@"-------------------------- 【Error】unlockMic，micId = 0 --------------------------");
        return;
    }
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        mic.isLock = NO;
    }] lockMic:NO micId:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 移动麦位
- (void)switchToMic:(GCRoomMicModel *)mic {
    if (!mic.micId) {
        MWLog(@"-------------------------- 【Error】switchToMic，micId = 0 --------------------------");
        return;
    }
    __weak typeof(self) weakSelf = self;
    [[[self.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
        if (weakSelf.roomVm.localMember.mic.micId == mic.micId) return;
        [weakSelf member:weakSelf.roomVm.localMember onMicSuccess:mic];
    }] switchFromMic:self.roomVm.localMember.mic.micId toMic:mic.micId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 根据权限自动上麦或申请上麦
- (void)onMicOrRequestOnMic:(GCRoomMicModel *)mic {
    if (self.roomVm.mode == GCRoomModeFamily) {
        [self onMic:mic];
        return;
    }
    if (self.roomVm.room.micPermission == GCRoomMicPermissionFree || self.roomVm.localMember.isOwnerOrAdmin) {
        [self onMic:mic];
    } else {
        [self requestOnMic:mic];
    }
}


#pragma mark - 上麦邀请
/// 邀请用户上麦
- (void)inviteMemberOnMic:(int64_t)userId {
    [[[self.viewController.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
                
    }] inviteMemberOnMic:userId forRoom:self.roomVm.roomId mode:self.roomVm.mode];
}

/// 邀请成为嘉宾
- (void)inviteMemberBeGuest:(int64_t)userId {
    [[[self.viewController.api makeHudOption:MWProgressHudOptionAll] makeSuccessHandler:^(MWResponseModel *response) {
        MWToast.show(@"已发送邀请，等待对方接受");
    }] inviteMemberBeGuest:userId forRoom:self.roomVm.roomId];
}

/// 展示上麦邀请的弹窗
- (void)showOnMicInvitationView:(GCMessage *)msg {
    // 如果房间处于收起状态，则不弹窗
    if (self.roomFloatView) return;
    self.chatBar.status = GCAudioRoomChatBarStatusNormal;
    QX9_GCReceivedOnMicInvitationView_MY7 *invitationView = [[QX9_GCReceivedOnMicInvitationView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 188+SafeArea_H))];
    self.onMicInvitationView = invitationView;
    invitationView.delegate = self;
    if (!msg.ext) msg.ext = GCMessageExt.new;
    if (!msg.ext.avatar) msg.ext.avatar = self.roomVm.owner.user.avatar;
    if (!msg.ext.nickname) msg.ext.nickname = self.roomVm.owner.user.nickname;
    [invitationView attachData:msg];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:invitationView alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:YES];
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = nil;
    maker.alerterId = GCAlerterId_RoomOnMicInvitation;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    maker.didHideHandle = ^(MWAlerter *alerter, MWAlerterHideReason reason) {
        [self removeTimerAction:GCAudioRoomTimerActionOnMicInvitation];
    };
    [MWAlerter alertMaker:maker];
    self.roomVm.onMicInvitationRemainingTime = 11;
    [self.onMicInvitationView updateTime:--self.roomVm.onMicInvitationRemainingTime];
    // 添加定时器事件
    [self addTimerAction:(GCAudioRoomTimerActionOnMicInvitation)];
}

/// 展示成为嘉宾邀请弹窗
- (void)showBeGuestInvitationView:(GCMessage *)msg {
    if (self.roomFloatView) return;
    self.chatBar.status = GCAudioRoomChatBarStatusNormal;
    QX9_GCReceiveBeGuestInvitationView_MY7 *invitationView = [[QX9_GCReceiveBeGuestInvitationView_MY7 alloc] initWithFrame:CGRectMake(0, Screen_H, Screen_W, 188+SafeArea_H)];
    invitationView.delegate = self;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:invitationView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:NO];
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = [UIColor colorWithWhite:0 alpha:0.1];
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    maker.alerterId = GCAlerterId_RoomBeGuestInvitation;
    [MWAlerter alertMaker:maker];
}

#pragma mark - GCReceivedOnMicInvitationViewDelegate
/// 点击取消
- (void)cancelActionOnInvitationView:(QX9_GCReceivedOnMicInvitationView_MY7 *)invitationView {
    [MWAlerter hideAlerterId:GCAlerterId_RoomOnMicInvitation];
}

/// 点击同意
- (void)acceptActionOnMicInvitationView:(QX9_GCReceivedOnMicInvitationView_MY7 *)invitationView {
    __weak typeof(self) weakSelf = self;
    [self requestMicrophonePermission:^(BOOL granted, BOOL open) {
        if (!granted) return;
        [[[weakSelf.viewController.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
            [MWAlerter hideAlerterId:GCAlerterId_RoomOnMicInvitation];
        }] acceptedOnMicInvitation:weakSelf.roomVm.roomId mode:weakSelf.roomVm.mode];
    }];
}


#pragma mark - GCReceiveBeGuestInvitationViewDelegate
/// 点击拒绝
- (void)cancelActionBeGuestInvitationView:(QX9_GCReceiveBeGuestInvitationView_MY7 *)invitationView {
    [[[self.viewController.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        [MWAlerter hideAlerterId:GCAlerterId_RoomBeGuestInvitation];
    }] acceptedBeGuestInvitation:self.roomVm.roomId isReject:YES];
}

/// 点击同意
- (void)acceptActionBeGuestInvitationView:(QX9_GCReceiveBeGuestInvitationView_MY7 *)invitationView {
    __weak typeof(self) weakSelf = self;
    [self requestMicrophonePermission:^(BOOL granted, BOOL open) {
        if (!granted) {
            [MWAlerter hideAlerterId:GCAlerterId_RoomBeGuestInvitation];
            return;
        }
        [[[weakSelf.viewController.api makeHudOption:(MWProgressHudOptionAll)] makeCompletionHandler:^(MWResponseModel *response) {
            [MWAlerter hideAlerterId:GCAlerterId_RoomBeGuestInvitation];
        }] acceptedBeGuestInvitation:self.roomVm.roomId isReject:NO];
    }];
}


#pragma mark - 点击麦位 GCAudioRoomMicViewDelegate
/// 点击麦位
- (void)micView:(QX9_GCAudioRoomMicView_MY7 *)micView didSelectedItemAtIndex:(NSInteger)index {
    [self didSelectedMic:self.roomVm.mics[index]];
}

/// 相亲房-点击未配对成功的麦位
- (void)matchMakingMicView:(QX9_GCRoomMatchMakingMicView_MY7 *)matchMakingMicView didSelectedUnmatchedMicAtIndex:(NSInteger)index {
    [self didSelectedMic:self.roomVm.unmatchedMics[index]];
}

/// 点击麦位
- (void)didSelectedMic:(GCRoomMicModel *)mic {
    [self trackOnMic:mic];
    switch (self.roomVm.mode) {
        case GCRoomModeAuction:
            if (mic.member.isLeave) return;
            [self didSelectedAuctionRoomMic:mic];
            break;
        case GCRoomModeMatchMaking:
            if (mic.member.isLeave) return;
            [self didSelectedMatchMakingRoomMic:mic];
            break;
        default:
            [self didSelectedFamilyRoomMic:mic];
            break;
    }
}

/// 点击家族语聊房麦位
- (void)didSelectedFamilyRoomMic:(GCRoomMicModel *)mic {
    // 麦上有用户，点击弹出用户详情
    if (mic.member.memberId > 0) {
        [self showUserInfoView:mic.member.user.userId];
        return;
    }
    // 麦上无用户，判断自己的身份
    switch (self.roomVm.localMember.familyRoomRole) {
            // 自己是房主
        case GCFamilyRoomRoleOwner: {
            if (mic.isLock) {
                // 麦位已锁
                MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"麦位设置" items:@[@"打开麦位"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                    [self unlockMic:mic];
                }];
                maker.style.backgroundColor = nil;
                maker.alerterCategory = GCAlerterCategoryAudioRoom;

                [MWAlerter alertMaker:maker];
            } else {
                // 麦位未锁
                MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"麦位设置" items:@[@"关闭麦位", @"移动麦位"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                    index ? [self switchToMic:mic] : [self lockMic:mic];
                }];
                maker.style.backgroundColor = nil;
                maker.alerterCategory = GCAlerterCategoryAudioRoom;
                [MWAlerter alertMaker:maker];
            }
        }
            break;
            
            // 自己是麦上主播
        case GCFamilyRoomRoleBroadcaster: {
            if (!mic.isLock) {
                // 麦位未锁，直接移动到麦位
                [self switchToMic:mic];
            }
        }
            break;
            
            // 自己是麦下观众
        default:
            if (!mic.isLock) {
                // 麦位未锁，上麦
                [self onMic:mic];
            }
            break;
    }
}

/// 点击相亲房麦位
- (void)didSelectedMatchMakingRoomMic:(GCRoomMicModel *)mic {
    // 麦上有用户，点击弹出用户详情
    if (mic.member.memberId > 0) {
        [self showUserInfoView:mic.member.user.userId];
        return;
    }
    // 主持人
    if (self.roomVm.localMember.isHost) return;
    // 麦上用户
    if (self.roomVm.localMember.mic) {
        // 移动麦位
        [self switchToMic:mic];
        return;
    }
    // 麦下用户，上麦或申请上麦
    [self onMicOrRequestOnMic:mic];
}

/// 点击拍拍房麦位
- (void)didSelectedAuctionRoomMic:(GCRoomMicModel *)mic {
    // 麦上有用户，点击弹出用户详情
    if (mic.member.memberId > 0) {
        [self showUserInfoView:mic.member.user.userId];
        return;
    }
    
//    if (self.roomVm.localMember.isHost || self.roomVm.localMember.isGuest) {
//        ///主持人或嘉宾点击其他空麦位无交互
//        return;
//    }
    
    // 麦上用户
    if (self.roomVm.localMember.mic) {
        MWToast.showMsg(@"你已经在麦上");
        return;
    }
    // 麦下用户，上麦或申请上麦
    [self onMicOrRequestOnMic:mic];
}


#pragma mark - 更新数据
/// 更新说话状态
- (void)updateMicSpeaking:(BOOL)isSpeaking fromMember:(int64_t)memberId {
//    NSString *key = [NSString stringWithFormat:@"%lld", memberId];
//    BOOL hasSpeaker = (BOOL)[self.roomVm.speakingMembers valueForKey:key];
    // 状态不同则更新状态
//    if (hasSpeaker != isSpeaking) {
//        [self.roomVm.speakingMembers setValue:isSpeaking ? @(YES) : nil forKey:key];
        GCRoomMicModel *mic = [self.roomVm getMicWithUserId:memberId];
        //        MWLog(@"-------------------------- 用户说话状态变化,userId = %lld, isSpeaking = %d --------------------------", userId, isSpeaking);
        if (!mic) return;
    if (mic.isSpeaking != isSpeaking) mic.isSpeaking = isSpeaking;
//    }
}

/// 用户成功上麦，更新数据
- (void)member:(QX9_GCRoomMember_MY7 *)member onMicSuccess:(GCRoomMicModel *)mic {
    if (!mic) return;
    QX9_GCRoomMember_MY7 *micMember = member;
    if (member.memberId == self.roomVm.localMember.memberId) micMember = self.roomVm.localMember;
    micMember.isLeave = NO;
    micMember.offlineTimestamp = 0;
    micMember.status = GCRoomMemberStatusNormal;
    micMember.isOnMicRequest = NO;
    GCRoomMicModel *oldMic = micMember.mic;
    BOOL isMute = oldMic.isMute;
    // 如果是移动麦位，需要重置旧的麦位的数据
    if (oldMic) {
        // 相亲房中的心动选择，需要将旧麦位数据带到新麦位
        if (self.roomVm.mode == GCRoomModeMatchMaking) {
            mic.matchMic = oldMic.matchMic;
            for (GCRoomMicModel *model in self.roomVm.memberMics) {
                if (model.matchMic == oldMic) model.matchMic = mic;
            }
        }
        if (oldMic.member == micMember && oldMic.micId != mic.micId) [oldMic resetOffMic];
    }
    micMember.mic = mic;
    // 判断是否主持人上麦
    if (micMember.isHost) {
        [self.roomVm resetHost];
        self.roomVm.host = micMember;
    }
    // 判断是否嘉宾上麦
    else if (micMember.isGuest) {
        [self.roomVm resetGuest];
        self.roomVm.guest = micMember;
    }
    mic.member = micMember;
    if (micMember.familyRoomRole == GCFamilyRoomRoleAudience) micMember.familyRoomRole = GCFamilyRoomRoleBroadcaster;
    mic.isLock = NO;
    mic.isMute = isMute;
    // 更新ChatBar
    if (micMember == self.roomVm.localMember) [self reloadChatBar];
}

/// 用户成功下麦，更新数据
- (void)member:(QX9_GCRoomMember_MY7 *)member offMicSuccess:(GCRoomMicModel *)mic {
    if (!mic) return;
    // 更新说话状态
    [self updateMicSpeaking:NO fromMember:member.memberId];
    // 重置数据
    switch (self.roomVm.mode) {
            // 拍拍房间
        case GCRoomModeAuction: {
            // 判断是否主持人下麦
            if (member.isHost) {
                [self.roomVm resetHost];
            }
            // 判断是否嘉宾下麦
            else if (member.isGuest) {
                [self.roomVm resetGuest];
            }
        }
            break;
            
            // 相亲房间
        case GCRoomModeMatchMaking: {
            // 判断是否主持人下麦
            if (member.isHost) [self.roomVm resetHost];
            switch (self.roomVm.room.matchMakingStatus) {
                    // 心动选择环节，清空选择数据
                case GCRoomMatchMakingStatusMatching: {
                    mic.matchMic = nil;
                    for (GCRoomMicModel *model in self.roomVm.memberMics) {
                        if (model.matchMic == mic) {
                            model.matchMic = nil;
                        }
                    }
                }
                    break;
                   // 心动约会环节，更新未配对列表
                case GCRoomMatchMakingStatusMatched:
                case GCRoomMatchMakingStatusDating:
//                    // 如果是已配对用户下麦，要作为暂离处理
//                    if (mic.datingMicModel) {
//                        mic.member.isLeave = YES;
//                        if (member == self.roomVm.localMember) [self reloadChatBar];
//                        return;
//                    }
                    // 如果是未配对列表用户下麦，更新列表
                    if ([self.roomVm.unmatchedMics containsObject:mic]) {
                        [self.roomVm.unmatchedMics removeObject:mic];
                        self.roomVm.updateUnmatchedMic = YES;
                    }
                    break;
                    
                default:
                    break;
            }
        }
            break;
            
        default:
            break;
    }
    [member resetOffMic];
    [mic resetOffMic];
    // 更新ChatBar
    if (member == self.roomVm.localMember) [self reloadChatBar];
}


#pragma mark - 上麦申请
/// 申请上麦
- (void)requestOnMic:(GCRoomMicModel *)mic {

    __weak typeof(self) weakSelf = self;
    [self requestMicrophonePermission:^(BOOL granted, BOOL open) {
        if (!granted) return;
        [[[weakSelf.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
            MWToast.showMsg(@"已申请排麦，请耐心等待房主或管理员同意");
            // 更新数据
            weakSelf.roomVm.localMember.isOnMicRequest = YES;
            // 刷新ChatBar
            [weakSelf reloadChatBar];
        }] requestOnMicForRoom:self.roomVm.roomId mode:self.roomVm.mode];
    }];
}


#pragma mark - 埋点

- (void)trackOnMic:(GCRoomMicModel *)onMic {
    if (self.roomVm.mode == GCRoomModeAuction || self.roomVm.mode == GCRoomModeMatchMaking) {
        if (onMic.micId != GCId_HostMic) {
            NSString *trackStr = self.roomVm.mode == GCRoomModeAuction ? GCTrack_qxapp_AuctionRoom_module_click_mic : GCTrack_qxapp_DateRoom_module_click_mic;
            NSString *progress = self.roomVm.mode == GCRoomModeAuction ? self.roomVm.auctionStatusName : self.roomVm.matchMarkingStatusName;
            int64_t micId = onMic.micId;
            if (micId == 0) {
            } else {
                micId = micId < 0 ? 0: micId;
            }
        }
    }

}
@end
