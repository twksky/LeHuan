//
//  GCIMModuleService+Extension.m
//  GCIM
//
//  Created by alfie on 2022/1/12.
//

#import "GCIMModuleService+Extension.h"
#import "QX9_GCIMViewController_MY7.h"
#import "QX9_GCFamilyViewController_MY7.h"
#import "QX9_GCIMDebugViewController_MY7.h"
#import "QX9_GCChatViewController_MY7.h"

#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDatabase.h>
#import <GCPublic/GCFamilyDetailModel.h>

#import "QX9_GCChatSquareViewController_MY7.h"
#import "QX9_GCChatRoomDetaillViewController_MY7.h"

#import "QX9_GCFamilyRecommendUtil_MY7.h"

#import "QX9_GCSettingRemarkNameController_MY7.h"

#import "QX9_GCMessageForwardViewController_MY7.h"

#import "QX9_GCCreateFamilyAuthViewController_MY7.h"
#import "QX9_GCChatSettingViewController_MY7.h"

#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation TCYGCIMModuleService (Extension)

/// 获取IM消息控制器
+ (UIViewController *)getIMViewController {
    return QX9_GCIMViewController_MY7.new;
}

+ (UIViewController *)getFamilyController {
    return QX9_GCFamilyViewController_MY7.new;
}

+ (UIViewController *)getGCIMDebugViewController {
    return QX9_GCIMDebugViewController_MY7.new;
}

+ (UIViewController *)getChatViewControllerWithUser:(GCUserModel *)user {
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithUser:user]];
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    return chatVc;
}

+ (UIViewController *)getChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:conversationId type:type]];
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    return chatVc;
}


+ (UIViewController *)getChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type rollChat:(GCUserRollChatItem *)rollChat {
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:conversationId type:type]];
    vm.rollChat = rollChat;
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    return chatVc;
}

// 通过微信（点击亲密度提升）进入
+ (UIViewController *)getChatViewControllerFromWeChatWithConversationId:(int64_t)conversationId{
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:conversationId type:GCConversationTypeChat]];
    vm.fromType = ChatViewFromType_WeChatAlert;
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    return chatVc;
}


// 通过爱神守护进
+ (UIViewController *)getChatViewControllerFromGuardAngelWithConversationId:(int64_t)conversationId{
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:conversationId type:GCConversationTypeChat]];
    vm.fromType = ChatViewFromType_GuardAngel;
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    return chatVc;
}

+ (void)enterChatViewControllerWithConversationId:(int64_t)conversationId type:(GCConversationType)type {
    switch (type) {
        case GCConversationTypeChat:
            [[GoChat currentVc].navigationController pushViewController:[GCIMModuleService getChatViewControllerWithConversationId:conversationId type:type] animated:YES];
            break;
        case GCConversationTypeGroupChat:
            [self enterFamilyChatWithFamilyId:conversationId];
            break;
            
        default:
            break;
    }
}

+ (void)enterFamilyChatWithFamilyId:(int64_t)familyId {
    MWToast *toast = MWToast.showHud();
    [[GCApi.new makeCompletionHandler:^(MWResponseModel *response) {
        if (response.code == GCResponseCodeFailed_FamilyDiss) {
            MWToast.showMsg(@"家族已不存在了哦");
        } else {
            GCFamilyDetailModel *detailModel = response.data;
            if (detailModel.info.inFamily) {///家族成员直接进
                GCConversation *conversation = [GCConversation conversationWithId:familyId type:GCConversationTypeGroupChat];
                conversation.family = detailModel.info;
                GCChatViewModel *vm = [GCChatViewModel modelWithConversation:conversation];
                QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
                chatVc.chatVm = vm;
                [[GoChat currentVc].navigationController pushViewController:chatVc animated:YES];
                [toast hide];
            } else {
                if (detailModel.permission.isPublic) {
                    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
                        GCConversation *conversation = [GCConversation conversationWithId:familyId type:GCConversationTypeGroupChat];
                        conversation.family = detailModel.info;
                        GCChatViewModel *vm = [GCChatViewModel modelWithConversation:conversation];
                        QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
                        chatVc.chatVm = vm;
                        [[GoChat currentVc].navigationController pushViewController:chatVc animated:YES];
                        [toast hide];
                    }] makeFailureHandler:^(MWResponseModel *response) {
                        MWToast.showMsg(response.msg);
                    }] enterFamilyChatWithFamilyId:familyId];
                } else {
                    MWToast.showMsg(@"暂时无法进入哦");
                }
            }
        }
    }] getFamilyInfoWithFamilyId:familyId];
}

+ (UIViewController *)getChatViewControllerWithIndexMsg:(GCMessage *)msg ConversationId:(int64_t)conversationId type:(GCConversationType)type  {
    GCChatViewModel *vm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:conversationId type:type]];
    if (msg) vm.indexMsg = msg;
    QX9_GCChatViewController_MY7 *chatVc = QX9_GCChatViewController_MY7.new;
    chatVc.chatVm = vm;
    return chatVc;
}


/// 好友seg页面
/// @param index 索引
+ (UIViewController *)getFriendViewControllerInIndex:(NSInteger)index {
    QX9_GCFriendViewController_MY7 *vc = [[QX9_GCFriendViewController_MY7 alloc] initWithDefaultIndex:index];
    vc.needShowNavBar = YES;
    return vc;
}

/// 获取聊天广场页面
+ (UIViewController *)getChatSquareViewController {
    
    UIViewController * vc = [QX9_GCChatSquareViewController_MY7 new];
    return vc;
}
/// 获取聊天室/家族 详情
/// @param roomId 家族id
+ (UIViewController *)getChatRoomDetaillViewControllerWithRoomId:(int64_t)roomId{
    return [[QX9_GCChatRoomDetaillViewController_MY7 alloc] initWithChatRoomId:roomId];
}

/// 是否处于聊天页面或会话页面
+ (BOOL)isInConversation {
    UIViewController *currentVc = GoChat.currentVc;
    if ([currentVc isKindOfClass:QX9_GCIMViewController_MY7.class]) return YES;
    return NO;
}

/// 推荐家族 弹窗
/// @param noDataBlk 无推荐数据回调
/// @param title 标题
/// @param des 描述
+ (void)alertFamilyRecommendNoDataBlk:(void(^)(void))noDataBlk title:(NSString *)title des:(NSString *)des {
    
    [QX9_GCFamilyRecommendUtil_MY7 showFamilyRecAlertNoDataBlk:noDataBlk title:title des:des];
    
}


/// 设置 备注名
/// @param user 用户
+ (UIViewController *)getRemarkNameViewControllerWithUser:(GCUserModel *)user {
    QX9_GCSettingRemarkNameController_MY7 *ctl = QX9_GCSettingRemarkNameController_MY7.new;
    ctl.user = user;
    return ctl;
}

/// 家族详情
+ (UIViewController *)getFamilyDetailViewControllerWithFamilyId:(int64_t)familyId {
    return [[QX9_GCChatRoomDetaillViewController_MY7 alloc] initWithChatRoomId:familyId];
}

/// 转发消息
/// @param msgContent 消息内容
/// @param fromCtl 上级ctl
+ (void)forwardMsgContent:(GCMessageContent *)msgContent fromCtl:(UIViewController *)fromCtl {
    QX9_GCMessageForwardViewController_MY7 *ctl = [QX9_GCMessageForwardViewController_MY7 new];
    ctl.forwardMsg = msgContent;
    WeakSelf(self);
    __weak typeof(fromCtl) weakfromCtl = fromCtl;
    ctl.selectUserOrFamilyHandler = ^(GCUserModel *user, GCFamilyModel *family) {
        GCConversationType type = GCConversationTypeChat;
        int64_t chatId = user.userId;
        if (family) {
            type = GCConversationTypeGroupChat;
            chatId = family.familyId;
        }
       GCMessage *message = [GCMessage sendMessageWithConversationType:type conversationId:chatId content:msgContent];
        [GCApi.new sendMessage:message progress:^(float progress) {
            
        } completion:^(MWResponseModel *response) {
           if (!response.isSuccess) {
               MWToast.showMsg(response.msg.length ? response.msg : @"发送失败");
           }
           [weakfromCtl.navigationController popViewControllerAnimated:YES];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                UIViewController *chatDetail = [weakself getChatViewControllerWithConversationId:chatId type:type];
                [weakfromCtl.navigationController pushViewController:chatDetail animated:YES];
            });
            [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
       }];
    };
    [fromCtl.navigationController pushViewController:ctl animated:YES];
}


+ (void)selectIMHomeVc
{
    UIViewController * tabItemVc = [[GoChat currentVc].navigationController.viewControllers firstObject];
    [tabItemVc.navigationController popToRootViewControllerAnimated:NO];
    
    [tabItemVc.tabBarController.tabBar setHidden:NO];
    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeChat;
    
    GCNavigationController * chatTabItemNav =(GCNavigationController *)[tabItemVc.tabBarController selectedViewController];
    UIViewController * chatTabItemVc = [chatTabItemNav.viewControllers firstObject];
    if ([chatTabItemVc isKindOfClass:[QX9_GCIMViewController_MY7 class]]) {
        QX9_GCIMViewController_MY7 * imVc = (QX9_GCIMViewController_MY7 *)chatTabItemVc;
        imVc.selectIndex = 0;
    }
    
}

/// 切换消息我的好友 对应的tab
/// @param index 二级索引
+ (void)selectTabFriendIndex:(NSInteger)index {
    
    UIViewController * tabItemVc = [[GoChat currentVc].navigationController.viewControllers firstObject];
    [tabItemVc.tabBarController.tabBar setHidden:NO];
    tabItemVc.tabBarController.selectedIndex = GCTabBarItemTypeChat;
    
    
    GCNavigationController * chatTabItemNav =(GCNavigationController *)[tabItemVc.tabBarController selectedViewController];
    UIViewController * chatTabItemVc = [chatTabItemNav.viewControllers firstObject];
    if ([chatTabItemVc isKindOfClass:[QX9_GCIMViewController_MY7 class]]) {
        QX9_GCIMViewController_MY7 * imVc = (QX9_GCIMViewController_MY7 *)chatTabItemVc;
       __block QX9_GCFriendViewController_MY7 * friendVc = [imVc getFriendVc];
        
        if (friendVc) {
            imVc.selectIndex = 1;
            [friendVc setDefaultIndex:index];
        } else {
            
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                imVc.selectIndex = 1;
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.4 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    friendVc = [imVc getFriendVc];
                    [friendVc setDefaultIndex:index];
                });
            });
        }
       
    }
}


#pragma mark - 转发消息
+ (void)forwardMessage:(GCMessageContent *)msgContent currentConversation:(GCConversation *)currentConversation {
    UIViewController *currentVc = GoChat.currentVc;
    __block UINavigationController *nav = currentVc.navigationController;
    BOOL shouldDismiss = [nav.childViewControllers.firstObject isKindOfClass:AFBrowserViewController.class];
    QX9_GCMessageForwardViewController_MY7 *ctl = [[QX9_GCMessageForwardViewController_MY7 alloc] init];
    ctl.forwardMsg = msgContent;
    ctl.selectUserOrFamilyHandler = ^(GCUserModel *user, GCFamilyModel *family) {
        if (family.muteStatus == GCFamilyMemberMuteTypeMute && family.rmMuteTime < ServerTimestamp) {
            MWToast.showMsg(@"你已被禁言，暂不可发言");
            return;
        }
        
        if (family && family.status == GCFamilyStatusFreeze) {
            if (family.role == GCFamilyMemberRoleTypeLeader) {
                [GCReportModuleService requestFamilyFreedStatus:family.account familyId:family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                    
                }];
            } else {
                MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
            }
            return;
        }

        
        // 构造Conversation
        GCConversation *conversation;
        if (user) {
            conversation = [GCConversation conversationWithUser:user];
        } else if (family) {
            conversation = [GCConversation conversationWithId:family.familyId type:GCConversationTypeGroupChat];
            conversation.family = family;
        } else {
            return;
        }
            
        // 发送消息
        GCMessageContent *content = [msgContent.class yy_modelWithJSON:msgContent.yy_modelToJSONObject];
        content.top = NO; // 去除置顶
        GCMessage *message = [GCMessage sendMessageWithConversationType:conversation.type conversationId:conversation.conversationId content:content];
        GCLog(@"++message1.time = %lld", message.timestamp);
        [GCApi.new sendMessage:message progress:nil completion:nil];
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_DidReceivedChatMessage object:message];
        // 如果当前会话就是转发的会话，则直接pop回到当前会话
        if (conversation.conversationId == currentConversation.conversationId && conversation.type == currentConversation.type) {
            if (shouldDismiss) {
                [currentVc dismissViewControllerAnimated:NO completion:nil];
            } else {
                [GoChat.currentVc.navigationController popViewControllerAnimated:YES];
            }
        } else {
            if (currentConversation) {
                UIViewController *ctl = [GCIMModuleService getChatViewControllerWithConversationId:conversation.conversationId type:conversation.type];

                // 如果当前会话不同于转发会话，则pop到根控制器后再跳转
                if (shouldDismiss) {
                    [currentVc dismissViewControllerAnimated:NO completion:nil];
                    UITabBarController *tabBarController =  (UITabBarController   *)(UIApplication.sharedApplication.delegate.window.rootViewController);
                    nav = tabBarController.selectedViewController;
                    [nav popToRootViewControllerAnimated:NO];
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [nav pushViewController:ctl animated:YES];
                    });

                } else {
                    [nav popToRootViewControllerAnimated:YES];
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [nav pushViewController:ctl animated:YES];
                    });
                }
            } else {
                // 如果当前没有会话，则Pop后直接跳转
                UIViewController *ctl = [GCIMModuleService getChatViewControllerWithConversationId:conversation.conversationId type:conversation.type];
                if (shouldDismiss) {
                    [currentVc dismissViewControllerAnimated:NO completion:nil];
                    UITabBarController *tabBarController =  (UITabBarController   *)(UIApplication.sharedApplication.delegate.window.rootViewController);
                    nav = tabBarController.selectedViewController;
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [nav pushViewController:ctl animated:YES];
                    });
                } else {
                    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.01 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                        [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
                    });
                }
            }
        }
    };
    [nav pushViewController:ctl animated:YES];
}

/// 获取语聊房转发消息选择对象控制器
/// @param isPlayRoom 是否为娱乐房
/// @param selectUserOrFamilyHandler 回调
+ (UIViewController *)getMessageForwardVCForAudioRoomInvite:(BOOL)isPlayRoom selectUserOrFamilyHandler:(void(^)(GCUserModel *user,GCFamilyModel *family))selectUserOrFamilyHandler {
    QX9_GCMessageForwardViewController_MY7 *ctl = [[QX9_GCMessageForwardViewController_MY7 alloc] init];
    ctl.selectUserOrFamilyHandler = selectUserOrFamilyHandler;
    ctl.businessType = isPlayRoom ? GCForwardBusinessTypePlayRoomInvite : GCForwardBusinessTypeAudioRoomInvite;
    return ctl;
}

/// 获取家族管理控制器
/// @param familyId 家族id
+ (UIViewController *)getFamilySettingViewControllerWithFamilyId:(int64_t)familyId{
    QX9_GCChatSettingViewController_MY7 *vc = [[QX9_GCChatSettingViewController_MY7 alloc] initWithFamilyId:familyId];
    return vc;
}

/// 获取认证页面
/// @param createAuthType 认证类型
+ (UIViewController *)getAuthViewControllerWithCreateAuthType:(GCCreateAuthType)createAuthType{
    QX9_GCCreateFamilyAuthViewController_MY7 *vc = [QX9_GCCreateFamilyAuthViewController_MY7 new];
    vc.createAuthType = createAuthType;
    return vc;
}



#pragma mark - 发送消息
/// 音视频通话，对方设置免打扰，发送（先送个礼物吧）tips提示消息
+ (void)sendRtcMuteTipsMessageToRemoteUser:(int64_t)remoteUserId {
    [GCMessageFactory sendRtcMuteTipsMessageToRemoteUser:remoteUserId];
}

/// 发送被对方拉黑的tips提示消息
+ (void)sendBlockTipsMessageToUser:(int64_t)userId blockFromLocal:(BOOL)blockFromLocal {
    [GCMessageFactory sendBlockTipsMessageToUser:userId blockFromLocal:blockFromLocal];
}

/// 搭讪
+ (void)likeUser:(int64_t)userId {
    [[[GCApi.new makeSuccessHandler:^(MWResponseModel *response) {
        MWToast.showMsg(@"搭讪成功");
    }] makeFailureHandler:^(MWResponseModel *response) {
        // 注销用户
        if (response.code == GCResponseCodeAccountRevoked) {
            // 注销弹窗
            [MWAlerter alertTitle:@"用户已注销" msg:@"人海茫茫，有缘再见！" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:nil hideWhenTouchOutside:NO];
            return;
        }
        else if (response.code == GCResponseCodeFailedLackCoin ||
            response.code == GCResponseCodeFailedLackCoinTotal) {
            //余额不足
            [MWAlerter alertBalanceNotEnoughWithFrontPage: @"搭讪" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
        }
        MWToast.showMsg(response.msg);
        
    }] setHomeListLikeUserWithUserId:userId];
}


@end

#pragma clang diagnostic pop
