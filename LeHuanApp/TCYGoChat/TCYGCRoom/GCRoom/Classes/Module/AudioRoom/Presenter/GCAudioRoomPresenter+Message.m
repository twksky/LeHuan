//
//  GCAudioRoomPresenter+Message.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "GCAudioRoomPresenter+Message.h"
#import "GCAudioRoomPresenter+User.h"
#import "GCAudioRoomPresenter+Room.h"
#import "GCAudioRoomPresenter+Mic.h"
#import "GCAudioRoomPresenter+RoomInfo.h"
#import "GCAudioRoomPresenter+Header.h"
#import "GCAudioRoomPresenter+Timer.h"
#import "GCAudioRoomPresenter+MatchMaking.h"
#import "GCAudioRoomPresenter+Auction.h"
#import <GCPublic/GCGiftModel.h>

@implementation GCAudioRoomPresenter (Message)

#pragma mark - 🌺🌺拉取消息
- (void)getHistoryMsg {
    // 拉取历史消息
    GCLog(@"----- 拉取语聊房历史消息 ------");
    __weak typeof(self) weakSelf = self;
    BOOL shouldAdd = !self.roomVm.msgs.count;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSArray *items = response.data[@"items"];
            for (NSDictionary *item in items.reverseObjectEnumerator) {
                // 服务端没返回会话类型，这里手动赋值下，消息需要根据会话类型来初始化
                NSMutableDictionary *msgDic = item.mutableCopy;
                [msgDic setValue:@(weakSelf.roomVm.conversationType) forKey:MWProperty(GCMessage.new, conversationType)];
                GCMessage *msg = [GCMessage messageFromServiceData:msgDic];
                //            [weakSelf didReceivedMessage:msg update:NO];
                if (!msg.displayMsgEnable) continue;
                [weakSelf.roomVm.msgs insertObject:msg atIndex:0];
            }
        }
//        if (shouldAdd) [weakSelf addLocalMsgs];
        [weakSelf reloadTableViewWhenReceivedNewMsg];
        
    }] getHistoryMessagesWithConversationId:self.roomVm.roomId conversationType:self.roomVm.conversationType timestamp:0 count:20];
}

/// 添加本地消息
- (void)addLocalMsgs {
    // 如果有公告，添加本地的公告消息
    if (self.roomVm.room.announcement) {
        GCRoomMessageContent *content = GCRoomMessageContent.new;
        content.type = GCSystemContentType_Room_InfoUpdate;
        content.infoType = GCRoomInfoTypeAnnouncement;
        content.infoValue = self.roomVm.room.announcement;
        GCMessage *tipMsg = [GCMessage sendMessageWithConversationType:(GCConversationTypeAudioRoom) conversationId:self.roomVm.roomId content:content];
        [self.roomVm.msgs addObject:tipMsg];
    }
    // 添加本地的官方提示消息
    if (self.roomVm.room.systemTip.length) {
        GCLog(@"----- 添加语聊房公告 ------");
        GCRoomMessageContent *content = GCRoomMessageContent.new;
        content.type = GCSystemContentType_Room_SystemTip;
        content.text = self.roomVm.room.systemTip;//@"app官方公告：请勿传播淫秽、色情、暴恐的事，违者将追究法律责任！";
        GCMessage *tipMsg = [GCMessage sendMessageWithConversationType:(GCConversationTypeAudioRoom) conversationId:self.roomVm.roomId content:content];
        if (self.roomVm.mode == GCRoomModeFamily) {
            [self.roomVm.msgs addObject:tipMsg];
        } else {
            [self.roomVm.msgs insertObject:tipMsg atIndex:0];
        }
    }
    [self reloadTableViewWhenReceivedNewMsg];
}


#pragma mark - 🌺🌺收到消息
/// 收到房间消息的通知
- (void)didReceivedRoomMsgNotification:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    
    // 过滤无效消息
    if (!msg || (msg.conversationId != 0 && msg.conversationId != self.roomVm.roomId) || msg.conversationType != self.roomVm.conversationType) return;
    MWSafePerformOnMainThead(^{
        [self didReceivedMessage:msg update:YES];
    })
}

/// 收到消息的处理
- (void)didReceivedMessage:(GCMessage *)msg update:(BOOL)update {
    switch (msg.msgType) {
            
            // 文本消息
        case GCMessageType_Text:
            if (msg.isSender) return;
            break;
            
            // 礼物消息
        case GCMessageType_Gift:
            [self didReceivedGiftMessage:msg];
            break;
            
            // 其他房间消息
        default: {
            switch (msg.contentType) {
                    // 分享房间消息，过滤自己发的
                case GCSystemContentType_Room_Share:
                    if (msg.isSender) return;
                    break;

                    // 用户加入房间
                case GCSystemContentType_Room_Joined:
                    [self didReceivedMemberJoinedRoom:msg];
                    break;
                    
                    // 用户掉线
                case GCSystemContentType_Room_Offline:
                    [self didReceivedMemberOffline:msg];
                    break;
                    
                    // 用户掉线重连
                case GCSystemContentType_Room_Online:
                    [self didReceivedMemberOnline:msg];
                    break;
                    
                    // 用户离开房间
                case GCSystemContentType_Room_Leave:
                    [self didReceivedMemberLeaveRoom:msg];
                    break;
                
                    // 暂时离开
                case GCSystemContentType_Room_SuspendedLeaveMic:
                    [self didReceivedSuspendedLeaveMember:msg];
                    break;
                    
                    // 回到麦位
                case GCSystemContentType_Room_BackMic:
                    [self didReceivedBackMember:msg];
                    break;
                    
                    // 用户被踢出房间
                case GCSystemContentType_Room_RemoveMember:
                    [self didReceivedRemoveMember:msg];
                    break;
                    
                    // 房主变化
                case GCSystemContentType_Room_OwnerChange:
                    [self didReceivedRoomOwnerUpdate:msg];
                    break;
                    
                    // 有人上麦
                case GCSystemContentType_Room_OnMic:
                    [self didReceivedOnMicMsg:msg];
                    break;
                    
                    // 有人下麦
                case GCSystemContentType_Room_OffMic:
                    [self didReceivedOffMicMsg:msg];
                    break;
                    
                    // 收到麦位申请通知
                case GCSystemContentType_Room_OnMicRequest: {
                    [self didReceivedOnMicRequestMsg:msg];
                }
                    break;
                    
                    // 收到麦位申请处理通知
                case GCSystemContentType_Room_OnMicRequestOperation: {
                    [self didReceivedOnMicRequestOperationMsg:msg];
                }
                    break;

                    // 麦位静音
                case GCSystemContentType_Room_MicMute:
                    [self didReceivedMuteMicMsg:msg];
                    break;
                    
                    // 麦位取消静音
                case GCSystemContentType_Room_MicUnmute:
                    [self didReceivedUnmuteMicMsg:msg];
                    break;
                    
                    // 麦位上锁
                case GCSystemContentType_Room_MicLock:
                    [self didReceivedLockMicMsg:msg];
                    break;
                    
                    // 麦位解锁
                case GCSystemContentType_Room_MicUnlock:
                    [self didReceivedUnlockMicMsg:msg];
                    break;
                    
                    // 麦位移动
                case GCSystemContentType_Room_MicSwitch:
                    [self didReceivedSwitchMicMsg:msg];
                    break;
                    
                    // 收到上麦邀请
                case GCSystemContentType_Room_OnMicInvitation: {
                    if (msg.isSender) return;
                    GCRoomMessageContent *content = msg.content;
                    if (content.micId == GCId_GuestMic) {
                        //上嘉宾位
                        [self showBeGuestInvitationView:msg];
                    } else {
                        [self showOnMicInvitationView:msg];
                    }
                }
                    break;
                    
                    // 房间信息变化
                case GCSystemContentType_Room_InfoUpdate:
                    [self didReceivedRoomInfoUpdate:msg];
                    break;
                    
                    // 房间关闭/封禁
                case GCSystemContentType_Room_Close: {
                    GCRoomMessageContent *content = msg.content;
                    self.roomVm.bannedReason = content.reason;
                    [self didReceivedRoomClose];
                }
                    break;
                
                    // 送礼前三榜发生变化
                case GCSystemContentType_Room_TopThree:
                    [self didReceivedRoomRankChange:msg];
                    break;
                    
                    // 热度发生变化
                case GCSystemContentType_Room_HotUpdate:
                    [self didReceivedRoomHotUpdate:msg];
                    break;
                  
                    // 热度被清空
                case GCSystemContentType_Room_HotClear:
                    [self didReceivedRoomHotClear:msg];
                    break;
                                        
                    // 拒绝嘉宾位邀请
                case GCSystemContentType_Room_RejectBeGuest: {
                    [self insertSystemTipMessage:[NSString stringWithFormat:@"%@ 拒绝了你的邀请",msg.ext.nickname]];
                }
                    break;
                    
                    // 添加管理员
                case GCSystemContentType_Room_AddManager: {

                    GCRoomMicModel *micUser = [self.roomVm getMicWithUserId:msg.fromId];
                    if (micUser) micUser.member.role = GCRoomRoleAdmin;
                    if (msg.fromId == self.roomVm.localMember.memberId) {
                        self.roomVm.localMember.role = GCRoomRoleAdmin;
                        GCRoomMessageContent *content = msg.content;
                        self.roomVm.onMicRequestsNum = content.onMicRequestsNum;
                        [self reloadChatBar];
                    }
                    [self insertSystemTipMessage:[NSString stringWithFormat:@"%@ 已被设置为管理员",msg.ext.nickname]];
                }
                    break;
                case GCSystemContentType_Room_RemManager: {
                    GCRoomMicModel *micUser = [self.roomVm getMicWithUserId:msg.fromId];
                    if (micUser) micUser.member.role = GCRoomRoleMember;
                    if (msg.fromId == self.roomVm.localMember.memberId) {
                        self.roomVm.localMember.role = GCRoomRoleMember;
                        [self reloadChatBar];
                    }
                    [self insertSystemTipMessage:[NSString stringWithFormat:@"%@ 已被取消管理员",msg.ext.nickname]];

                }
                    break;
                    // 拍拍房流程变更
                case GCSystemContentType_AuctionRoom_progressChange:
                    [self didUpdateAuctionStatus:msg];
                    break;
                    // 收到出价
                case GCSystemContentType_AuctionRoom_Bid:
                    [self didReceivedRoomAuctionBid:msg];
                    break;
                    
                    // 相亲房流程变更
                case GCSystemContentType_MatchMakingRoom_progressChange:
                    [self didReceivedRoomMatchMakingProgressChange:msg];
                    break;
                    
                    // 相亲房-选择心动用户
                case GCSystemContentType_MatchMakingRoom_selectUser:
                    [self didReceivedRoomMatchMakingSelectedUser:msg];
                    break;
                    
                    // 相亲房-配对失败动效
                case GCSystemContentType_Room_UnmatchedAnimation:
                    [self didReceivedRoomUnmatchAnimation:msg];
                    break;
                    
                    // 其他消息及无法识别消息
                default:
                    break;
            }
        }
            break;
    }
    if (!msg.displayMsgEnable) return;
    [self.roomVm.msgs addObject:msg];
    if (update) [self reloadTableViewWhenReceivedNewMsg];
}


#pragma mark - 收到礼物消息
- (void)didReceivedGiftMessage:(GCMessage *)msg {
    GCGiftMessageContent *content = msg.content;
    // 更新热度
    for (GCGiftMicUser *user in content.micUsers) {
        GCRoomMicModel *mic = [self.roomVm getMicWithUserId:user.userId];
        if (mic) mic.member.hot += user.gift.coin;
        [self didUpdateMatchMakingHeart:mic];
    }
    // 收到礼物者的麦位Id
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:content.userId];
    if (mic) content.micId = mic.micId;
    
    if (MWCache.audioRoomEffectEnable) {
        if (msg.conversationType == GCConversationTypeAudioRoom ||
            msg.conversationType == GCConversationTypePlayAudioRoom) {
            for (GCGiftMicUser *micUser in content.micUsers) {
                if (micUser.gift) {
                    GCGiftDisplayPriority priority = GCGiftDisplayPriorityLow;
                    if (micUser.userId == MWCache.user.userId) {
                        priority = GCGiftDisplayPriorityNormal;
                    }
                    if (msg.fromId == MWCache.user.userId) {
                        priority = GCGiftDisplayPriorityHigh;
                    }
                    [self.vapView addGiftModel:micUser.gift priority:priority];
                }
            }
        }
        
    }
    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ReceiveGiftMessageCombo object:msg];

//            [self.comboAnimationView showWithGiftMessage:msg];
}


#pragma mark - 🌺🍀成员相关
#pragma mark - 收到用户加入房间消息
- (void)didReceivedMemberJoinedRoom:(GCMessage *)msg {
    // 更新在线用户数
    if (self.roomVm.room.rankInfos) {
        self.roomVm.room.rankInfos.roomUserNum += 1;
    } else {
        [self getTopThreeRank];
    }
}


#pragma mark - 收到用户掉线消息
- (void)didReceivedMemberOffline:(GCMessage *)msg {
    if (msg.isSender) return;
    GCRoomMessageContent *content = msg.content;
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic) return;
    mic.member.offlineTimestamp = content.offlineTimestamp;
    mic.member.status = GCRoomMemberStatusOffline;
    mic.member.isLeave = YES;
    [self addTimerAction:(GCAudioRoomTimerActionOffline)];
}


#pragma mark - 收到用户掉线重连消息
- (void)didReceivedMemberOnline:(GCMessage *)msg {
    if (msg.isSender) return;
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic) return;
    mic.member.offlineTimestamp = 0;
    mic.member.status = GCRoomMemberStatusNormal;
    mic.member.isLeave = NO;
}


#pragma mark - 收到用户离开房间消息
- (void)didReceivedMemberLeaveRoom:(GCMessage *)msg {
    if (msg.isSender) return;
//    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
//    if (mic) [self member:mic.member offMicSuccess:mic];
    // 更新在线人数
    if (self.roomVm.room.rankInfos) {
        self.roomVm.room.rankInfos.roomUserNum -= 1;
    } else {
        [self getTopThreeRank];
    }
}


#pragma mark - 收到用户被踢出房间消息
- (void)didReceivedRemoveMember:(GCMessage *)msg {
    if (msg.isSender) {
        // 自己被踢
        MWToast.showMsg(@"你已被房主踢出房间");
        [self leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
        return;
    }
    // 别人被踢
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (mic) {
        [mic.member resetOffMic];
        [mic resetOffMic];
    }
}


#pragma mark - 收到房主变化消息
- (void)didReceivedRoomOwnerUpdate:(GCMessage *)msg {
    // 非家族语聊房，房主是不会变化的
    if (self.roomVm.mode != GCRoomModeFamily) {
        MWLog(@"-------------------------- 【Error】房主变化消息错误，非家族语聊房：%ld --------------------------", self.roomVm.mode);
        return;
    }
    GCRoomMessageContent *content = msg.content;
    self.roomVm.room.ownerId = content.userId;
    [self.roomVm resetOwner];
    // 如果成为房主的是自己，要刷新ChatBar
    if (content.userId == self.roomVm.localMember.memberId) {
        [self reloadChatBar];
    }
}


#pragma mark - 🌺🍀房间信息相关
#pragma mark - 收到房间信息变化
- (void)didReceivedRoomInfoUpdate:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    switch (content.infoType) {
            // 房间名称变化
        case GCRoomInfoTypeName:
            self.roomVm.room.name = content.infoValue;
            break;
            
            // 房间背景变化
        case GCRoomInfoTypeBackgroundImageId:
            self.roomVm.room.backgroundImageId = [content.infoValue longLongValue];
            [self updateBackgroundImage];
            break;
            
            // 公告更新
        case GCRoomInfoTypeAnnouncement:
            self.roomVm.room.announcement = content.infoValue;
            break;

            // 加入权限更新
        case GCRoomInfoTypePermission:
            self.roomVm.room.permission = [content.infoValue intValue];
            break;
            
            // 自由上麦更新
        case GCRoomInfoTypeOnMicFree: {
            GCRoomMicPermission micPermission = [content.infoValue intValue];
            if (self.roomVm.room.micPermission == micPermission) return;
            self.roomVm.room.micPermission = micPermission;
            // 自由上麦，清空申请数量
            if (micPermission == GCRoomMicPermissionFree) {
                self.roomVm.onMicRequestsNum = 0;
                self.roomVm.localMember.isOnMicRequest = NO;
            }
            [self reloadChatBar];
        }
            break;
            
            // 房间模式变化
        case GCRoomInfoTypeMode: {
            GCRoomMode mode = [content.infoValue intValue];
            if (self.roomVm.mode == mode) return;
            [self.roomVm updateRoomMode:mode];
            [self insertSystemTipMessage:[NSString stringWithFormat:@"房间模式已切换到%@",mode == GCRoomModeAuction ? @"关系拍拍": @"心动交友"]];
        }
            break;

        default:
            break;
    }
}


#pragma mark - 收到送礼榜单变化消息
- (void)didReceivedRoomRankChange:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    if (self.roomVm.room.rankInfos) {
        self.roomVm.room.rankInfos.topThree = content.topThree;
    } else {
        //极限情况，重新拉取
        [self getTopThreeRank];
    }
}


#pragma mark - 收到热度变化消息
- (void)didReceivedRoomHotUpdate:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    self.roomVm.room.hot = content.hot;
}


#pragma mark - 收到热度清空消息
- (void)didReceivedRoomHotClear:(GCMessage *)msg {
    [self clearMemberHot];
}


#pragma mark - 🌺🍀收到麦位相关消息
#pragma mark - 收到用户上麦消息
- (void)didReceivedOnMicMsg:(GCMessage *)msg {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (mic) return;
    GCRoomMessageContent *content = msg.content;
    mic = [self.roomVm getMicWithMicId:content.micId];
    if (msg.isSender) {
        // 如果是自己，切换角色
        [self.engine setRole:GCRtcRoleBroadcaster];
        self.roomVm.localMember.isOnMicRequest = NO;
    }
    QX9_GCRoomMember_MY7 *member = msg.isSender ? self.roomVm.localMember : [QX9_GCRoomMember_MY7 memberWithId:msg.fromId];
    member.familyRole = (GCFamilyRole)content.familyRole;
    member.hot = content.hot;
    member.role = msg.ext.roomRole;
    if (msg.ext.avatar.length) member.user.avatar = msg.ext.avatar;
    [self member:member onMicSuccess:mic];
}


#pragma mark - 收到用户下麦消息
- (void)didReceivedOffMicMsg:(GCMessage *)msg {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic) return;
    if (msg.isSender) {
        // 如果是自己，切换角色
        [self.engine setRole:GCRtcRoleAudience];
        if (mic.micId == GCId_GuestMic) {
            MWToast.show(@"已被请下嘉宾位");
            [MWAlerter hideAlerterId:GCAlerterId_PlayRoomsetBasePrice];
        }
    }
    [self member:mic.member offMicSuccess:mic];
}


#pragma mark - 收到麦位静音消息
- (void)didReceivedMuteMicMsg:(GCMessage *)msg {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic || mic.isMute) return;
    if (msg.isSender) {
        // 如果是自己，切换角色
        [self.engine setRole:GCRtcRoleAudience];
    }
    [self updateMicSpeaking:NO fromMember:mic.member.memberId];
    if (mic.member.memberId > 0) {
        mic.isMute = YES;
    } else {
        MWLog(@"-------------------------- 收到麦位静音消息错误，麦上成员为空：content = %@， mic = %@ --------------------------", msg.content.yy_modelToJSONObject, mic.yy_modelToJSONObject);
    }
}


#pragma mark - 收到麦位取消静音消息
- (void)didReceivedUnmuteMicMsg:(GCMessage *)msg {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic || !mic.isMute) return;
    if (msg.isSender) {
        // 如果是自己，切换角色
        [self.engine setRole:(self.roomVm.localMember.isBroadcast ? GCRtcRoleBroadcaster : GCRtcRoleAudience)];
    }
    if (mic.member.memberId > 0) {
        mic.isMute = NO;
    } else {
        MWLog(@"-------------------------- 收到麦位取消静音消息错误，麦上成员为空：content = %@， mic = %@ --------------------------", msg.content.yy_modelToJSONObject, mic.yy_modelToJSONObject);
    }
}


#pragma mark - 收到麦位上锁消息
- (void)didReceivedLockMicMsg:(GCMessage *)msg {
    if (msg.isSender) return;
    GCRoomMessageContent *content = msg.content;
    GCRoomMicModel *mic = [self.roomVm getMicWithMicId:content.micId];
    if (mic.isLock) return;
    if (!mic.member.memberId) {
        mic.isLock = YES;
    } else {
        MWLog(@"-------------------------- 收到麦位上锁消息错误：content = %@， mic = %@ --------------------------", content.yy_modelToJSONObject, mic.yy_modelToJSONObject);
    }
}


#pragma mark - 收到麦位解锁消息
- (void)didReceivedUnlockMicMsg:(GCMessage *)msg {
    if (msg.isSender) return;
    GCRoomMessageContent *content = msg.content;
    GCRoomMicModel *mic = [self.roomVm getMicWithMicId:content.micId];
    if (mic.isLock) {
        mic.isLock = NO;
    } else {
        MWLog(@"-------------------------- 收到麦位解锁消息错误：content = %@， mic = %@ --------------------------", content.yy_modelToJSONObject, mic.yy_modelToJSONObject);
    }
}


#pragma mark - 收到麦位移动消息
- (void)didReceivedSwitchMicMsg:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
//    GCRoomMicModel *mic = [self.roomVm getMicWithMicId:content.oldMicId];
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (content.newMicId == mic.micId) return;
    [self member:mic.member onMicSuccess:[self.roomVm getMicWithMicId:content.newMicId]];
}


#pragma mark - 收到麦位申请通知
- (void)didReceivedOnMicRequestMsg:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    int64_t nowReqNum = self.roomVm.onMicRequestsNum;
    self.roomVm.onMicRequestsNum = content.onMicRequestsNum;
    if (nowReqNum == 0 && content.onMicRequestsNum > 0) {
        [self reloadChatBar];
    }
}


#pragma mark - 收到麦位申请处理通知
- (void)didReceivedOnMicRequestOperationMsg:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    int64_t nowReqNum = self.roomVm.onMicRequestsNum;
    self.roomVm.onMicRequestsNum = content.onMicRequestsNum;
    if (content.userId == MWCache.user.userId) {
        // 处理的是自己的申请
        self.roomVm.localMember.isOnMicRequest = NO;
        [self reloadChatBar];
    } else {
        if (nowReqNum > 0 && content.onMicRequestsNum == 0) {
            [self reloadChatBar];
        }
    }
    if (content.userId == MWCache.user.userId && content.op == 2) {
        [self insertSystemTipMessage:@"管理员拒绝了你的上麦申请"];
    }
}


#pragma mark - 收到暂时离开麦位
- (void)didReceivedSuspendedLeaveMember:(GCMessage *)msg {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic) return;
    if (msg.isSender && mic.member.isLeave) return;
    mic.member.isLeave = YES;
    mic.member.status = GCRoomMemberStatusOffline;
    if (msg.isSender) {
        // 如果是自己，切换角色
        [self.engine setRole:GCRtcRoleAudience];
        [self reloadChatBar];
    }
}


#pragma mark - 收到回到麦位（取消暂离）
- (void)didReceivedBackMember:(GCMessage *)msg {
    GCRoomMicModel *mic = [self.roomVm getMicWithUserId:msg.fromId];
    if (!mic) return;
    if (msg.isSender && !mic.member.isLeave) return;
    mic.isMute = NO;
    mic.member.isOnMicRequest = NO;
    mic.member.isLeave = NO;
    mic.member.status = GCRoomMemberStatusNormal;
    if (msg.isSender) {
        // 如果是自己，切换角色
        [self.engine setRole:GCRtcRoleBroadcaster];
        [self reloadChatBar];
    }
}


#pragma mark - 🌺🍀相亲房
/// 相亲房流程变更
- (void)didReceivedRoomMatchMakingProgressChange:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    GCRoomMatchMakingStatus status = (GCRoomMatchMakingStatus)content.progress;
    if (status == GCRoomMatchMakingStatusDating) {
        status = GCRoomMatchMakingStatusMatched;
    }
    [self didUpdateMatchMakingStatus:status];
}

/// 选择心动用户
- (void)didReceivedRoomMatchMakingSelectedUser:(GCMessage *)msg {
    GCRoomMessageContent *content = msg.content;
    [self member:content.userId didSelectedMatchMakingMember:content.targetId];
}

/// 配对失败动画
- (void)didReceivedRoomUnmatchAnimation:(GCMessage *)msg {
    [self playUnmatchedAnimation];
}


#pragma mark - 🌺🌺发送消息
/// 发送消息
- (void)sendMessage:(GCMessage *)message progress:(void (^)(float progress))progress {
    [self insertMessage:message];
    [self.api sendMessage:message progress:progress completion:^(MWResponseModel *response) {
    }];
}

/// 发送文本消息
- (void)sendTextMessage:(NSString *)text {
    // 去除空格
    NSString *string = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!string.length) {
        MWToast.showMsg(@"请输入内容");
        return;
    };
    // 构造消息
    GCMessageContent *content = [GCMessageContent contentWithText:string];
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.roomVm.conversationType conversationId:self.roomVm.roomId content:content];
    // 清空输入框
    [self.chatBar setInputText:nil];
    // 发送消息
    [self sendMessage:message progress:nil];
}

/// 发送分享房间消息
- (void)sendShareRoomMessage:(int64_t)conversationId conversationType:(GCConversationType)conversationType {
    if (conversationId == 0) return;
    MWToast.showMsg(@"已邀请");
    {
        // 发送单聊/群聊邀请消息
        GCMessageContent *content = [GCMessageFactory audioRoomInviteContentWithId:self.roomVm.roomId avatar:self.roomVm.coverUrl name:self.roomVm.room.name mode:self.roomVm.mode token:self.roomVm.channel.token];
        GCMessage *msg = [GCMessage sendMessageWithConversationType:(conversationType) conversationId:conversationId content:content];
        [GCApi.new sendMessage:msg progress:nil completion:nil];
    }
    {
        // 发送语聊房分享消息
        // 构造消息
        GCRoomMessageContent *content = GCRoomMessageContent.new;
        content.type = GCSystemContentType_Room_Share;
        content.mode = self.roomVm.mode;
        GCMessage *message = [GCMessage sendMessageWithConversationType:self.roomVm.conversationType conversationId:self.roomVm.roomId content:content];
        // 发送消息
        [self sendMessage:message progress:nil];
    }
}


#pragma mark - 🌺🌺插入消息
/// 不发送消息，仅插入
- (void)insertMessage:(GCMessage *)message {
    message.ext = [GCMessageExt extWithUser:MWCache.user];
    message.ext.roomRole = self.roomVm.localMember.role;
    [self.roomVm.msgs addObject:message];
    [self reloadTableView];
    [self.tableView scrollToRowAtIndexPath:[NSIndexPath indexPathForRow:self.roomVm.msgs.count - 1 inSection:0] atScrollPosition:(UITableViewScrollPositionBottom) animated:YES];
}

/// 插入系统文本消息
- (void)insertSystemTipMessage:(NSString *)text {
    // 去除空格
    NSString *string = [text stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!string.length) return;
    GCRoomMessageContent *content = GCRoomMessageContent.new;
    content.type = GCSystemContentType_Room_SystemTip;
    content.text = text;
    GCMessage *tipMsg = [GCMessage sendMessageWithConversationType:(GCConversationTypePlayAudioRoom) conversationId:self.roomVm.roomId content:content];
    [self insertMessage:tipMsg];
}

@end
