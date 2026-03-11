//
//  GCChatPresenter+AttributeAction.m
//  GCIM
//
//  Created by xqh on 2022/2/17.
//

#import "GCChatPresenter+AttributeAction.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/GCUserDetailModel.h>
#import <GCGift/QX9_GCChatGiftView_MY7.h>

#import "QX9_GCSettingFamilyApplyReviewVC_MY7.h"
#import "GCChatPresenter+Message.h"
#import "QX9_GCChatSettingViewController_MY7.h"
#import "QX9_GCChatSquareViewController_MY7.h"
#import "QX9_GCAirDropDetailViewController_MY7.h"
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCSendWeChatProtocol_MY7.h"
#import "QX9_GCWishH5View_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCApplicationProxy.h"
#import "QX9_GCChatViewController_MY7.h"

@implementation GCChatPresenter (AttributeAction)


- (void)attributeActionWithModel:(GCServiceTipMessageModel *)model message:(GCMessage *)msg {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    } else if (self.chatVm.conversation.type == GCConversationTypeChat) {
    }
    
    GCSystemMessageContent *content = msg.content;
    
    switch (model.linkType) {
            // 撤回-重新编辑
        case GCSystemContentLinkType_Recall: {
            [self reeditActionWithModel:model msg:msg];
        }
            break;
        case GCSystemContentLinkType_User: {
            if (model.targetId == 0) {
                break;
            }
            UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.targetId withFromType:(self.chatVm.conversation.type == GCConversationTypeChat)?GCUserDetailFromTypeSingleChat:GCUserDetailFromTypeGroupChat];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
            break;
        case GCSystemContentLinkType_UploadPhoto: {
            UIViewController *ctl = [GCMineModuleService getGCUserInfoAblumViewController];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
            break;
        case GCSystemContentLinkType_VoiceSign:{
            WeakSelf(self);
            [GCMineModuleService voiceSignatureIsWaitForReview:^(BOOL isReview) {
                
                if (!isReview) {
                    //语音
                    UIViewController *ctl = [GCMineModuleService getVoiceSignatureViewController];
                    [weakself.viewController.navigationController pushViewController:ctl animated:YES];
                }
                
            }];
           
        }
            break;
        case GCSystemContentLinkType_Record: {
            UIViewController *ctl = [GCMineModuleService getGCCoinRecordViewController];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
            break;
        case GCSystemContentLinkType_TaskCenter: {
            UIViewController *ctl = [GCMineModuleService getTaskViewController];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
            break;
        case GCSystemContentLinkType_Recharge: {
            UIViewController *ctl = [GCMineModuleService getRechangeViewController];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
            
        }
            break;
        case GCSystemContentLinkType_Certification: {
            if (MWCache.user.realAuth) {
                MWToast.showMsg(@"已真人认证");
                return;
            }
            UIViewController *ctl = [GCMineModuleService getRealAuthViewController];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
            break;
        case GCSystemContentLinkType_Family: {
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.code == GCResponseCodeFailed_FamilyDiss) {
                    MWToast.showMsg(@"家族已不存在了哦");
                } else {
                    GCFamilyDetailModel *detailModel = response.data;
                    if (detailModel.info.status != GCFamilyStatusDisband) {
                        [weakself.viewController.navigationController pushViewController:[GCIMModuleService getFamilyDetailViewControllerWithFamilyId:model.targetId] animated:YES];
                    } else {
                        MWToast.showMsg(@"家族已不存在了哦");

                    }
                }
            }] getFamilyInfoWithFamilyId:model.targetId];
        }
            break;
        case GCSystemContentLinkType_Cupid:{
            
            [self.viewController.navigationController pushViewController:[GCMineModuleService getNormalSettingViewController] animated:YES];
        }
            break;
        case GCSystemContentLinkType_Income: {
            UIViewController *ctl = [GCMineModuleService getGCIncomeViewController];
            [self.viewController.navigationController pushViewController:ctl animated:YES];
        }
            break;
        case GCSystemContentLinkType_SilkBag:
                
            break;
        case GCSystemContentLinkType_Paradrop: {
            if (model.targetId > 0) {
                QX9_GCAirDropDetailViewController_MY7 *detailVc = QX9_GCAirDropDetailViewController_MY7.new;
                detailVc.eventId = model.targetId;
                [self.viewController.navigationController pushViewController:detailVc animated:YES];
            }
        }
            break;
        case GCSystemContentLinkType_IntegralList:{
            if (MWCache.user.gender == GCGenderTypeFemale) {
                [self.viewController.navigationController pushViewController:[GCMineModuleService getGCExchangeRecordViewController] animated:YES];
            } else {
                [self.viewController.navigationController pushViewController:[GCMineModuleService getGCCoinRecordViewController] animated:YES];
            }
        }
            break;
        case GCSystemContentLinkType_Signin: {
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    MWToast.showMsg(@"签到成功");
                } else {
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
            }] familySignInWithId:self.chatVm.conversation.conversationId];

        }
            break;
        case GCSystemContentLinkType_FamilyApply: {
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                GCFamilyDetailModel *detailModel = response.data;
                if (detailModel.role == GCFamilyMemberRoleTypeLeader || detailModel.role == GCFamilyMemberRoleTypeDeputyLeader) {
                    GCChatViewModel *chatVm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:model.targetId type:GCConversationTypeGroupChat]];
                    QX9_GCSettingFamilyApplyReviewVC_MY7 *vc = [[QX9_GCSettingFamilyApplyReviewVC_MY7 alloc] init];
                    vc.chatVm = chatVm;
                    [weakself.viewController.navigationController pushViewController:vc animated:YES];
                } else {
                    if (response.code == -1) {
                        MWToast.showMsg(response.msg);
                    } else {
                        MWToast.showMsg(@"你当前没有权限审核");
                    }
                }
            }] getFamilyInfoWithFamilyId:model.targetId];
        }
            break;
        case GCSystemContentLinkType_Greet: {
            GCUserModel * joinUser = [GCUserModel yy_modelWithJSON:content.payload];
            NSString *sendText = [NSString stringWithFormat:@"@%@ 欢迎欢迎",joinUser.disPlayName];
            
            NSString *atMems = @(joinUser.userId).stringValue;
            // 构造消息
            GCMessageContent *content = [GCMessageContent contentWithText:sendText memberIds:atMems];
            
            content.top = NO;
            GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
            // 发送消息
            [self sendMessage:message progress:nil];
        }
            break;
        case GCSystemContentLinkType_SendGift: {
            ///<送礼物
//            [GCChatGiftView showWithReciverId:model.targetId conversationId:model.targetId conversationType:GCConversationTypeChat familyMembers:nil inView:self.viewController.view];
           
            UIViewController *vc = [GCGiftModuleService getGiftStoreViewControllerWithUserId:model.targetId sendCompletion:^(GCGiftModel *model, NSUInteger count) {
                
            }];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
        
        case GCSystemContentLinkType_Appeal: {
            if (model.targetId > 0) {
                [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                    GCFamilyDetailModel *detailModel = response.data;
                    if (detailModel.info.status == GCFamilyStatusDisband) {
                        MWToast.showMsg(@"你当前没有权限申诉");
                        return;
                    }
                    
                    [GCReportModuleService requestFamilyFreedStatus:detailModel.info.account familyId:model.targetId showAlert:NO appealStatusComplete:^(GCFamilyStatus status,id model, NSString *account) {
                        if (status == GCFamilyStatusFreeze) {
                            [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:account];
                        } else {
                            MWToast.showMsg(@"你的家族当前已为正常状态");
                        }
                    }];
                }] getFamilyInfoWithFamilyId:model.targetId];
            } else {
                NSString *uaccount = MWCache.user.account;
                [GCReportModuleService requestUserAccount:uaccount appealStatusComplete:^(GCAccountStatus status,id model, BOOL isCancel,NSString *account) {
                    if (status == GCAccountStatusActiveAllBan) {
                        if (isCancel) {
                            [GCModuleService logout];
                        } else {
                            [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:account];
                        }
                    } else {
                        if (status == GCAccountStatusActivePartBan) {
                            [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:account];
                        } else {
                            MWToast.showMsg(@"你的账号当前已为正常状态");
                        }
                    }
                }];
            }
        }
            break;

        case GCSystemContentLinkType_FmilyList:{
            UIViewController *vc = [GCIMModuleService getFamilyController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCSystemContentLinkType_ToChat: {
            UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:model.targetId type:GCConversationTypeChat];
            [self.viewController.navigationController pushViewController:vc animated:YES];
            
        }
            break;
        case GCSystemContentLinkType_ToHome: {
            [self.viewController.tabBarController.tabBar setHidden:NO];
            self.viewController.tabBarController.selectedIndex = GCTabBarItemTypeHome;
            [self.viewController.navigationController popToRootViewControllerAnimated:YES];

        }
            break;
        case GCSystemContentLinkType_ToVideoPair :
            [GCRtcModuleService startVideoMatch];
            break;
        case GCSystemContentLinkType_ToVoicePair :
            [GCRtcModuleService startAudioMatch];
            break;
        case GCSystemContentLinkType_ToCompleteDetail:
            [self.viewController.navigationController pushViewController:[GCMineModuleService getEditInfoViewControlle] animated:YES];
            break;
        case GCSystemContentLinkType_IncomeSetting: {
            
            [self.viewController.navigationController pushViewController:[GCMineModuleService getChargeSetingViewController] animated:YES];

        }
            break;
        case GCSystemContentLinkType_MyMomentList:
        {
            UIViewController *vc = [GCMomentModuleService getUserMomentListWithUserInfo:MWCache.user];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCSystemContentLinkType_MomentList : {
            WeakSelf(self);
            [[[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    GCUserDetailModel *userDetail = response.data;
                    UIViewController *vc = [GCMomentModuleService getUserMomentListWithUserInfo:userDetail.user];
                    [weakself.viewController.navigationController pushViewController:vc animated:YES];
                }
            }] makeHudOption:MWProgressHudOptionAll] getUserInfoDetailWithUserId:model.targetId access:NO];
        }
            break;
        case GCSystemContentLinkType_SelfIntro: {
            [self.viewController.navigationController pushViewController:[GCMineModuleService getIntroduceEditViewController] animated:YES];

        }
            break;
        case GCSystemContentLinkType_HowWrite: {
            [self.viewController.navigationController pushViewController:[GCMineModuleService getOtherIntroduceViewController] animated:YES];
        }
            break;
        case GCSystemContentLinkType_InviteFriend: {
            UIViewController * shareVc = [GCModuleService getWkWebViewControllerWihtUrl: [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeShareInvite]];
            shareVc.hidesBottomBarWhenPushed = YES;
            [self.viewController.navigationController pushViewController:shareVc animated:YES];
        }
            break;
        case GCSystemContentLinkType_Square: {
            QX9_GCChatSquareViewController_MY7 * vc = [[QX9_GCChatSquareViewController_MY7 alloc] init];
            [self.viewController.navigationController pushViewController:vc animated:YES];

        }
            break;
        case GCSystemContentLinkType_FamilySetting:{
            WeakSelf(self);
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.code == GCResponseCodeFailed_FamilyDiss) {
                    MWToast.showMsg(@"家族已不存在了哦");
                } else {
                    GCFamilyDetailModel *detailModel = response.data;
                    if (detailModel.info.inFamily) {
                        QX9_GCChatSettingViewController_MY7 * vc = [[QX9_GCChatSettingViewController_MY7 alloc] initWithFamilyId:model.targetId];
                        [weakself.viewController.navigationController pushViewController:vc animated:YES];
                    } else {
                        MWToast.showMsg(@"你已退出家族了哦");
                    }
                }
            }] getFamilyInfoWithFamilyId:model.targetId];

        }
            break;
        case GCSystemContentLinkType_FamilyChat: {
            [GCIMModuleService enterFamilyChatWithFamilyId:model.targetId];
        }
            break;

        case GCSystemContentLinkType_ToUserDetailAndVoiceRtc: {
            MWCache.callAudioEnterChat = model.targetId;
            UIViewController *vc = [GCIMModuleService getChatViewControllerWithConversationId:model.targetId type:GCConversationTypeChat];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCSystemContentLinkType_Copy: {
            if (model.text.length) {
                UIPasteboard.generalPasteboard.string = model.text;
                MWToast.showMsg(@"复制成功");
            }
        }
            break;
        case GCSystemContentLinkType_JoninMyRoom:
        case GCSystemContentLinkType_ReCreateMyRoom:{
            [GCRoomModuleService enterMyRoom];
        }
            break;
        case GCSystemContentLinkType_FraudGuidelines:{
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeSecretPolicy]];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
        case GCSystemContentLinkType_LinkInviteSetAccount:{
            // 邀请用户填写联系方式
            UIViewController *vc = [GCMineModuleService getUserInfoViewController:MWCache.user.userId withFromType:GCUserDetailFromTypeLinkInviteSetAccount];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCSystemContentLinkType_LinkInviteSendContactInfo:{
            // 邀请用户发送联系方式
            [self showSendWeiChatAlert];
        }
            break;
            
            // 跳转到vip页面
        case GCSystemContentLinkType_LinkTypeVip:{
            UIViewController *vc = [GCMineModuleService getNobleCenterViewController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
            // 礼物暂时不处理
        case GCSystemContentLinkType_LinkTypeGift:{
            UIViewController *vc = [GCMineModuleService getKnapsackViewControllerWithIndex:2];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
            //跳转到道具、礼物背包
        case GCSystemContentLinkType_LinkTypeProp:{
            UIViewController *vc = [GCMineModuleService getKnapsackViewControllerWithIndex:3];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;

//        case GCSystemContentLinkType_LinkTypeKefu:{
//            [GCMineModuleService pushCustomerServiceViewController];
//        } break;
//        case GCSystemContentLinkType_LinkTypeGuifan:{
//            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserRule]];
//            [self.viewController.navigationController pushViewController:vc animated:YES];
//        } break;

        case GCSystemContentLinkType_SetAccostText:{
            UIViewController *vc = [GCMineModuleService getAccostViewController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCSystemContentLinkType_SetVideoShow:{
            UIViewController *vc =  [GCMineModuleService getUploadVideoShowViewController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCSystemContentLinkType_SetBeauty:{
            UIViewController *vc = [GCRtcModuleService getBeautySettingViewController];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCSystemContentLinkType_GoIMHome:{
            [GCIMModuleService selectIMHomeVc];
        };
            break;
        case GCSystemContentLinkType_GoAppHome:{
            
            [GCHomeModuleService selectAppHomeVc];
        }
            break;
            
        case GCSystemContentLinkType_GoBagDress:{
            UIViewController *vc = [GCMineModuleService getKnapsackViewControllerWithIndex:4];
            [self.viewController.navigationController pushViewController:vc animated:YES];
        }
            break;
            
            
        case GCSystemContentLinkType_GoCustomerService:{
            [GCMineModuleService pushCustomerServiceViewController];
        }
            break;
            
        case GCSystemContentLinkType_UserManagementSpecial:{
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeUserRule]];
            [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
        }
            break;
            
        case GCSystemContentLinkType_wish:{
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
            NSDictionary *ext = @{@"entranceType":@(1)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:model.targetId];
            NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getFullWebUrlWithType:GCWebUrlTypeWish uid:model.targetId wish_id:model.wish_id wish_tab:model.wish_tab];
            UIViewController * wishVC = [GCModuleService getWkWebViewControllerWihtUrl:wishurl];
            if (wishurl.length && self.viewController) {
                [GoChat.currentVc.navigationController pushViewController:wishVC animated:YES];
            }
        }
            break;
            
        case GCSystemContentLinkType_shiwu:{
            
//            model.targetId//
            QX9_GCChatViewController_MY7 *vc = [GCIMModuleService getChatViewControllerWithConversationId:model.targetId type:GCConversationTypeChat];
            vc.shiti = YES;
            [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
            
        }
            break;
            
        default:
            break;
    }
}


- (void)showSendWeiChatAlert
{
    QX9_GCSendWeChatProtocol_MY7 *contentView = [[QX9_GCSendWeChatProtocol_MY7 alloc] init];
    contentView.conversationId = self.chatVm.conversation.conversationId;
    
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:NO];
   // maker.observeKeyboardEnable = ;
    maker.superView = GoChat.currentVc.view;;
    //[maker style].cornerRadius = 0;
   // [contentView becomeFirstRes];
    MWAlerter *alerter = [MWAlerter alertMaker:maker];
    WeakSelf(alerter);
    contentView.cancelHandler = ^{
        [weakalerter hide];
    };
    
    // 申请联系方式
    contentView.enterHandler = ^{
        [weakalerter hide];
    };
}

#pragma mark - 撤回-重新编辑
- (void)reeditActionWithModel:(GCServiceTipMessageModel *)model msg:(GCMessage *)msg {
    GCMessage *recallMsg = [GCDatabase getMessageWithId:model.targetId];
    if (recallMsg.msgType == GCMessageType_Reply) {
        GCReplyMessageContent *content = recallMsg.content;
        self.chatVm.replyMsg = [GCDatabase getMessageWithId:content.sendMsgId];
    }
    [self.chatBar insertText:recallMsg.displayContent];
    self.chatBar.chatBarStatus = GCChatBarStatusKeyboard;
}


@end
