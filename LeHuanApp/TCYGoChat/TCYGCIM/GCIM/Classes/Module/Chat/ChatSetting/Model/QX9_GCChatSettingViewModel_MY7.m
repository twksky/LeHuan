//
//  GCChatSettingViewModel.m
//  GCIM
//
//  Created by xqh on 2022/2/21.
//

#import "QX9_GCChatSettingViewModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import "TZImagePickerController.h"

#import "QX9_GCChatSettingCellItem_MY7.h"
#import "QX9_GCChatSettingSwitchCell_MY7.h"
#import "QX9_GCChatSettingUserInfoCell_MY7.h"
#import "QX9_GCSettingRemarkNameController_MY7.h"
#import "QX9_GCSettingFamilyContentVC_MY7.h"
#import "QX9_GCSettingFamilyAddConditionVC_MY7.h"
#import "QX9_GCMemberListViewController_MY7.h"
#import <GCIM/QX9_GCMemberListModel_MY7.h>
#import "QX9_GCSettingFamilyApplyReviewVC_MY7.h"
#import "QX9_GCSettingFamilyAudioRoomVC_MY7.h"
#import "QX9_GCSettingFamilyRedPackVC_MY7.h"
#import "TCYGCApi+IM.h"
#import "QX9_GCWebViewURLHelp_MY7.h"

@interface QX9_GCChatSettingViewModel_MY7 ()<TZImagePickerControllerDelegate>
///是否需要刷新列表
@property (assign, nonatomic) BOOL isNeedRefreshUI;

@property (nonatomic, strong) GCFamilyDetailModel *familyDetail;

@property (nonatomic, weak)GCChatSettingSwitchCellItem* offlineItem;
@end

@implementation QX9_GCChatSettingViewModel_MY7

/// 获取源数据
- (void)getData {
    
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        [self transformDataToItemsWithUser:self.chatVm.conversation.user];
        self.isNeedRefreshUI = YES;
    } else if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        WeakSelf(self);
        [[self.api makeCompletionHandler:^(MWResponseModel *response) {
            GCFamilyDetailModel *model = response.data;
            [weakself transformDataToItemsWithFamily:model];
            weakself.isNeedRefreshUI = YES;
        }] getFamilyInfoWithFamilyId:self.chatVm.conversation.conversationId];
    }
}



/// 用户数据转化为cellItem
- (void)transformDataToItemsWithUser:(GCUserModel *)user {
    
    WeakSelf(self);
    self.dataSource = [NSMutableArray new];
    
    GCChatSettingUserInfoCellItem *userItem = [GCChatSettingUserInfoCellItem new];
    userItem.iconUrl = [user.avatar gc_imageUrlWithQuality:40];
    userItem.cTitle = user.disPlayName;
    if (user.getRedNameRights) userItem.titleColor = GCColor_Red;
    userItem.didSelectHandler = ^(id  _Nonnull item) {
        UIViewController *userVc = [GCMineModuleService getUserInfoViewController:user.userId withFromType:GCUserDetailFromTypeNone];
        [weakself.navigationController pushViewController:userVc animated:YES];
    };
    [self.dataSource addObject:userItem];

    QX9_GCChatSettingCellItem_MY7 *remarkItem = [QX9_GCChatSettingCellItem_MY7 new];
    remarkItem.cTitle = @"设置备注名";
    remarkItem.didSelectHandler = ^(id  _Nonnull item) {
        QX9_GCSettingRemarkNameController_MY7 *ctl = QX9_GCSettingRemarkNameController_MY7.new;
        ctl.user = weakself.chatVm.conversation.user;
        [weakself.navigationController pushViewController:ctl animated:YES];
    };
    [self.dataSource addObject:remarkItem];
    
    GCChatSettingSwitchCellItem *topItem = [GCChatSettingSwitchCellItem new];
    topItem.cTitle = @"置顶聊天";
    topItem.state = self.chatVm.conversation.isTop;
    __weak typeof(topItem) weakTopItem = topItem;
    topItem.switchChangeHandler = ^(BOOL state) {
        weakTopItem.state = state;
        if (state) {
            weakself.chatVm.conversation.isTop = weakself.chatVm.conversation.user.intiLevel.level + 1;
        }else{
            //手动取消置顶
            weakself.chatVm.conversation.isTop = 0;
            weakself.chatVm.conversation.manualCancelTop = YES;
        }
        
        [GCDatabase updateTopConversation:weakself.chatVm.conversation postNotifcaion:YES];
        
        
        
    };
    [self.dataSource addObject:topItem];
    
    NSMutableArray *array = [NSMutableArray arrayWithArray:MWCache.unshowInIntimacy];
    __block GCChatSettingSwitchCellItem *showCloseItem = [GCChatSettingSwitchCellItem new];
    showCloseItem.cTitle = @"显示在亲密的人";
    showCloseItem.state = ![array containsObject:@(self.chatVm.conversation.user.userId)];
    __weak typeof(showCloseItem) weakshowCloseItem  = showCloseItem;
    showCloseItem.switchChangeHandler = ^(BOOL state) {
        weakshowCloseItem.state = state;
        if (state) {
            if ([array containsObject:@(weakself.chatVm.conversation.user.userId)]) {
                [array removeObject:@(weakself.chatVm.conversation.user.userId)];
            }
        } else {
            if (![array containsObject:@(weakself.chatVm.conversation.user.userId)]) {
                [array addObject:@(weakself.chatVm.conversation.user.userId)];
            }
        }
        MWCache.unshowInIntimacy = array.mutableCopy;
        
//        [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
//            if (response.isSuccess) {
//
//            }
//        }] changeOtherUserSettingWithType:GCUserSettingType_Intimacy value:weakshowCloseItem.state ? @"0" : @"1" targetId:weakself.chatVm.conversation.user.userId];

    };
    if (self.chatVm.conversation.user.intiLevel.exp > MWCache.globalConfig.showIntimacyN) {
        [self.dataSource addObject:showCloseItem];
    }
    
    QX9_GCChatSettingCellItem_MY7 *cleanItem = [QX9_GCChatSettingCellItem_MY7 new];
    cleanItem.cTitle = @"清空聊天记录";
    cleanItem.didSelectHandler = ^(id  _Nonnull item) {
        NSString *title = @"确定要删除全部聊天记录吗";
        if (weakself.chatVm.conversation.user) {
            title = [NSString stringWithFormat:@"确定要删除和%@的全部聊天记录吗",weakself.chatVm.conversation.user.disPlayName];
            [MWAlerter alertTitle:@"" msg:title leftTitle:@"取消" leftAction:nil rightTitle:@"清空" rightAction:^(MWAlerter *alerter) {
                [GCDatabase deleteAllMessagesWithConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type completion:^(MWResponseModel *response) {
                    [weakself.chatVm.data removeAllObjects];
                    [[NSNotificationCenter defaultCenter] postNotificationName:GCNotification_DeleteAllConversationMessage object:weakself.chatVm.conversation];
                }];
            } hideWhenTouchOutside:NO];

        }
    };
    [self.dataSource addObject:cleanItem];
    
    QX9_GCChatSettingCellItem_MY7 *reportItem = [QX9_GCChatSettingCellItem_MY7 new];
    reportItem.cTitle = @"举报";
    reportItem.didSelectHandler = ^(id  _Nonnull item) {
        StrongSelf(self);
        // 用户举报
        [GCReportModuleService showReportReasonListWithCurrentVC:self.navigationController.visibleViewController targetType:GCReportTargetTypeUser targetId:user.userId beReportedUserId:user.userId message:nil reportResulltBlock:^(BOOL isSuccess) {
            if (isSuccess) {
                GCLog(@"用户举报成功");
                [GCDatabase deleteConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type isDeleteMessages:YES];
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedDeleteConversation object:weakself.chatVm.conversation];
                [weakself.navigationController popToRootViewControllerAnimated:YES];
            }
            else{
                GCLog(@"用户举报失败");
            }
        }];
    };
    [self.dataSource addObject:reportItem];
    
    //拉黑
    QX9_GCChatSettingCellItem_MY7 *blockItem = [QX9_GCChatSettingCellItem_MY7 new];
    blockItem.cTitle = @"拉黑";
    blockItem.didSelectHandler = ^(id  _Nonnull item) {
        [MWAlerter alertTitle:@"确定拉黑" msg:@"拉黑后你将不再收到对方的消息和呼叫，且在好友列表互相看不到对方" leftTitle:@"取消" leftAction:nil rightTitle:@"拉黑" rightAction:^(MWAlerter *alerter) {
            [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    [GCDatabase deleteConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type isDeleteMessages:YES];
                    [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedDeleteConversation object:weakself.chatVm.conversation];
                    [weakself.navigationController popToRootViewControllerAnimated:YES];
                    MWToast.showMsg(@"拉黑成功");
                } else {
                    MWToast.showMsg(response.msg);
                }
            }] beBlockWithIsUnBlock:NO targetType:GCBlockUser targetId:user.userId];
        } hideWhenTouchOutside:NO];
    };
    [self.dataSource addObject:blockItem];
    
    
    // 对他隐身,只有女性用户才有
    if(MWCache.user.isFemale){
        GCChatSettingSwitchCellItem *offlineItem = [GCChatSettingSwitchCellItem new];
        offlineItem.cTitle = @"对他隐身";
        //topItem.state = self.chatVm.conversation.isTop;
        __weak typeof(offlineItem) weakOfflineItem = offlineItem;
        offlineItem.switchChangeHandler = ^(BOOL state) {
            weakOfflineItem.state = state;
            [weakself setOnlineVisiableStatus:state];
           
        };
        [self.dataSource addObject:offlineItem];
        _offlineItem = offlineItem;
    }
    
    //拉黑
    QX9_GCChatSettingCellItem_MY7 *burnAfter = [QX9_GCChatSettingCellItem_MY7 new];
    burnAfter.cTitle = @"阅后即焚玩法须知";
    burnAfter.didSelectHandler = ^(id  _Nonnull item) {
        UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:burnAfterReading]];
        [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
    };
    [self.dataSource addObject:burnAfter];
    
    __weak typeof(userItem) weakuserItem = userItem;
    [MWDataSync removeObserver:self object:user];
    [MWDataSync addObserver:self object:user syncBlock:^(GCUserModel * object, NSArray<NSString *> *properties, MWDataSyncOption option) {
        dispatch_async(dispatch_get_main_queue(), ^{
            weakuserItem.cTitle = user.disPlayName;
            weakself.isNeedRefreshUI = YES;
        });
    }];

}


- (void)transformDataToItemsWithFamily:(GCFamilyDetailModel *)familyDetail {
    self.familyDetail = familyDetail;
    self.familyDataSource = [NSMutableArray new];
    WeakSelf(self);
    QX9_GCChatSettingCellItem_MY7 *checkItem = [QX9_GCChatSettingCellItem_MY7 new];
    checkItem.cTitle = @"申请审核";
    checkItem.didSelectHandler = ^(id  _Nonnull item) {
        QX9_GCSettingFamilyApplyReviewVC_MY7 *vc = [[QX9_GCSettingFamilyApplyReviewVC_MY7 alloc] init];
        vc.chatVm = weakself.chatVm;
        [weakself.navigationController pushViewController:vc animated:YES];
    };

    QX9_GCChatSettingCellItem_MY7 *nameItem = [QX9_GCChatSettingCellItem_MY7 new];
    nameItem.cTitle = @"家族名称";
    nameItem.didSelectHandler = ^(id  _Nonnull item) {
        QX9_GCSettingFamilyContentVC_MY7 *vc = [[QX9_GCSettingFamilyContentVC_MY7 alloc] initWithViewType:GCFamilyUpdateType_name];
        vc.familyDetail = familyDetail;
        [weakself.navigationController pushViewController:vc animated:YES];
    };

    QX9_GCChatSettingCellItem_MY7 *manifestItem = [QX9_GCChatSettingCellItem_MY7 new];
    manifestItem.cTitle = @"家族宣言";
    manifestItem.didSelectHandler = ^(id  _Nonnull item) {
        QX9_GCSettingFamilyContentVC_MY7 *vc = [[QX9_GCSettingFamilyContentVC_MY7 alloc] initWithViewType:GCFamilyUpdateType_manifesto];
        vc.familyDetail = familyDetail;
        [weakself.navigationController pushViewController:vc animated:YES];
    };

    QX9_GCChatSettingCellItem_MY7 *avatarItem = [QX9_GCChatSettingCellItem_MY7 new];
    avatarItem.cTitle = @"家族头像";
    avatarItem.didSelectHandler = ^(id  _Nonnull item) {
        [weakself selImgAction];
    };

    QX9_GCChatSettingCellItem_MY7 *noticeItem = [QX9_GCChatSettingCellItem_MY7 new];
    noticeItem.cTitle = @"家族公告";
    noticeItem.didSelectHandler = ^(id  _Nonnull item) {
        if (familyDetail.role == GCFamilyMemberRoleTypeLeader || familyDetail.role == GCFamilyMemberRoleTypeDeputyLeader) {
            QX9_GCSettingFamilyContentVC_MY7 *vc = [[QX9_GCSettingFamilyContentVC_MY7 alloc] initWithViewType:GCFamilyUpdateType_ann];
            vc.familyDetail = familyDetail;
            [weakself.navigationController pushViewController:vc animated:YES];
        } else {
            [MWAlerter alertCloseWithTitle:@"家族公告" des:familyDetail.info.announcement placeholderImage:[GCModuleService imageNamed:@"placeholder_noAnn"] placeholderMsg:@"暂无公告" closeAction:nil];
        }
    };
    
    QX9_GCChatSettingCellItem_MY7 *audioRoomItem = [QX9_GCChatSettingCellItem_MY7 new];
    audioRoomItem.cTitle = @"家族语聊房";
    audioRoomItem.didSelectHandler = ^(id  _Nonnull item) {
        if (weakself.familyDetail.info.level.level < MWCache.globalConfig.familyCfg.createVoiceRoomLevelThreshold) {
            MWToast.showMsg(@"您的家族威望等级暂不可开通家族语聊房");
        } else {
            QX9_GCSettingFamilyAudioRoomVC_MY7 *vc = [QX9_GCSettingFamilyAudioRoomVC_MY7 new];
            vc.familyDetail = weakself.familyDetail;
            [weakself.navigationController pushViewController:vc animated:YES];
        }
    };

    QX9_GCChatSettingCellItem_MY7 *joinCondItem = [QX9_GCChatSettingCellItem_MY7 new];
    joinCondItem.cTitle = @"家族加入条件";
    joinCondItem.didSelectHandler = ^(id  _Nonnull item) {
        QX9_GCSettingFamilyAddConditionVC_MY7 *vc = [QX9_GCSettingFamilyAddConditionVC_MY7.alloc initWithStyle:UITableViewStyleGrouped];
        vc.familyDetail = familyDetail;
        [weakself.navigationController pushViewController:vc animated:YES];
    };
    
    QX9_GCChatSettingCellItem_MY7 *joinRedPackItem = [QX9_GCChatSettingCellItem_MY7 new];
    joinRedPackItem.cTitle = @"加入家族红包";
    joinRedPackItem.didSelectHandler = ^(id  _Nonnull item) {
        QX9_GCSettingFamilyRedPackVC_MY7 *vc = [[QX9_GCSettingFamilyRedPackVC_MY7 alloc] init];
        vc.familyDetail = familyDetail;
        [weakself.navigationController pushViewController:vc animated:YES];
    };

    NSMutableArray *sectionArray0 = [NSMutableArray new];
    if (familyDetail.role == GCFamilyMemberRoleTypeLeader) {
        [sectionArray0 addObjectsFromArray:@[checkItem,nameItem,manifestItem,avatarItem,noticeItem,audioRoomItem,joinCondItem,joinRedPackItem]];
    } else if (familyDetail.role == GCFamilyMemberRoleTypeDeputyLeader) {
        [sectionArray0 addObjectsFromArray:@[checkItem,manifestItem,noticeItem,joinCondItem,joinRedPackItem]];
    } else if (familyDetail.role == GCFamilyMemberRoleTypeElder) {
        [sectionArray0 addObjectsFromArray:@[noticeItem]];
    } else {
        [sectionArray0 addObjectsFromArray:@[noticeItem]];
    }
    [self.familyDataSource addObject:sectionArray0];
    
    
    GCChatSettingSwitchCellItem *openItem = [GCChatSettingSwitchCellItem new];
    openItem.cTitle = @"公开家族";
    openItem.state = familyDetail.permission.isPublic;
    [self setSwitchStateWithItem:openItem familyId:familyDetail.info.familyId updateType:GCFamilyUpdateType_public];


    GCChatSettingSwitchCellItem *muteItem = [GCChatSettingSwitchCellItem new];
    muteItem.cTitle = @"禁止游客发言";
    muteItem.state = familyDetail.permission.visitorMute;
    [self setSwitchStateWithItem:muteItem familyId:familyDetail.info.familyId updateType:GCFamilyUpdateType_visitorMute];


    GCChatSettingSwitchCellItem *topItem = [GCChatSettingSwitchCellItem new];
    topItem.cTitle = @"置顶聊天";
    topItem.state = self.chatVm.conversation.isTop;
    __weak typeof(topItem) weakTopItem = topItem;
    topItem.switchChangeHandler = ^(BOOL state) {
        weakTopItem.state = state;
        if (state) {
            //置顶聊天
            weakself.chatVm.conversation.isTop = weakself.chatVm.conversation.user.intiLevel.level + 1;
        }else{
            weakself.chatVm.conversation.isTop = 0;
            weakself.chatVm.conversation.manualCancelTop = YES;
        }
        
        [GCDatabase updateTopConversation:weakself.chatVm.conversation postNotifcaion:YES];
    
    };


    GCChatSettingSwitchCellItem *notDisturbItem = [GCChatSettingSwitchCellItem new];
    notDisturbItem.cTitle = @"消息免打扰";
    notDisturbItem.state = familyDetail.notDisturb;
    [self setSwitchStateWithItem:notDisturbItem familyId:familyDetail.info.familyId updateType:GCFamilyUpdateType_notDisturb];

    
    NSMutableArray *sectionArray1 = [NSMutableArray new];
    if (familyDetail.role == GCFamilyMemberRoleTypeLeader) {
        [sectionArray1 addObjectsFromArray:@[openItem,muteItem,topItem,notDisturbItem]];
    } else {
        [sectionArray1 addObjectsFromArray:@[topItem,notDisturbItem]];
    }
    [self.familyDataSource addObject:sectionArray1];

    
    QX9_GCChatSettingCellItem_MY7 *reportItem = [QX9_GCChatSettingCellItem_MY7 new];
    reportItem.cTitle = @"举报";
    reportItem.didSelectHandler = ^(id  _Nonnull item) {
        StrongSelf(self);
        // 家族举报
        [GCReportModuleService showReportReasonListWithCurrentVC:self.navigationController.visibleViewController targetType:GCReportTargetTypeFamily targetId:familyDetail.info.familyId beReportedUserId:familyDetail.info.owner message:nil reportResulltBlock:^(BOOL isSuccess) {
            if (isSuccess) {
                GCLog(@"家族举报成功");
            }
            else{
                GCLog(@"家族举报失败");
            }
        }];
    };

    
    NSMutableArray *sectionArray2 = [NSMutableArray new];
    [sectionArray2 addObject:reportItem];
    
    if (familyDetail.role == GCFamilyMemberRoleTypeLeader) {
        
        QX9_GCChatSettingCellItem_MY7 *transferItem = [QX9_GCChatSettingCellItem_MY7 new];
        transferItem.cTitle = @"转让族长";
        transferItem.didSelectHandler = ^(id  _Nonnull item) {
            [weakself transferOwner];
        };
        
        QX9_GCChatSettingCellItem_MY7 *dissolveItem = [QX9_GCChatSettingCellItem_MY7 new];
        dissolveItem.cTitle = @"解散家族";
        dissolveItem.titleColor = [GCColor_Text1 colorWithAlphaComponent:0.3];
        dissolveItem.didSelectHandler = ^(id  _Nonnull item) {
            [MWAlerter alertTitle:@"申请解散家族" msg:@"家族解散后将无法恢复，确定继续提交申请吗？" leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
                
                [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                    if (response.isSuccess) {
                        [GCDatabase deleteConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type isDeleteMessages:YES];
                        MWCache.user.family = nil;
                        MWCache.user = MWCache.user;
                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedDeleteConversation object:weakself.chatVm.conversation];
                        [weakself.navigationController popToRootViewControllerAnimated:YES];
                    }
                }] dissloveFamilyWithId:familyDetail.info.familyId];
                
            } hideWhenTouchOutside:NO];
        };

        [sectionArray2 addObjectsFromArray:@[transferItem,dissolveItem]];
    } else {
        QX9_GCChatSettingCellItem_MY7 *exitItem = [QX9_GCChatSettingCellItem_MY7 new];
        exitItem.cTitle = @"退出家族";
        exitItem.didSelectHandler = ^(id  _Nonnull item) {
            [MWAlerter alertTextViewWithMsg:@"确定要退出家族吗？退出后你将失去在家族里的威望，请填写你的退出原因" okAction:^(NSString *text) {
                [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                    if (response.isSuccess) {
                        [GCDatabase deleteConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type isDeleteMessages:YES];
                        MWCache.user.family = nil;
                        MWCache.user = MWCache.user;
                        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedDeleteConversation object:weakself.chatVm.conversation];
                        [weakself.navigationController popToRootViewControllerAnimated:YES];
                    }
                }] exitFamilyWithFamilyId:familyDetail.info.familyId reason:text];
            } closeAction:^{
                
            }];
        };
        [sectionArray2 addObjectsFromArray:@[exitItem]];
    }
    
    
    [self.familyDataSource addObject:sectionArray2];

    
}


- (void)setSwitchStateWithItem:(GCChatSettingSwitchCellItem *)item familyId:(int64_t)familyId updateType:(GCFamilyUpdateType)type {
    WeakSelf(self);
    __weak typeof(item) weakitem= item;
    item.switchChangeHandler = ^(BOOL state) {
        if (state) {
            switch (type) {
                case GCFamilyUpdateType_public:{
                    [MWAlerter alertTitle:@"公开家族" msg:@"公开家族后，非家族成员也可以进入家族聊天室，并且可以抢红包，抢空投，是否确认公开家族" leftTitle:@"我再想想" leftAction:^(MWAlerter *alerter) {
                        weakitem.state = !state;
                        weakself.isNeedRefreshUI = YES; //加hud后延时返回
                    } rightTitle:@"现在公开" rightAction:^(MWAlerter *alerter) {
                        [weakself updateFamilySettingWithItem:weakitem state:state updateType:type famiyId:familyId value:@(state).stringValue];
                    } hideWhenTouchOutside:NO];
                }
                    break;
                case GCFamilyUpdateType_visitorMute:{
                    [MWAlerter alertTitle:@"禁止游客发言" msg:@"所有游客禁止发送普通消息，置顶消息也不可发。是否确认禁止游客发言" leftTitle:@"我再想想" leftAction:^(MWAlerter *alerter) {
                        weakitem.state = !state;
                        weakself.isNeedRefreshUI = YES; //加hud后延时返回
                    } rightTitle:@"确认打开" rightAction:^(MWAlerter *alerter) {
                        [weakself updateFamilySettingWithItem:weakitem state:state updateType:type famiyId:familyId value:@(state).stringValue];

                    } hideWhenTouchOutside:NO];
                }
                    break;
                default: {
                    [weakself updateFamilySettingWithItem:weakitem state:state updateType:type famiyId:familyId value:@(state).stringValue];
                }
                    break;
            }
            return;
        }
        
        [weakself updateFamilySettingWithItem:weakitem state:state updateType:type famiyId:familyId value:@(state).stringValue];

        
    };
}

- (void)updateFamilySettingWithItem:(GCChatSettingSwitchCellItem *)item state:(BOOL)state updateType:(GCFamilyUpdateType)type famiyId:(int64_t)familyId value:(NSString *)value {
    __weak typeof(item) weakitem= item;
    WeakSelf(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        weakitem.state = state;
        if (type == GCFamilyUpdateType_notDisturb) {
            weakself.chatVm.conversation.family.notDisturb = state;
            MWCache.user.family.notDisturb = state;
            [GCBadgeService updateBadgeFromLocal];
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_ConversationisTopDidChange object:weakself.chatVm.conversation];
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        weakitem.state = !state;
        weakself.isNeedRefreshUI = YES; //加hud后延时返回
        if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
            if (weakself.familyDetail.role == GCFamilyMemberRoleTypeLeader) {
                [GCReportModuleService requestFamilyFreedStatus:weakself.familyDetail.info.account familyId:weakself.familyDetail.info.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                }];
            } else {
                MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }] updateFamilyWithType:type famiyId:familyId value:@(state).stringValue];
}


#pragma mark -
///转让族长
- (void)transferOwner {
    WeakSelf(self);
    QX9_GCMemberListViewController_MY7 *vc = [QX9_GCMemberListViewController_MY7 new];
    vc.familyId = self.chatVm.conversation.conversationId;
    vc.isSelectMode = YES;
    vc.viewType = GCMemberListViewType_Transfer;
    vc.selectMemberHandler = ^(id model) {
        GCFamilyMemberModel *member = model;
        if (member.role == GCFamilyMemberRoleTypeLeader) {
            return;
        }
        [[UIApplication sharedApplication].keyWindow endEditing:YES];
        [MWAlerter alertTitle:@"确认转让族长" msg:[NSString stringWithFormat:@"%@将成为新族长，确认后你将失去族长身份和权力",member.info.disPlayName] leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
            MWToast *toast = MWToast.showHud();

            [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                [toast hide];
                if (response.isSuccess) {
                    [weakself popToDetail];
                } else {
                    if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                        if (weakself.familyDetail.role == GCFamilyMemberRoleTypeLeader) {
                            [GCReportModuleService requestFamilyFreedStatus:weakself.familyDetail.info.account familyId:weakself.familyDetail.info.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                            }];
                        } else {
                            MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                        }
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }
            }] transferLeaderWithFamilyId:weakself.chatVm.conversation.conversationId userId:member.info.userId];
        } hideWhenTouchOutside:NO];
    };
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)popToDetail {
    NSArray *vcs = self.navigationController.viewControllers;
    [self.navigationController popToViewController:[vcs objectAtIndex:vcs.count-3] animated:YES];
}


#pragma mark - tzimage
/// 照片选择
- (void)selImgAction {
    WeakSelf(self);
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.allowTakePicture = YES;
        imagePickerController.allowTakeVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowCrop = YES;
        imagePickerController.cropRect = CGRectMake(0, (Screen_H - Screen_W)/2, Screen_W, Screen_W);
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        imagePickerController.didFinishPickingPhotosHandle = ^(NSArray<UIImage *> *photos, NSArray *assets, BOOL isSelectOriginalPhoto) {
            if (photos.count > 0) {
                [weakself uploadImage:photos[0]];
            }
        };
        [weakself.navigationController.topViewController presentViewController:imagePickerController animated:YES completion:nil];
    }];
}

- (void)uploadImage:(UIImage *)image {
    WeakSelf(self);
    MWToast *toast = MWToast.showHud();
    [self.api uploadImage:image progress:^(float progress) {
        GCLog(@"%f",progress);
    } completion:^(NSString *url) {
        if (url.length) {
            weakself.chatVm.conversation.family.avatar = url;
            [[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                [toast hide];
                if (response.isSuccess) {
                    MWToast.showMsg(@"操作成功");
                } else {
                    if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                        if (weakself.familyDetail.role == GCFamilyMemberRoleTypeLeader) {
                            [GCReportModuleService requestFamilyFreedStatus:weakself.familyDetail.info.account familyId:weakself.familyDetail.info.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                            }];
                        } else {
                            MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                        }
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }
            }] updateFamilyWithType:GCFamilyUpdateType_avatar famiyId:weakself.chatVm.conversation.conversationId value:url];
        } else {
            [toast hide];
            MWToast.showMsg(@"操作失败");
        }
    }];
}

#pragma mark - lazy


- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray new];
    }
    return _dataSource;
}

- (NSMutableArray *)familyDataSource {
    if (!_familyDataSource) {
        _familyDataSource = [NSMutableArray new];
    }
    return _familyDataSource;
}


- (void)updateOffLineItemStatus:(BOOL)open
{
    self.offlineItem.state = open;
}


- (void)setOnlineVisiableStatus:(BOOL)open
{
   // WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
    }]setOnlineInvisibility:open targetId:self.chatVm.conversation.conversationId];
}

@end
