//
//  GCChatPresenter+Cell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "GCChatPresenter+Cell.h"
#import <GCPublic/GCGiftAlertViewModel.h>
#import <GCPublic/GCCommonDatabase.h>
#import <GCPublic/GCGiftModel.h>
#import <GCPublic/GCGlobalJumpService.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCGift/QX9_GCOpenRedPacketView_MY7.h>
#import <GCGift/QX9_GCChatGiftView_MY7.h>
#import "GCChatPresenter+Browser.h"
#import "GCChatPresenter+Menu.h"
#import "GCChatPresenter+Message.h"
#import "GCChatPresenter+AttributeAction.h"
#import "GCChatPresenter+ChatBar.h"
#import "GCChatPresenter+AirDrop.h"
#import "QX9_GCRedPacket_MY7.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "QX9_GCWishH5View_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCApplicationProxy.h"
#import "wishProtoView.h"

@implementation GCChatPresenter (Cell)

#pragma mark - GCMessageTableViewCellDelegate

- (void)longpressAvatarImgViewOnMessageCell:(GCMessageTableViewCell *)cell {
    GCMessage *msg = cell.data;
    if (msg.conversationType == GCConversationTypeGroupChat && !msg.isSender) {
        [self.chatBar addAtMemberWithUser:msg.sender];
        return;
    }
}

/// cell 点击头像，跳转个人详情页
- (void)didSelectedAvatarImgViewOnMessageCell:(GCMessageTableViewCell *)cell {
    GCMessage *msg = cell.data;
    if (msg.conversationType == GCConversationTypeGroupChat && !msg.isSender) {
        [self showUserPopViewWithUser:msg.sender];
        return;
    }
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) {
        return ;
    }
    
    UIViewController *userVc = [GCMineModuleService getUserInfoViewController:msg.fromId withFromType:(msg.conversationType == GCConversationTypeChat)?GCUserDetailFromTypeSingleChat:GCUserDetailFromTypeGroupChat];
    [self.viewController.navigationController pushViewController:userVc animated:YES];
}

- (void)didSelectedCell:(GCMessageTableViewCell *)cell {
    [self endEditing];
    GCMessage *msg = cell.data;
    switch (msg.msgType) {
            
        case GCMessageType_wish:
        {
            NSInteger wish_tab = 1;
            //打开心愿单
            if (Global_F_Network_Status == NO) {
                MWToast.showMsg(@"当前网络异常，请检查网络后重试");
                return;
            }
            if (!MWCache.globalConfig.wishOpen) {
                MWToast.showMsg(@"心愿功能已下线");
                return;
            }
            GCWishMessageContent *ccc = msg.content;
            NSDictionary *dic = @{};
            if ([ccc.payload isKindOfClass:NSString.class]) {
                dic = [NSDictionary dictionaryWithJson:ccc.payload deleteSpecialChar:NO];
            }
            NSDictionary *ext = @{@"entranceType":@(2)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:self.chatVm.conversation.user.userId];
            NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getFullWebUrlWithType:GCWebUrlTypeWish uid:msg.fromId wish_id:[dic[@"wish_id"] intValue] wish_tab:[dic[@"wish_tab"] intValue]];
            UIViewController * wishVC = [GCModuleService getWkWebViewControllerWihtUrl:wishurl];
            if (wishurl.length && self.viewController) {
                [self.viewController.navigationController pushViewController:wishVC animated:YES];
            }
        }
            break;
            
        default:
            break;
    }
    
}

/// cell 点击消息气泡
- (void)didSelectedBoxViewOnMessageCell:(GCMessageTableViewCell *)cell {
    [self endEditing];
    GCMessage *msg = cell.data;
    switch (msg.msgType) {
            
        case GCMessageType_wish:
        {
            
//            Global_609 = response.data;
//            // 以下是新增的 三个字段
////            SendGuide   bool      `json:"sendGuide"`   // 是否需要进行心愿引导
////            AcceptGuide bool      `json:"acceptGuide"` // 是否需要接受引导
////            Wish        WishProto json:"wish" // 是个对象
////            type WishProto struct {
////                Text string json:text // 心愿声明
////                Show       bool  json:"show" // 是否需要查看规则
////            }
            NSDictionary *wishProto = Global_609[@"wish"];
            BOOL showWish = [wishProto[@"show"] boolValue];
            NSString *wishText = wishProto[@"text"];
//            self.wishText = wishProto[@"text"];;
            if (showWish) {
                // 确保 wish 是可变字典
                if (![Global_609[@"wish"] isKindOfClass:[NSMutableDictionary class]]) {
                    Global_609[@"wish"] = [NSMutableDictionary dictionaryWithDictionary:Global_609[@"wish"]];
                }
                NSMutableDictionary *wishDict = Global_609[@"wish"];
                
                if (self.wishView.superview) {
                    wishDict[@"show"] = @(NO);
                    return;
                }
                UIWindow *window = [UIApplication sharedApplication].delegate.window;
                if (!window) { wishDict[@"show"] = @(NO); return; }
                if (wishText.length<=0) {
                    wishDict[@"show"] = @(NO);
                    return;
                }
                wishProtoView *view = [[wishProtoView alloc] initWithText:wishText ?: @""
                                                           confirmHandler:^{
                    // 确保 wish 是可变字典
                    if (![Global_609[@"wish"] isKindOfClass:[NSMutableDictionary class]]) {
                        Global_609[@"wish"] = [NSMutableDictionary dictionaryWithDictionary:Global_609[@"wish"]];
                    }
                    NSMutableDictionary *wishDict = Global_609[@"wish"];
                    wishDict[@"show"] = @(NO);
                    // 这里可以按需求上报已查看状态
                    [[[[[self.api makeParameters:@{}] makeReqOp:(GCReqOp_wish_WishConfirmProto)] makeSuccessHandler:^(MWResponseModel *response) {
                        
                    }] makeFailureHandler:^(MWResponseModel *response) {
                        
                        
                    }] SOCKET];
                    
                }];
                self.wishView = view;
                [view showInView:window];
                return;
            }

            GCWishMessageContent *ccc = msg.content;
            NSDictionary *dic = @{};
            if ([ccc.payload isKindOfClass:NSString.class]) {
                dic = [NSDictionary dictionaryWithJson:ccc.payload deleteSpecialChar:NO];

                if ([dic[@"status"] intValue] == 2) {
                    
                    NSDictionary *ext = @{@"entranceType":@(1),@"wishId":@([dic[@"wish_id"] intValue]),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
                    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_accept rtcExt:ext targetId:cell.data.sender.userId];
                    
                    
                    [[[[[self.api makeParameters:@{@"wishId":@([dic[@"wish_id"] intValue])}] makeReqOp:(GCReqOp_shiwu_yuanyi)] makeCompletionHandler:^(MWResponseModel *response) {
                        
                        if (response.code == GCResponseCodeFailedLackCoin ||
                            response.code == GCResponseCodeFailedLackCoinTotal) {

                            [MWAlerter alertBalanceNotEnoughWithFrontPage:@"心愿单" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
                            return;
                        }
                        
                        if (response.isSuccess) {
                            GCWishMessageContent *ccc = cell.data.content;
                            NSMutableDictionary *dic = [NSMutableDictionary dictionary];
                            if ([ccc.payload isKindOfClass:NSString.class]) {
                                dic = [NSMutableDictionary dictionaryWithDictionary:[NSDictionary dictionaryWithJson:ccc.payload deleteSpecialChar:NO]];
                            }
                            dic[@"button"] = response.data[@"button"];
                            dic[@"status"] = response.data[@"status"];
                            //在把dic转成字符串
                            NSError *error;
                            NSData *jsonData = [NSJSONSerialization dataWithJSONObject:dic options:0 error:&error];
                            NSString *jsonString = [[NSString alloc] initWithData:jsonData encoding:NSUTF8StringEncoding];
                            NSLog(@"%@", jsonString);
                            ccc.payload = jsonString;
                            [GCDatabase updateMessage:cell.data property:@"content"];
                            MWToast.showMsg(response.msg);
                        }else{
                            MWToast.showMsg(response.msg);
                        }
                        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_MessagereloadTableView object:cell.data];
                        });
                        
                    }] makeFailureHandler:^(MWResponseModel *response) {
                        MWToast.showMsg(response.msg);
                    }] SOCKET];
                    return;
                }
            }
            
            NSInteger wish_tab = 1;
            //打开心愿单
            if (Global_F_Network_Status == NO) {
                MWToast.showMsg(@"当前网络异常，请检查网络后重试");
                return;
            }
            if (!MWCache.globalConfig.wishOpen) {
                MWToast.showMsg(@"心愿功能已下线");
                return;
            }
            NSDictionary *ext = @{@"entranceType":@(2)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:self.chatVm.conversation.user.userId];
            NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getFullWebUrlWithType:GCWebUrlTypeWish uid:msg.fromId wish_id:[dic[@"wish_id"] intValue] wish_tab:[dic[@"wish_tab"] intValue]];
            UIViewController * wishVC = [GCModuleService getWkWebViewControllerWihtUrl:wishurl];
            if (wishurl.length && self.viewController) {
                [self.viewController.navigationController pushViewController:wishVC animated:YES];
            }
        }
            break;
        case GCMessageType_levelup:
        {
            GCWishMessageContent *ccc = cell.data.content;

            if ([ccc.payload isKindOfClass:NSString.class]) {
                NSDictionary *dic = [NSDictionary dictionaryWithJson:ccc.payload deleteSpecialChar:NO];
                
                NSDictionary *ext = @{@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@([dic[@"pos"] intValue])};
                [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_card_level_click rtcExt:ext targetId:0];
                
                if ([dic[@"guide"] boolValue]){
                    NSInteger wish_tab = 1;
                    //打开心愿单
                    if (Global_F_Network_Status == NO) {
                        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
                        return;
                    }
                    if (!MWCache.globalConfig.wishOpen) {
                        MWToast.showMsg(@"心愿功能已下线");
                        return;
                    }
                    NSDictionary *ext = @{@"entranceType":@(2)};
                    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:self.chatVm.conversation.user.userId];
                    NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getFullWebUrlWithType:GCWebUrlTypeWish uid:msg.fromId wish_tab:wish_tab pos:[dic[@"pos"] intValue]];
                    UIViewController * wishVC = [GCModuleService getWkWebViewControllerWihtUrl:wishurl];
                    if (wishurl.length && self.viewController) {
                        
                        NSDictionary *ext = @{@"entranceType":@([dic[@"pos"] intValue]),@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
                        [QX9_GCDataUtils_MY7 reportEvent:UEvent_wish_guide_trigger rtcExt:ext targetId:0];
                        
                        
                        [self.viewController.navigationController pushViewController:wishVC animated:YES];
                    }
                }
            }
        }
            break;
        case GCMessageType_Image_fen:
            NSLog(@"阅后即焚");
            [self browsefen:msg cell:cell];
            break;
            // 浏览图片/视频
        case GCMessageType_Image:
        case GCMessageType_Video: {
            // 判断审核状态
            switch (msg.reviewStatus) {
                    // 审核中、审核不通过，不能响应点击事件
                case GCMessageReviewStatusReviewing:
                case GCMessageReviewStatusDisapproved:
                    break;
                    // 审核通过或不需要审核
                default: {
                    [self browse:msg cell:cell];
                }
                    break;
            }
        }
            break;
            
            // 播放语音
        case GCMessageType_Voice:{
            switch (msg.reviewStatus) {
                    // 审核中、审核不通过，不能响应点击事件
                case GCMessageReviewStatusReviewing:
                case GCMessageReviewStatusDisapproved:
                    break;
                    // 审核通过或不需要审核
                default: {
                    [self playMessageVoice:msg];
                }
                    break;
            }
        }
            break;
            
            // 红包
        case GCMessageType_Redpacket:
            [self clickRedPacket:msg];
            break;
            
            // 点击家族邀请
        case GCMessageType_FamilyInvite:
            [self selectedFamilyInviteMessage:msg];
            break;
            
            // 点击语聊房邀请
        case GCMessageType_InviteFriendJoinRoom:
        case GCMessageType_InviteFriendJoinPlayRoom:
            [self selectedAudioRoomInviteMessage:msg];
            break;
            
            // 点击赠送贵族
        case GCMessageType_PresentNobel:
            [self selectedPresentNobelMessage:msg];
            break;
            
            // 点击动态转私信
        case GCMessageType_Moment:
            [self selectedMomentMessage:msg];
            break;
            
            // 点击空投消息
        case GCMessageType_AirDrop:
            [self selectedAirDropMessage:msg];
            break;
            
            // 点击音视频通话邀请
        case GCMessageType_RtcInvite:
            [self selectedRtcInviteMessage:msg];
            break;
        
        case GCMessageType_Assistant:
            [self selectedAssistant:msg];
            break;
        default:
            break;
    }
}

/// cell 长按消息气泡
- (void)messageCell:(GCMessageTableViewCell *)cell longPressGestureActionOnBoxView:(UILongPressGestureRecognizer *)longPressGesture {
    if (longPressGesture.state == UIGestureRecognizerStateBegan) {
        [self alertItems:cell.data anchorView:longPressGesture.view];
    }
}

/// cell 点击发送失败按钮，重新发送消息
- (void)resendMsgOnMessageCell:(GCMessageTableViewCell *)cell {
    [self resendMessage:cell.data progress:nil];
}

/// cell 富文本点击
- (void)messageCell:(GCMessageTableViewCell *)cell tapActionAtServiceTipsModel:(GCServiceTipMessageModel *)model {
    GCLog(@"tap attribute model = %@",model.yy_modelToJSONString);
    GCWishMessageContent *ccc = cell.data.content;
    NSDictionary *dic = @{};
    if ([ccc.payload isKindOfClass:NSString.class]) {
        dic = [NSDictionary dictionaryWithJson:ccc.payload deleteSpecialChar:NO];
    }else if ([ccc.payload isKindOfClass:NSDictionary.class]) {
        dic = (NSDictionary *)ccc.payload;
    }
    model.wish_id = [dic[@"wish_id"] intValue];
    model.wish_tab = [dic[@"wish_tab"] intValue];
    [self attributeActionWithModel:model message:cell.data];
}


#pragma mark - 点击群聊头像

- (void)showUserPopViewWithUser:(GCUserModel *)user {
    [self endEditing];
    
    GCFamilyModel *family = self.chatVm.conversation.family;
    user.family = family;
    __block GCFamilyMemberModel *member = [GCFamilyMemberModel new];
    member.info = user;

    WeakSelf(self);
    __weak typeof(member) weakMember = member;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSArray *array = [response.data valueForKey:@"members"];
            for (NSDictionary *dic in array) {
                GCFamilyMemberModel *memberME = [GCFamilyMemberModel yy_modelWithJSON:dic];
                if (memberME.info.userId == MWCache.user.userId) {
                    family.role = memberME.role;
                }
            }
            
            for (NSDictionary *dic in array) {///先取自己的再刷新
                GCFamilyMemberModel *memberTarget = [GCFamilyMemberModel yy_modelWithJSON:dic];
                if (weakMember.info.userId == memberTarget.info.userId) {
                    member = memberTarget;
                }
            }
        } else {
            MWToast.showMsg(response.msg);
        }
        QX9_GCFamilyUserInfoPopViewController_MY7 *userVc = QX9_GCFamilyUserInfoPopViewController_MY7.new;
        userVc.family = family;
        userVc.member = member;
        userVc.delegate = weakself;
        float height = 320+36+34+SafeArea_H;
        
        userVc.user = user;
        if (!((family.role > GCFamilyMemberRoleTypeNormal && family.role > member.role) || (family.role == GCFamilyMemberRoleTypeLeader || (family.role == GCFamilyMemberRoleTypeDeputyLeader && member.role != GCFamilyMemberRoleTypeLeader)))) {
            height -= 34;
        }
        if (user.privacy.hideWealth && user.noble.nobleId <= 0 && user.userId != MWCache.user.userId) {
            height -= (44+12);
        }
        if (family.familyId <= 0 ) {
            height -= 64;
        }
        
        int line = [GCUserInfoPopView userBaseInfoLineWithUser:user];
        if (line < 1) {
            height -= 26;
        }
        
        userVc.popViewH = height;
        MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:userVc cornerRadius:24 height:height toParentVc:weakself.viewController];
        maker.alerterId = GCAlerterId_RoomUser;
        [MWAlerter alertMaker:maker];

    }] getGroupMemberWithFamilyId:family.familyId memberIds:@[@(member.info.userId),@(MWCache.user.userId)]];
}

#pragma mark -  GCFamilyUserInfoPopDelegate 
- (void)chatUserInfo:(QX9_GCFamilyUserInfoPopViewController_MY7 *)infoView didClickFamily:(int64_t)familyId {
    UIViewController *vc = [GCIMModuleService getChatRoomDetaillViewControllerWithRoomId:familyId];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

- (void)chatUserInfo:(QX9_GCFamilyUserInfoPopViewController_MY7 *)infoView didClickGoUserDetail:(int64_t)userId {
    UIViewController *userVc = [GCMineModuleService getUserInfoViewController:userId withFromType:(self.chatVm.conversation.type == GCConversationTypeChat)?GCUserDetailFromTypeSingleChat:GCUserDetailFromTypeGroupChat];
    [self.viewController.navigationController pushViewController:userVc animated:YES];
}

- (void)chatUserInfo:(QX9_GCFamilyUserInfoPopViewController_MY7 *)infoView didClickFunctionType:(GCUserInfoFuncType)funcType {
    switch (funcType) {
            // @TA
        case GCUserInfoFuncType_At:
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            [self.chatBar addAtMemberWithUser:infoView.user];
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
            if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
            }

            UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithUser:infoView.user];
            [self.viewController.navigationController pushViewController:chatVc animated:YES];
        }
            break;
            
            // 送礼
        case GCUserInfoFuncType_SendGift: {
            if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
            }
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];

            [QX9_GCChatGiftView_MY7 showWithReciverId:infoView.userId conversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type roomId:0 familyMembers:self.chatVm.conversation.family.members inView:self.viewController.view];
        }            break;
        case GCUserInfoFuncType_Mute:
        case GCUserInfoFuncType_unMute: {
            GCFamilyMemberMuteType muteType = infoView.member.muteStatus;
            __weak typeof(self) weakSelf = self;
//            __weak typeof(view) weakview = view;
            if (muteType != GCFamilyMemberMuteTypeMute) {
                NSString *stringMsg = [NSString stringWithFormat:@"你将对用户%@进行1小时的聊天室禁言操作。你确定要这么做吗？",infoView.user.disPlayName];
                
                [MWAlerter alertTitle:@"确定禁言对方吗？" msg:stringMsg leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                    [weakSelf requestMuteUser:infoView.user userMuteStatus:muteType];
                } hideWhenTouchOutside:NO];
            } else {
                [self requestMuteUser:infoView.user userMuteStatus:muteType];
            }
        }
            break;
        case GCUserInfoFuncType_KickoutFamily:{
            WeakSelf(self);
            [MWAlerter alertTitle:@"确定踢对方出家族吗？" msg:[NSString stringWithFormat:@"你将将用户%@踢出家族。你确定要这么做吗？", infoView.user.disPlayName] leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
                    
            } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                [[[weakself.api makeSuccessHandler:^(MWResponseModel *response) {
                    [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
                    [GCApi createAndSendLocalNormalSystemMessageWithText:[NSString stringWithFormat:@"%@已被踢出家族",infoView.user.disPlayName] conversationId:weakself.chatVm.conversation.conversationId conversationType:weakself.chatVm.conversation.type];
                }] makeFailureHandler:^(MWResponseModel *response) {
                    if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                        
                        if (MWCache.user.family.familyId == weakself.chatVm.conversation.conversationId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                            [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                                
                            }];
                        } else {
                            MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                        }
                    } else {
                        MWToast.showMsg(response.msg);
                    }

                }] kickOutMemberWithFamilyId:weakself.chatVm.conversation.conversationId userId:infoView.userId];
            } hideWhenTouchOutside:NO];
        }
            break;

            
        default:
            break;
    }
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

- (void)requestMuteUser:(GCUserModel *)user userMuteStatus:(GCFamilyMemberMuteType)status {
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [MWAlerter hideAlerterId:GCAlerterId_RoomUser];
            NSString *tip = @"";
            if (status != GCFamilyMemberMuteTypeMute) {
                tip = [NSString stringWithFormat:@"%@已被禁言",user.disPlayName];
            } else {
                tip = [NSString stringWithFormat:@"%@已被解除禁言",user.disPlayName];
            }
            if (tip) {
                [GCApi createAndSendLocalNormalSystemMessageWithText:tip conversationId:weakself.chatVm.conversation.conversationId conversationType:weakself.chatVm.conversation.type];
            }

        }else {
            if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                
                if (MWCache.user.family.familyId == weakself.chatVm.conversation.conversationId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                        
                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }
        }
    }] muteMemberWithFamilyId:self.chatVm.conversation.conversationId userId:user.userId status:status == GCFamilyMemberMuteTypeMute ? GCFamilyMemberMuteTypeNormal : GCFamilyMemberMuteTypeMute];
}


#pragma mark - 播放音频
- (void)playMessageVoice:(GCMessage *)msg {
#warning !!!!! add cond 电话
    //需要结束播放 -- 进后台、页面跳转、点击录制音视频、音视频通话、、撤回、删除
//    if ([GCRtcModuleService tipRtcIfHasCall:YES]) {
//        return;
//    }
    //状态判断 ，下载中 ？
    
    //    [GCModuleService redirectAudioRouteWithSpeaker:YES temporary:NO];//

    if (self.chatVm.playVoiceMsg && self.chatVm.playVoiceMsg.msgId == msg.msgId) {
        self.chatVm.playVoiceMsg = nil;
        [MWAudioPlayer stop];
        return;
    }
    if (msg.msgType != GCMessageType_Voice) {
        return;
    }
    self.chatVm.playVoiceMsg = [GCChatVoicePlayModel modelWithMsg:msg];
    if (!msg.isBrowsed) {
        msg.isBrowsed = YES;
        [GCDatabase updateMessage:msg property:@"isBrowsed"];
    }
    
    GCVoiceMessageContent *content = msg.content;
    // 本地有文件直接播放本地的，没有再从远端下载
    BOOL exist = [NSFileManager.defaultManager fileExistsAtPath:content.localUrl ?: @""];
    MWAudioItem *item = [MWAudioItem itemWithUrl:exist ? content.localUrl : content.remoteUrl duration:(int)content.duration];
    item.userInfo = self.chatVm.playVoiceMsg;
    WeakSelf(self);
    [MWAudioPlayer playAudioItem:item progressTimeInterval:500 progress:^(MWAudioItem *selectedItem, float progress, int64_t currentTime, int64_t remainingTime) {
        if (selectedItem.userInfo == weakself.chatVm.playVoiceMsg) {
            weakself.chatVm.playVoiceMsg.leftTime = remainingTime;
        }
//            NSLog(@"-------------------------- 播放进度：%f  已播放：%lld, 剩余：%lld --------------------------", progress, currentTime, remainingTime);
    } completion:^(NSError *error) {
        GCLog(@"error = %@",error);
        if (error) {
            weakself.chatVm.playVoiceMsg = nil;
        } else {
            GCMessage *msgContinue = [GCDatabase getVoiceMessageToContinuePlayWithMsg:weakself.chatVm.playVoiceMsg.playingVoiceMsg];
            weakself.chatVm.playVoiceMsg = nil;
            [weakself playMessageVoice:msgContinue];
        }
    }];
    [self.KVOController observe:item keyPath:@"status" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, MWAudioItem * _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        MWLog(@"-------------------------- 状态变化：%@ status:%lu --------------------------", item, object.status);
//        weakself.chatVm.playVoiceMsg.playStatus = object.status;

        if ([object.userInfo isEqual:weakself.chatVm.playVoiceMsg]) {
            if (object.status == MWPlayerStatusLoading || object.status == MWPlayerStatusPlaying) {
                weakself.chatVm.playVoiceMsg.playStatus = object.status;
            } else {
                weakself.chatVm.playVoiceMsg = nil;
            }
            if (object.status == MWPlayerStatusBlock) {
                GCMessage *msg = weakself.chatVm.playVoiceMsg.playingVoiceMsg;
                msg.reviewStatus = GCMessageReviewStatusDisapproved;
                [GCDatabase updateMessage:msg property:MWProperty(msg, reviewStatus)];
                weakself.chatVm.playVoiceMsg = nil;
            }
        }
    }];
}


#pragma mark - 点击红包
- (void)clickRedPacket:(GCMessage *)msg {
    GCRedPacketMessageContent *content = msg.content;
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    } else {
    }

    WeakSelf(self);
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            ///如果是终态，红包数据存入消息body
            GCRedPacketInfo *packetInfo = response.data;
            if (packetInfo.receivedCoinNum > 0) {
                packetInfo.redPacket.status = GCRedPacketStatus_Recived;
            }
            if (content.status != packetInfo.redPacket.status) {
                content.status = packetInfo.redPacket.status;
                content.reciveCoin = packetInfo.receivedCoinNum;
                MWDS_Sync(content, status.reciveCoin);
                [GCDatabase updateMessage:msg property:@"content"];
            }
            [QX9_GCOpenRedPacketView_MY7 showWithRedPacket:packetInfo
                                            inView:weakself.viewController.view
                                    actionComplete:^(QX9_GCOpenRedPacketView_MY7 * _Nonnull view, GCOpenRedPacketViewActionType actionType) {
                [weakself openRedPacketMessage:msg openView:view packetInfo:packetInfo];
            } closeHandle:nil];
        }
    }] makeDataClass:GCRedPacketInfo.class] getRedPacketReceiveInfoWithId:content.rId];
    
}

- (void)openRedPacketMessage:(GCMessage*)msg openView:(QX9_GCOpenRedPacketView_MY7 *)view packetInfo:(GCRedPacketInfo *)packetInfo {
   
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    } else {
    }

    GCRedPacketMessageContent *content = msg.content;
    WeakSelf(self);
    __weak typeof(view) weakview = view;
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        GCLog(@"resp = %@",response.yy_modelToJSONObject);
        if (response.isSuccess) {
            
            GCReciveRedPacketInfo *packetIn = response.data;
            if (packetIn.receivedCoinNum > 0) {
                packetIn.info.redPacket.status = GCRedPacketStatus_Recived;
            }

            if (content.status != packetIn.info.redPacket.status) {
                content.status = packetIn.info.redPacket.status;
                content.reciveCoin = packetIn.receivedCoinNum;
                if (packetInfo.receivedCoinNum > 0) content.status = GCRedPacketStatus_Recived;
                MWDS_Sync(content, status.reciveCoin);
                [GCDatabase updateMessage:msg property:@"content"];
//                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageChange object:msg];
            }
            weakview.viewType = [QX9_GCOpenRedPacketView_MY7 viewTypeWithRedPacketStatus:content.status redPacketType:packetIn.info.redPacket.type sendId:packetIn.info.redPacket.sender.userId reciveCoin:packetIn.receivedCoinNum];
            weakview.goldNum = packetIn.receivedCoinNum;
            weakview.packetInfo = packetIn.info;
            if (msg.conversationType == GCConversationTypeChat) {
                [weakself sendRedPacketSystemWithSenderId:packetIn.info.redPacket.sender.userId senderName:packetIn.info.redPacket.sender.disPlayName coin:packetIn.receivedCoinNum];
            }
        } else {
            //领完、过期等处理
        }
    }] makeDataClass:GCReciveRedPacketInfo.class] reciveRedPacketWithId:packetInfo.redPacket.rId];
}


#pragma mark - 点击礼物
- (void)didSelectedGiftOnMessageCell:(GCMessageTableViewCell *)cell isShowGiftView:(BOOL)isShow {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    GCMessage *msg = cell.data;
    GCGiftMessageContent *content = msg.content;

    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    }

    if (isShow) {
        if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
            int64_t reciveId = content.userId;
            if (msg.fromId == MWCache.user.userId) {
                reciveId = content.userId;
            } else if (content.userId == MWCache.user.userId) {
                reciveId = msg.fromId;
            } else {
                reciveId = 0;
            }
            [QX9_GCChatGiftView_MY7 showWithReciverId:reciveId conversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type roomId:0 familyMembers:self.chatVm.conversation.family.members inView:self.viewController.view];
            
        }
        return;
    }
    
    NSString *action;
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        action = GCTrack_qxapp_GroupMessageDetail_module_show;
    } else if (self.chatVm.conversation.type == GCConversationTypeChat) {
        action = GCTrack_qxapp_MessageDetail_module_show;
    }
    if (action) {
    }

    GCGiftModel *msgGift = [GCGiftModel yy_modelWithJSON:content.gift];
    GCGiftModel *realGift =  msgGift.type == GCGiftTypeBindBox ? msgGift.realGift : msgGift;
    realGift = [GCCommonDatabase getGiftWithGid:realGift.gId];


    GCGiftAlertViewModel *alertModel = [GCGiftAlertViewModel new];
    alertModel.iconUrl = realGift.staticSrc;
    alertModel.giftName = realGift.name;
    alertModel.uintCoinCount = realGift.coin;
    alertModel.count = content.num;
    alertModel.intimacyProportion = realGift.intimacyProportion;
    alertModel.isBlind = msgGift.type == GCGiftTypeBindBox;
    if (msgGift.type == GCGiftTypeBindBox) {
        alertModel.blindCoin = msgGift.coin;
    }
    if (msg.fromId == MWCache.user.userId) {
        alertModel.sendType = GCGiftAlertViewSendType_Continue;
    } else {
        alertModel.sendType = content.userId == MWCache.user.userId ? GCGiftAlertViewSendType_Return : GCGiftAlertViewSendType_Normal;
    }
    MWAlerter *alert = [MWAlerter alertGiftViewWithViewModel:alertModel];
    __weak typeof(alert) weakAlert = alert;
    __weak typeof(alertModel) weakModel = alertModel;
    WeakSelf(self);
    alertModel.didClickEnsureHandler = ^{
        if (weakModel.sendType == GCGiftAlertViewSendType_Continue) {
            NSString *strAction = weakself.chatVm.conversation.type == GCConversationTypeGroupChat ? GCTrack_qxapp_GroupMessageDetail_button_click : GCTrack_qxapp_MessageDetail_button_click;
        }
        if (weakself.chatVm.conversation.conversationId == MWCache.user.family.familyId &&  MWCache.user.family.muteStatus == GCFamilyMemberMuteTypeMute && MWCache.user.family.rmMuteTime > ServerTimestamp) {
            MWToast.showMsg(@"你已被禁言，暂不可送礼");
            return;
        }
        if (weakself.chatVm.conversation.type == GCConversationTypeGroupChat && weakself.chatVm.conversation.family.muteStatus == GCFamilyMemberMuteTypeMute && weakself.chatVm.conversation.family.rmMuteTime > ServerTimestamp) {
            MWToast.showMsg(@"你已被禁言，暂不可发言");
            return;
        }

        
        int64_t reciveId = content.userId > 0 ? content.userId : (weakself.chatVm.conversation.type == GCConversationTypeChat ? weakself.chatVm.conversation.user.userId : 0);
        if (weakModel.sendType == GCGiftAlertViewSendType_Return) {
            reciveId = msg.fromId;
        }
        GCGiftSendReqModel *reqModel = [GCGiftSendReqModel modelWithGift:msgGift
                                                                   count:(int32_t)weakModel.count
                                                          conversationId:weakself.chatVm.conversation.conversationId
                                                        conversationType:weakself.chatVm.conversation.type
                                                                 userIds:@[@(reciveId)]];
        if (weakModel.sendType != GCGiftAlertViewSendType_Continue && reqModel.bagType == GCGiftBagTypeMyBag) {
            //不是继续赠送 且是背包礼物 ，取当前数据库内礼物bagtype
            GCGiftModel *gDB = [GCCommonDatabase getGiftWithGid:msgGift.gId];
            reqModel.bagType = gDB.bagType;
        }
        
        [[[[GCApi new] makeSuccessHandler:^(MWResponseModel *response) {
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_StartSendGiftCombo object:reqModel];
        }] makeFailureHandler:^(MWResponseModel *response) {
            switch (response.code) {
                case GCResponseCodeFailedSendMsg_FamilyFreed : {
                    if (weakself.chatVm.conversation.family.familyId != MWCache.user.family.familyId) {
                        if (weakself.chatVm.conversation.family.role == GCFamilyMemberRoleTypeLeader) {
                            [GCReportModuleService requestFamilyFreedStatus:weakself.chatVm.conversation.family.account familyId:weakself.chatVm.conversation.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                                
                            }];
                        } else {
                            MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                        }
                        return;
                    }
                }
                    break;

                default:
                    MWToast.showMsg(response.msg);
                    break;
            }
        }] sendGiftWithReqModel:reqModel];

        [weakAlert hide];
    };
    alertModel.closeClickHanlder = ^{
        [weakAlert hide];
    };
}


#pragma mark - 点击问答 -回答
- (void)messageCell:(GCMessageTableViewCell *)cell didSelectedQuestionAnswerIndex:(int32_t)index {
    GCMessage *msg = cell.data;
    [self sendQAAnswerMessage:msg answerIndex:index];
}


#pragma mark - 点击音视频消息
- (void)didSelectedRtcOnMessageCell:(GCMessageTableViewCell *)cell {
    
    if (self.chatVm.conversation.type != GCConversationTypeChat) return;
    if (MWCache.user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }
    GCRtcMessageContent *content = cell.data.content;
    WeakSelf(self);
    GCCallType callType = content.callType;
    // 视频推荐类型，需要改成普通视频类型（计费统一）
    if (callType == GCCallTypeVideoRecommend) {
        callType = GCCallTypeVideo;
    }
    [GCRtcModuleService startCallWithType:callType remoteUserId:self.chatVm.conversation.conversationId entrance:(GCRtcEntranceCell) rtcInfo:nil completion:^(MWResponseModel *response) {
        switch (response.code) {
            case GCResponseCodeOperationSendGift:
                // 送礼物
                [weakself giftActionOnChatBar:weakself.chatBar];
                break;
            case GCResponseCodeOperationTextChat:
                // 文字聊
                weakself.chatBar.chatBarStatus = GCChatBarStatusKeyboard;
                break;
            default:
                break;
        }
    }];
}


- (void)didSelectedRtcOnMessageCell:(GCMessageTableViewCell *)cell withCallType:(GCCallType)callType
{
    if (self.chatVm.conversation.type != GCConversationTypeChat) return;
    if (MWCache.user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }
    WeakSelf(self);
    [GCRtcModuleService startCallWithType:callType remoteUserId:self.chatVm.conversation.conversationId entrance:(GCRtcEntranceCell) rtcInfo:nil completion:^(MWResponseModel *response) {
        switch (response.code) {
            case GCResponseCodeOperationSendGift:
                // 送礼物
                [weakself giftActionOnChatBar:weakself.chatBar];
                break;
            case GCResponseCodeOperationTextChat:
                // 文字聊
                weakself.chatBar.chatBarStatus = GCChatBarStatusKeyboard;
                break;
            default:
                break;
        }
    }];
}

#pragma mark - 轮询显示红包消息
- (void)addCircleOpenRedPackets:(NSArray *)redPackets {
    if (redPackets) {
        [self.chatVm.redPacketArray addObjectsFromArray:redPackets];
    }
    if (self.chatVm.circleRedPacket) {
        return;
    }
    if (self.chatVm.redPacketArray.count) {
        self.chatVm.circleRedPacket = YES;
        WeakSelf(self);
        QX9_GCRedPacket_MY7 *packet = self.chatVm.redPacketArray[0];
        [self.chatVm.redPacketArray removeObjectAtIndex:0];
        [self showRedPacket:packet complete:^(BOOL success) {
            weakself.chatVm.circleRedPacket = NO;
            [weakself addCircleOpenRedPackets:nil];
        }];
    }

}

- (void)showRedPacket:(QX9_GCRedPacket_MY7 *)redPacket complete:(void (^)(BOOL success))compelte {
    WeakSelf(self);
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            ///如果是终态，红包数据存入消息body
            GCRedPacketInfo *packetInfo = response.data;
            if (packetInfo.receivedCoinNum > 0) {
                packetInfo.redPacket.status = GCRedPacketStatus_Recived;
            }
            
            [QX9_GCOpenRedPacketView_MY7 showWithRedPacket:packetInfo
                                            inView:weakself.viewController.view
                                    actionComplete:^(QX9_GCOpenRedPacketView_MY7 * _Nonnull view, GCOpenRedPacketViewActionType actionType) {
                [weakself openRedPacketMessage:nil openView:view packetInfo:packetInfo complete:compelte];
            } closeHandle:^{
                if (compelte) {
                    compelte(NO);
                }
            }];
        }
    }] makeDataClass:GCRedPacketInfo.class] getRedPacketReceiveInfoWithId:redPacket.rId];

}


- (void)openRedPacketMessage:(GCMessage*)msg openView:(QX9_GCOpenRedPacketView_MY7 *)view packetInfo:(GCRedPacketInfo *)packetInfo complete:(void (^)(BOOL success))compelte {
  
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    } else {
    }

    WeakSelf(self);
    __weak typeof(view) weakview = view;
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        GCLog(@"resp = %@",response.yy_modelToJSONObject);
        if (response.isSuccess) {
            
            GCReciveRedPacketInfo *packetIn = response.data;
            if (packetIn.receivedCoinNum > 0) {
                packetIn.info.redPacket.status = GCRedPacketStatus_Recived;
            }
            
            weakview.viewType = [QX9_GCOpenRedPacketView_MY7 viewTypeWithRedPacketStatus:packetIn.info.redPacket.status redPacketType:packetIn.info.redPacket.type sendId:packetIn.info.redPacket.sender.userId reciveCoin:packetIn.receivedCoinNum];
            weakview.goldNum = packetIn.receivedCoinNum;
            weakview.packetInfo = packetIn.info;

            dispatch_async(dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0), ^{
                GCMessage *dbMsg =  [GCDatabase getRedPacketMsgWithID:packetIn.info.redPacket.rId conversationId:weakself.chatVm.conversation.conversationId conversationType:weakself.chatVm.conversation.type].data;
                if (dbMsg) {
                    GCRedPacketMessageContent *dbContent = dbMsg.content;
                    dbContent.status = packetIn.info.redPacket.status;
                    MWDS_Sync(dbContent, status);
                    [GCDatabase updateMessage:dbMsg property:@"content"];

//                    MWSafePerformOnMainThead(^{
//                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedMessageChange object:dbMsg];
//                    });
                }
            });
        } else {
            //领完、过期等处理
            if (compelte) {
                compelte(NO);
            }
        }
    }] makeDataClass:GCReciveRedPacketInfo.class] reciveRedPacketWithId:packetInfo.redPacket.rId];
}


#pragma mark - 点击家族邀请
- (void)selectedFamilyInviteMessage:(GCMessage *)msg {
    GCFamilyInviteMessageContent *content = msg.content;
    if (content.isDissolved) {
        MWToast.showMsg(@"家族已解散");
        return;
    }
    // 发送方点击，判断家族是否解散，没有解散直接跳转家族详情
    if (msg.isSender) {
        [[self.api makeCompletionHandler:^(MWResponseModel *response) {
            if (response.code == GCResponseCodeFailed_FamilyDiss) {
                content.isDissolved = YES;
                [GCDatabase updateMessage:msg property:MWProperty(msg, content)];
                MWToast.showMsg(@"家族已解散");
                return;
            } else {
                [self.viewController.navigationController pushViewController:[GCIMModuleService getFamilyDetailViewControllerWithFamilyId:content.familyId] animated:YES];
            }
        }] getFamilyInfoWithFamilyId:content.familyId];
        return;
    }
    WeakSelf(self);
    // 接收方点击，需要判断条件
    [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        switch (response.code) {
                // 判断状态
            case GCResponseCodeSuccess: {
                GCFamilyApplyStatus status = (GCFamilyApplyStatus)[response.data[@"status"] intValue];
                switch (status) {
                        // 成功加入，跳转聊天页面
                    case GCFamilyApplyStatusAccept: {
                        [weakself.viewController.navigationController pushViewController:[GCIMModuleService getChatViewControllerWithConversationId:content.familyId type:(GCConversationTypeGroupChat)] animated:YES];
                        break;
                    }
                    case GCFamilyApplyStatusRefuse: {
                        MWToast.showMsg(@"你当前魅力值或土豪值等级不够哦");
                    }
                        break;
                        // 审核中
                    default:
                        MWToast.showMsg(@"申请已提交");
                        break;
                }
            }
                break;
                // 已解散
            case GCResponseCodeFailed_FamilyDiss:
                content.isDissolved = YES;
                [GCDatabase updateMessage:msg property:MWProperty(msg, content)];
                MWToast.showMsg(@"家族已不存在了哦");
                break;
                // 已冻结
            case GCResponseCodeFailedSendMsg_FamilyFreed:
                MWToast.showMsg(@"该家族已冻结");
                break;
                // 已经加入家族，直接跳转家族聊天页面
            case GCResponseCodeFailed_FamilyAlreadyJoined:
                [weakself.viewController.navigationController pushViewController:[GCIMModuleService getChatViewControllerWithConversationId:content.familyId type:(GCConversationTypeGroupChat)] animated:YES];
                break;
            default:
                MWToast.showMsg(response.msg);
                break;
        }
    }] makeHudOption:(MWProgressHudOptionOnlyHud)] applyJoinFamilyWithFamilyId:content.familyId reason:nil];
}


#pragma mark - 点击语聊房邀请消息
- (void)selectedAudioRoomInviteMessage:(GCMessage *)msg {
    GCAudioRoomInviteMessageContent *content = msg.content;
    switch (msg.conversationType) {
        case GCConversationTypeChat:
            MWCache.roomFrontSource = @"私聊站内分享";
            break;
        case GCConversationTypeGroupChat:
            MWCache.roomFrontSource = @"群聊站内分享";
            break;
        default:
            break;
    }
    if (content.mode == GCRoomModeFamily) {
        [GCRoomModuleService enterAudioRoom:content.roomId mode:content.mode completion:nil];
        return;
    }
    ///娱乐房分享先获取token
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            NSString *token = [response.data valueForKey:@"token"];
            [GCRoomModuleService enterAudioRoom:content.roomId mode:content.mode param:token.length ? @{@"token":token}:nil completion:nil];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] getAudioRoomJoinTokenWithRoomID:content.roomId];
    
}


#pragma mark - 点击赠送贵族消息
- (void)selectedPresentNobelMessage:(GCMessage *)msg {
    GCPresentNobelMessageContent *content = msg.content;
    [self.viewController.navigationController pushViewController:[GCMineModuleService getNobleViewControllerWithNobleId:content.nobleId isSendMode:NO targetUserId:0] animated:YES];
}


#pragma mark - 点击动态转私信消息
- (void)selectedMomentMessage:(GCMessage *)msg {
    GCMomentMessageContent *content = msg.content;
    [self.viewController.navigationController pushViewController:[GCMomentModuleService getMomentDetailWithMomentId:content.momentId] animated:YES];
}
    

#pragma mark - 活动助手点击
- (void)selectedAssistant:(GCMessage *)msg {
    GCAssistantMessageContent *content = msg.content;
    if (!content.linkUrl.length) {
        return;
    }
    switch (content.linkType) {
        case GCAssistantLinkTypeNative:
            [GCGlobalJumpService jumpWithModel:[[GCGlobalJumpModel alloc] initWithJumpType:GCGlobalJumpTypeNative jumpUrl:content.linkUrl exParam:content.param]];
            break;
        case GCAssistantLinkTypeH5:
        case GCAssistantLinkTypeCustom:
        case GCAssistantLinkTypeProtocol:
            [GCGlobalJumpService jumpWithModel:[[GCGlobalJumpModel alloc] initWithJumpType:GCGlobalJumpTypeH5 jumpUrl:content.linkUrl exParam:content.param]];
            break;
        default:
            break;
    }
}

#pragma mark - 点击通话邀请
- (void)selectedRtcInviteMessage:(GCMessage *)msg {
    if (msg.isSender) return;
    __weak typeof(self) weakSelf = self;
    GCRtcInviteMessageContent *content = msg.content;
    [GCRtcModuleService startCallWithType:content.callType remoteUserId:self.chatVm.conversation.conversationId entrance:(GCRtcEntranceInvitation) rtcInfo:nil completion:^(MWResponseModel *response) {
        switch (response.code) {
            case GCResponseCodeOperationSendGift:
                // 送礼物
                [weakSelf giftActionOnChatBar:weakSelf.chatBar];
                break;
            case GCResponseCodeOperationTextChat:
                // 文字聊
                weakSelf.chatBar.chatBarStatus = GCChatBarStatusKeyboard;
                break;
            default:
                break;
        }
    }];
}

/// 弹出赠送礼物弹框
- (void)didSelectShowGiftView:(GCMessageTableViewCell *)cell
{
    GCGiftMessageContent *mm = cell.data.content;
    if ([mm.gift[@"type"] intValue] == 7 ) {
        [self giftActionOnShitiBarChatBar:self.chatBar];
    }else{
        [self giftActionOnChatBar:self.chatBar];
    }
    
}
@end
