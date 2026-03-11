//
//  GCChatPresenter+User.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "GCChatPresenter+User.h"
#import "GCChatPresenter+Cell.h"
#import "GCChatPresenter+ChatBar.h"
#import "QX9_GCMemberListModel_MY7.h"
#import "QX9_GCChatViewController_MY7.h"

#import <GCGift/QX9_GCRedPacket_MY7.h>

@implementation GCChatPresenter (User)

#pragma mark - 请求用户信息，更新到本地
- (void)requestUserInfo {

    if (self.chatVm.conversation.type == GCConversationTypeChat && self.chatVm.conversation.user.userId > 0) {
        WeakSelf(self);
        [[self.api makeCompletionHandler:^(MWResponseModel *response) {
            if (!weakself.chatVm.conversation.user.account.length) {
                MWToast.showMsg(@"数据请求失败");
                [GCDatabase deleteConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type isDeleteMessages:YES];
                [weakself.viewController.navigationController popViewControllerAnimated:YES];
            }
            [weakself updateMoreView];
            [weakself configBackGroupView];
            
            weakself.chatVm.userDetail = response.data;
            
            [self updateCardView:weakself.chatVm.userDetail.pictures];
            [self configPlayerView];
            [weakself showNextLevelTips];
            
            //处理全部封禁用户
            [weakself handlerActiveAllBan];
            
            
        }] getUserInfoDetailWithUserId:self.chatVm.conversation.user.userId access:NO];
       
        [[self.api makeSuccessHandler:^(MWResponseModel *response) {
            // 破冰提示
            [weakself configIceBreakView];
        }] getUserInfoDetailWithUserId:MWCache.user.userId access:NO];
    }
}

///请求家族成员
- (void)requestFamilyMembers {
    
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        WeakSelf(self);
        [[[self.api makeDataClass:QX9_GCMemberListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
            QX9_GCMemberListModel_MY7 *listModel = (QX9_GCMemberListModel_MY7 *)response.data;
            weakself.chatVm.conversation.family.members = listModel.members;
        }] getFamilyMembersWithPos:0 size:self.chatVm.conversation.family.memberNum familyId:self.chatVm.conversation.conversationId rankType:GCFamilyMemberRankTypeNone];
    }
}


- (void)getMineInFamily {
    WeakSelf(self);
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        NSArray *array = [response.data valueForKey:@"members"];
        if (array.count > 0) {
            NSDictionary *dic = array[0];
            GCFamilyMemberModel *member = [GCFamilyMemberModel yy_modelWithJSON:dic];
            if (member) {
                weakself.chatVm.conversation.family.muteStatus = member.muteStatus;
                weakself.chatVm.conversation.family.rmMuteTime = member.rmMuteTime;
                if (MWCache.user.family.familyId == weakself.chatVm.conversation.family.familyId) {
                    MWCache.user.family.muteStatus = member.muteStatus;
                    MWCache.user.family.rmMuteTime = member.rmMuteTime;
                }
            }
            return;
        }
    }] getGroupMemberWithFamilyId:self.chatVm.conversation.family.familyId memberIds:@[@(MWCache.user.userId)]];
}

- (void)requestFamilyTopMsg {
    
    WeakSelf(self);
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        if (response.data) {
            GCMessage *msg = [GCMessage messageFromServiceData:[response.data valueForKey:@"msg"]];
            if (msg && msg.fromId > 0) {
                [weakself showTopMsgWithMsg:msg];
            }
        }
    }] getFamilyTopMsgWithFamilyId:self.chatVm.conversation.conversationId];
    
}

- (void)visitorEnterFamily {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        if (self.chatVm.conversation.family.familyId != MWCache.user.family.familyId) {
            WeakSelf(self);
            [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
                ///登录成功。当前游客需要重新调用进入房间接口
                [NSNotificationCenter.defaultCenter addObserver:weakself selector:@selector(visitorEnterFamily) name:GCNotification_SocketLoggedIn object:nil];

            }] makeFailureHandler:^(MWResponseModel *response) {
                MWToast.showMsg(response.msg);
                [weakself.viewController.navigationController popViewControllerAnimated:YES];
            }] enterFamilyChatWithFamilyId:self.chatVm.conversation.conversationId];
        }
    }
}

- (void)visitorLeaveFamily {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        if (self.chatVm.conversation.family.familyId != MWCache.user.family.familyId) {
            if ([GoChat.currentVc isKindOfClass:QX9_GCChatViewController_MY7.class]) {
                GCChatViewModel *vm = [(QX9_GCChatViewController_MY7 *)GoChat.currentVc chatVm];
                if (vm.conversation.type == self.chatVm.conversation.type && vm.conversation.conversationId == self.chatVm.conversation.conversationId) {
                    ///再进入聊天就不调用离开
                    return;
                }
            }
            [[NSNotificationCenter defaultCenter] removeObserver:self name:GCNotification_SocketLoggedIn object:nil];
            [[GCApi new] exitFamilyChatWithFamilyId:self.chatVm.conversation.conversationId];
        }
    }
}

- (void)requestFamilyUnreceiveRedPacket {
    
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        if (self.chatVm.conversation.family.familyId == MWCache.user.family.familyId) {
            WeakSelf(self);
            [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
                NSArray *array = [NSArray yy_modelArrayWithClass:QX9_GCRedPacket_MY7.class json:[response.data valueForKey:@"items"]];
                if (array.count > 0) {
                    [weakself addCircleOpenRedPackets:array];
                }
            }] makeFailureHandler:^(MWResponseModel *response) {
            }] getUnreceiveRedPacketListWithFamily:self.chatVm.conversation.conversationId];
        }
    }
}

- (void)requestFamilyInfo {
    if (self.chatVm.conversation.family) {
        ///有值即 进入前已经先请求过
        [self requestFamilyMembers];
        [self getMineInFamily];
        [self gethotestAudioRoom];
        return;
    }
    
    WeakSelf(self);
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        GCFamilyDetailModel *model = response.data;
        weakself.chatVm.conversation.family = model.info;
        
        [weakself requestFamilyMembers];
        [weakself getMineInFamily];
        [weakself gethotestAudioRoom];
    }] getFamilyInfoWithFamilyId:self.chatVm.conversation.conversationId];
}

- (void)gethotestAudioRoom {
    if (self.chatVm.conversation.family.level.level < MWCache.globalConfig.familyCfg.createVoiceRoomLevelThreshold) {
        return;
    }
    WeakSelf(self);
    [[self.api makeSuccessHandler:^(MWResponseModel *response) {
        if (response.data) {
            NSDictionary *room = [response.data valueForKey:@"room"];
            if (room && [room isKindOfClass:NSDictionary.class]) {
                [weakself.hotRoomView attachDataWithName:[room valueForKey:@"name"] avatar:[room valueForKey:@"icon"] roomId:[[room valueForKey:@"id"] longLongValue]];
            }
        }
    }] getHotestAudioRoomWithFamilyId:self.chatVm.conversation.conversationId];
    
}


#pragma mark - noti

- (void)didReceivedMessageFamilyChange:(NSNotification *)notification {
    GCMessage *msg = notification.object;
    if (!msg) {
        return;
    }
    
    WeakSelf(self);
    switch (msg.contentType) {
        case GCSystemContentType_FamilyDiss: {
            [[UIApplication sharedApplication].keyWindow endEditing:YES];
            if (self.chatVm.conversation.conversationId == MWCache.user.family.familyId) {
                MWAlerterMaker *alertMaker = [MWAlerterMaker alertTitle:@"该家族已解散" msg:nil leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                    [weakself.viewController.navigationController popToRootViewControllerAnimated:YES];
                } hideWhenTouchOutside:NO];
                alertMaker.alerterId = GCAlerterId_OutFamily;
                [MWAlerter alertMaker:alertMaker];
            }
        }
            break;
        case GCSystemContentType_FamilyMute:
        case GCSystemContentType_FamilyDisMute: {
            if (msg.conversationId == self.chatVm.conversation.conversationId) {
                self.chatVm.conversation.family.muteStatus = (msg.contentType == GCSystemContentType_FamilyMute ? GCFamilyMemberMuteTypeMute : GCFamilyMemberMuteTypeNormal);
                GCSystemMessageContent *content = msg.content;
                
                int64_t rmMuteTime = [[content.payload valueForKey:@"rmMuteTime"] longLongValue];
                self.chatVm.conversation.family.rmMuteTime = (msg.contentType == GCSystemContentType_FamilyMute ? rmMuteTime : 0);
                
            }
        }
            break;
        case GCSystemContentType_FamilyJobSet: {

        }
            break;
        case GCSystemContentType_FamilyJobRev: {
            self.chatVm.conversation.family.role = GCFamilyMemberRoleTypeNormal;
        }
            break;
        case GCSystemContentType_FamilyOut:
        case GCSystemContentType_VisitorOutFamily:{
            GCSystemMessageContent *content = msg.content;
            
            int64_t outFamilyId = [[content.payload valueForKey:@"familyId"] longLongValue];
            if (self.chatVm.conversation.conversationId == outFamilyId) {
                [[UIApplication sharedApplication].keyWindow endEditing:YES];
                MWAlerterMaker *alertMaker = [MWAlerterMaker alertTitle:@"你已经被踢出群聊" msg:nil leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
                    [weakself.viewController.navigationController popToRootViewControllerAnimated:YES];
                } hideWhenTouchOutside:NO];
                alertMaker.alerterId = GCAlerterId_OutFamily;
                [MWAlerter alertMaker:alertMaker];
            }
        }
            break;
            
        case GCSystemContentType_VisortMuteChange: {
            GCSystemMessageContent *content = msg.content;
            int64_t muteFamilyId = [[content.payload valueForKey:@"id"] longLongValue];
            if (muteFamilyId == self.chatVm.conversation.family.familyId) {
                NSInteger muteStatus = [[content.payload valueForKey:@"status"] integerValue];
                if (muteStatus == 1) {
                    self.chatVm.conversation.family.muteStatus = GCFamilyMemberMuteTypeMute;
                } else {
                    self.chatVm.conversation.family.muteStatus = GCFamilyMemberMuteTypeNormal;
                }
            }
        }
            break;
        default:
            break;
    }
    
}

- (void)didReceivedMemberChange:(NSNotification *)notification {
    
    GCMessage *msg = notification.object;
    if (!msg || !(msg.conversationId == self.chatVm.conversation.conversationId && msg.conversationType == self.chatVm.conversation.type)) {
        return;
    }
    
    switch (msg.msgType) {
//        case GCMessageType_ReceivedGroupDissovle  :
//        case GCMessageType_ReceivedGroupOwnerChange:
//        case GCMessageType_ReceivedGroupCreated :
        case GCMessageType_ReceivedGroupMemberAdd :
        case GCMessageType_ReceivedGroupMemberRem :
        case GCMessageType_ReceivedGroupMemberExit :
        case GCMessageType_ReceivedGroupMemberJoin : {
            [self requestFamilyInfo];
        }
            break;
        case GCMessageType_ReceivedGroupTouristsJoin :
        case GCMessageType_ReceivedGroupTouristsExit : {
            [GCApi.new getUserInfoDetailWithUserId:msg.fromId access:NO];
        }
            break;
        case GCMessageType_System : {
            if (msg.contentType ==  GCSystemContentType_JoinFamily ||
                msg.contentType ==  GCSystemContentType_ExitFamily) {
                [self requestFamilyInfo];
            }
        }
            break;
        default:
            break;
    }
}



#pragma mark - 认证弹框提示
- (void)alertAuthentication
{
    GCUserModel *user = MWCache.user;
    if(user.gender == GCGenderTypeFemale && !user.realAuth && !user.idAuth){
        
        MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"您还未完成认证" msg:@"完成真人认证和实名认证后才能聊天哦" leftTitle:@"暂不认证" leftAction:^(MWAlerter *alerter) {
            [self.viewController.navigationController popViewControllerAnimated:YES];
            
        } rightTitle:@"去认证" rightAction:^(MWAlerter *alerter) {
            //[self dismissViewControllerAnimated:YES completion:nil];
            UIViewController* vc = [GCMineModuleService getMyAuthViewController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
            
        } hideWhenTouchOutside:NO];
       // maker.superView = self.view;
        [MWAlerter alertMaker:maker];
        return;
    }
   
}


// 处理全部封禁
- (void)handlerActiveAllBan
{
    if (self.chatVm.userDetail.user.status == GCAccountStatusActiveAllBan) {
        MWToast.showMsg(@"该用户因违反平台规则已被封禁，请注意甄别信息真假&保护财产安全");
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [self.viewController.navigationController popViewControllerAnimated:YES];
        });
        
    }
    
}


@end
