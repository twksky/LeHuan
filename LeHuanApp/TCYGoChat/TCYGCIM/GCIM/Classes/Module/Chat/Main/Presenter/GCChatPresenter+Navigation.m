//
//  GCChatPresenter+Navigation.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "GCChatPresenter+Navigation.h"
#import "QX9_GCChatSettingViewController_MY7.h"
#import "QX9_GCFamilyRankingViewController_MY7.h"
#import "QX9_GCChatIntimacyView_MY7.h"
#import <GCPublic/GCRtcInfo.h>
#import "QX9_GCHotChatTaskViewController_MY7.h"
#import "MWTransitionAnimator.h"
#import "QX9_GCChatIntimacyTipView_MY7.h"

#import "QX9_GCIntimacyAlertView_MY7.h"

@interface GCChatPresenter (Navigation)
/* 是否手动点击隐藏 */
@property(nonatomic,assign)BOOL userTapHide;
@end
static const char userTapHideKey;
@implementation GCChatPresenter (Navigation)


#pragma mark - 增加属性
-(void)setUserTapHide:(BOOL)userTapHide{
    objc_setAssociatedObject(self, &userTapHideKey, [NSNumber numberWithBool:userTapHide], OBJC_ASSOCIATION_ASSIGN);
}
-(BOOL)userTapHide{
    return [objc_getAssociatedObject(self,  &userTapHideKey) boolValue];
}


#pragma mark - GCChatNavigationViewDelegate

/// 返回
- (void)backAction {
    [self.viewController.navigationController popViewControllerAnimated:YES];
}

- (void)moreAction {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {

        UIViewController *vc = [GCIMModuleService getChatRoomDetaillViewControllerWithRoomId:self.chatVm.conversation.conversationId];
        [self.viewController.navigationController pushViewController:vc animated:YES];
        return;
    }
    
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
            self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) {
            WeakSelf(self);
            [MWAlerter alertSheetTitle:nil items:@[@"清空聊天记录"] itemAction:^(MWAlerter *alerter, NSInteger index) {
                switch (index) {
//                    case 0: {
//                        if (weakself.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId) {
//                            [weakself showUserDetaiView:MWCache.globalConfig.helper];
//                        } else if (weakself.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) {
//                            [weakself showUserDetaiView:MWCache.globalConfig.secretary];
//                        }
//                    }
//                        break;
                    case 0: {
                        [GCDatabase deleteAllMessagesWithConversation:weakself.chatVm.conversation.conversationId type:weakself.chatVm.conversation.type real:self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId completion:^(MWResponseModel *response) {
                            dispatch_async(dispatch_get_main_queue(), ^{
                                [weakself.chatVm.data removeAllObjects];
                                [weakself reloadTableView];
                            });
                        }];
                    }
                        break;
                    default:
                        break;
                }
            }];
            return;
        }
    }
    
    
    QX9_GCChatSettingViewController_MY7 *vc = [[QX9_GCChatSettingViewController_MY7 alloc] initWithChatViewModel:self.chatVm];
    [self.viewController.navigationController pushViewController:vc animated:YES];
}

/// 排行榜
- (void)rankAction {
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    }
    QX9_GCFamilyRankingViewController_MY7 *ctl = [[QX9_GCFamilyRankingViewController_MY7 alloc] init];
    ctl.familyId = self.chatVm.conversation.family.familyId;
    WeakSelf(self);
    ctl.jump2ViewControllerHandler = ^(UIViewController * _Nonnull ctl) {
        StrongSelf(self);
        [self.viewController.navigationController pushViewController:ctl animated:YES];
    };
  
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:ctl cornerRadius:24 height:Screen_W * 386 / 375.0 toParentVc:self.viewController];
    maker.alerterCategory = GCAlerterCategoryNone;
    [MWAlerter alertMaker:maker];
}

/// 语聊房列表
- (void)audioRoomListAction {
    [self hideHotAudioRoom];
    GCLog(@"pst聊天室-点击打开语聊房列表");
    GCLog(@"pst当前是否有语聊房列表弹窗：%@",[MWAlerter getAlerterId:GCAlerterId_RoomListVC]);
    WeakSelf(self);
    UIViewController *roomListVC = [GCRoomModuleService getAudioRoomListViewControllerWithFamilyId:self.chatVm.conversation.family.familyId createRoomHandler:^{
        StrongSelf(self);
        // 关闭弹窗
        [MWAlerter hideAlerterId:GCAlerterId_RoomListVC];
        // 创建房间
        UIViewController *createRoomVC = [GCRoomModuleService getCreateAudioRoomViewControllerWithFamilyId:self.chatVm.conversation.family.familyId];
        [self.viewController.navigationController pushViewController:createRoomVC animated:YES];
    } enterRoomHandler:^(int64_t roomId) {
//        StrongSelf(self);
        // 关闭弹窗
        [MWAlerter hideAlerterId:GCAlerterId_RoomListVC];
        // 进入语聊房
        [GCRoomModuleService enterAudioRoom:roomId mode:GCRoomModeFamily completion:nil];
    }];
    GCLog(@"pst语聊房控制器：%@",roomListVC);
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:roomListVC cornerRadius:24 height:428 - 34 + SafeArea_H toParentVc:self.viewController];
    maker.alerterId = GCAlerterId_RoomListVC;
    [MWAlerter alertMaker:maker];
    
    GCLog(@"pst语聊房MWAlerterMaker：%@",maker);
    
    
}

/// 跳转好友详情页
- (void)showUserDetaiView:(GCUserModel *)user {
    if (!user) {
        return;
    }
    if (self.chatVm.conversation.conversationId == MWCache.globalConfig.helper.userId ||
        self.chatVm.conversation.conversationId == MWCache.globalConfig.secretary.userId) {
        return ;
    }
    UIViewController *userVc = [GCMineModuleService getUserInfoViewController:user.userId withFromType:(self.chatVm.conversation.type == GCConversationTypeChat)?GCUserDetailFromTypeSingleChat:GCUserDetailFromTypeGroupChat];
    [self.viewController.navigationController pushViewController:userVc animated:YES];
}

/// 亲密度弹窗
- (void)showIntymacyViewWithUser:(GCUserModel *)user {
   // QX9_GCIntimacyViewController_MY7 *intimacyVc = QX9_GCIntimacyViewController_MY7.new;
  //  intimacyVc.targetId = user.userId;
   // [self.viewController.navigationController pushViewController:intimacyVc animated:YES];
    [QX9_GCIntimacyAlertView_MY7 showAlertViewWithTargetId:user.userId];

}

/// 合成能量页面
- (void)showHotChatTaskVC{
    // 合成能量页面
    QX9_GCHotChatTaskViewController_MY7 *hotChatVc = QX9_GCHotChatTaskViewController_MY7.new;
    hotChatVc.conversation = self.chatVm.conversation;// 会话
    WeakSelf(self);
    hotChatVc.jump2VCHandler = ^(UIViewController * _Nonnull vc) {
        [weakself.viewController.navigationController pushViewController:vc animated:YES];
    };
    CGRect frame = [QX9_GCHotChatTaskViewController_MY7 calculateFrame];
    MWAlerter *alert = [MWAlerter alertChildVc:hotChatVc cornerRadius:14 height:frame.size.height toParentVc:self.viewController];
    // 关闭弹窗
    hotChatVc.closePageHandler = ^{
        [alert hide];
    };
}


/// 甜蜜互动tip
/// isShow:显示隐藏；
/// isMustShow:必须显示
- (void)showIntymacyTipViewWithIsShow:(BOOL)isShow isMustShow:(BOOL)isMustShow{
    BOOL finalIsShow = NO;
    if (isMustShow) {
        finalIsShow = YES;
    }
    else{
        if (isShow && !self.userTapHide) {
            finalIsShow = YES;
        }
    }
    WeakSelf(self);
    [QX9_GCChatIntimacyTipView_MY7 showIntimacyTipViewWithIsShow:finalIsShow inView:self.viewController.view unlockTaskBlock:^{
        // 合成能量页面
        [weakself showHotChatTaskVC];
        weakself.userTapHide = YES;
        [weakself.viewController.view endEditing:YES];
        
        
    }];
}
@end
