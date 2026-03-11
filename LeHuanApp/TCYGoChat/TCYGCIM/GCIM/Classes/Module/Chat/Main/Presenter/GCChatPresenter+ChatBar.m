//
//  GCChatPresenter+ChatBar.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "GCChatPresenter+ChatBar.h"
#import "GCChatPresenter+Message.h"
#import <MWUIKit/MWTransitionAnimator.h>
#import <YYCategories/UIScrollView+YYAdd.h>
#import <GCPublic/QX9_GCFileTool_MY7.h>
#import <GCPublic/GCRtcInfo.h>
#import <GCPublic/GCDataSource.h>
#import <GCGift/QX9_GCChatGiftView_MY7.h>
#import <GCGift/GCShitiGiftView.h>
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/GoChat.h>
#import "QX9_GCSummonAirDropView_MY7.h"
#import "MWAlerter+IM.h"
#import <GCGift/QX9_GCSendRedPacketView_MY7.h>
#import "QX9_GCFamilyViewController_MY7.h"
#import "GCChatPresenter+Activity.h"
#import <GCPublic/QX9_GCAlertHeaderView_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "QX9_GCWishH5View_MY7.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCApplicationProxy.h"

static BOOL fen;

@implementation GCChatPresenter (ChatBar)

#pragma mark - GCChatBarDelegate
/// ChatBar状态改变
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar didChangeStatus:(GCChatBarStatus)status {
    // tableView定位到最下方
    if (self.chatVm.data.count > 0) {
        if ([self.tableView numberOfRowsInSection:0] > 0) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.tableView numberOfRowsInSection:0]-1) inSection:0];
            [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }
    }
}

/// chatBar高度变化
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar didChangeFrame:(CGRect)frame {

    self.tableView.height = self.chatVm.chat_H - self.chatVm.chat_navi_H - self.chatBar.chatBar_H-self.chatVm.chat_report_H;
    
    if (self.comboView) {
        self.comboView.y = self.tableView.maxY - 74 -18;
    }

    if (self.chatVm.data.count > 0 && (chatBar.chatBarStatus == GCChatBarStatusKeyboard || chatBar.chatBarStatus == GCChatBarStatusEmoji)) {
//        [self.tableView scrollToBottomAnimated:YES];
        if ([self.tableView numberOfRowsInSection:0] > 0) {
            NSIndexPath *indexPath = [NSIndexPath indexPathForRow:([self.tableView numberOfRowsInSection:0]-1) inSection:0];
            [self.tableView scrollToRowAtIndexPath:indexPath atScrollPosition:UITableViewScrollPositionBottom animated:YES];
        }

    }
    
    //更新位置
    [self updateFloatVipImg];
}

NSInteger m_intTimeForLimitSend = 0;//限制发送
/// 发送文本消息
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar sendTextMessage:(NSString *)text {
    NSInteger nowTime = [GCModuleService serverTimestamp];
    NSInteger leftTime = nowTime - m_intTimeForLimitSend;
    
    if (leftTime <= 800) {
        return ;
    }
    m_intTimeForLimitSend = nowTime;

    [self sendTextMessage:text];
}

/// 发送语音消息
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar sendVoiceMessage:(NSString *)filePath duration:(int)duration {
    [self sendVoiceMessage:filePath duration:duration];
}

/// 点击红包
- (void)redPacketActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    self.chatBar.chatBarStatus = GCChatBarStatusNormal;
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    }
    [QX9_GCSendRedPacketView_MY7 showWithType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId inView:self.viewController.view complete:^(BOOL isSuccess) {
    }];
}

/// 点击礼物按钮
- (void)giftActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    self.chatBar.chatBarStatus = GCChatBarStatusNormal;
    NSString *action;
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        action = GCTrack_qxapp_GroupMessageDetail_module_show;
    } else if (self.chatVm.conversation.type == GCConversationTypeChat) {
        action = GCTrack_qxapp_MessageDetail_module_show;
    }
    if (action) {
    }

    [GCGiftModuleService showWithReciverId:self.chatVm.conversation.conversationId conversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type roomId:0 familyMembers:self.chatVm.conversation.family.members inView:self.viewController.view];
}
- (void)giftActionOnShitiBarChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    self.chatBar.chatBarStatus = GCChatBarStatusNormal;
    NSString *action;
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
        action = GCTrack_qxapp_GroupMessageDetail_module_show;
    } else if (self.chatVm.conversation.type == GCConversationTypeChat) {
        action = GCTrack_qxapp_MessageDetail_module_show;
    }
    if (action) {
    }

    [GCGiftModuleService showWithReciverId:self.chatVm.conversation.conversationId conversationId:self.chatVm.conversation.conversationId conversationType:self.chatVm.conversation.type roomId:1 familyMembers:self.chatVm.conversation.family.members inView:self.viewController.view];
}

/// 点击常用语按钮
- (void)commonExpressionActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    QX9_GCCommonExpressionViewController_MY7 *commonExpressionVc = QX9_GCCommonExpressionViewController_MY7.new;
    commonExpressionVc.delegate = self;
    [self.viewController.navigationController pushViewController:commonExpressionVc animated:YES];
}

/// 点击实物语按钮
- (void)shiwuActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    self.chatBar.chatBarStatus = GCChatBarStatusNormal;
    
    
    NSDictionary *ext = @{@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_panel_click rtcExt:ext targetId:chatBar.chatVm.conversation.user.userId];
    
    // 创建实物好礼视图
    GCShitiGiftView *shitiGiftView = [[GCShitiGiftView alloc] init];
    
    // 展示视图
    [shitiGiftView showInView:self.viewController.view];
}

/// 点击问答按钮
- (void)questionAnswerActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    [self sendQAQuestionMessage];
}

//打开心愿H5
-(void)wishActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar{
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
    NSDictionary *ext = @{@"entranceType":@(3)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_wishlist_panel_entrance_click rtcExt:ext targetId:chatBar.chatVm.conversation.user.userId];
    self.chatBar.chatBarStatus = GCChatBarStatusNormal;
    NSString *wishurl = [QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeWish uid:self.chatVm.conversation.user.userId wish_tab:wish_tab];
    if (wishurl.length && self.viewController) {
        [QX9_GCWishH5View_MY7 showWithUrl:wishurl inView:self.viewController.view];
    }
}

/// 点击音视频按钮
- (void)rtcActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    [self endEditing];
    int64_t remoteId = GCRtcModuleService.remoteId;
    // 如果当前会话就是正在通话的对象，直接弹出
    if (remoteId == self.chatVm.conversation.conversationId) {
        [GCRtcModuleService startCallWithType:GCRtcModuleService.callType remoteUserId:remoteId entrance:(GCRtcEntranceChatBar) rtcInfo:nil completion:nil];
        return;
    }
    // 如果当前会话不是正在通话的对象，则提示
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;
    GCUserModel *user = MWCache.user;
    // 被封禁提示
    if (user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }
    // 过滤非单聊
    if (self.chatVm.conversation.type != GCConversationTypeChat) return;
    // 请求通话信息
    WeakSelf(self);
    [[[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        // 展示音视频的弹窗
        GCRtcInfo *data = response.data;
        NSMutableArray *titles = NSMutableArray.array;
        // 判断视频开关是否开启
        BOOL videoRtcSwitch = MWCache.globalConfig.videoRtcSwitch;
        if (videoRtcSwitch) [titles addObject:data.videoAlertTitle];
        [titles addObject:data.audioAlertTitle];
        MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"更多" items:titles itemAction:^(MWAlerter *alerter, NSInteger index) {
            // 已经注销toast
            if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
                MWToast.showMsg(GCKey_AccountRevokedTip);
                return;
            }
            
            BOOL isVideoIndex = (videoRtcSwitch && index == 0);
            // 埋点
            if (MWCache.user.ut == GCUserTypeMember) {
            }
            else{
            }
            
            // 邀请音视频通话
            if (user.ut == GCUserTypeMember) {
                [self sendRtcInviteMessage:isVideoIndex ? GCCallTypeVideo : GCCallTypeAudio];
                return;
            }
            // 发起音视频通话
            [GCRtcModuleService startCallWithType:isVideoIndex ? GCCallTypeVideo : GCCallTypeAudio remoteUserId:weakself.chatVm.conversation.conversationId entrance:(GCRtcEntranceChatBar) rtcInfo:data completion:^(MWResponseModel *response) {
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
        }];
        // 女性用户展示美颜入口
        if (user.gender == GCGenderTypeFemale) {
            QX9_GCAlertHeaderView_MY7 *headerView = [[QX9_GCAlertHeaderView_MY7 alloc] initWithBackgroundImage:[[GCIMModuleService imageNamed:@"im_chat_chatBar_rtc_beauty"] resizableImageWithCapInsets:(UIEdgeInsetsMake(30, 200, 29, 174))] btnImae:UIImage.new btnAction:^(QX9_GCAlertHeaderView_MY7 *headerView) {
                if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
                    [[[weakself.api makeCompletionHandler:^(MWResponseModel *response) {
                        UIViewController *vc = GCRtcModuleService.getBeautySettingViewController;
                        [weakself.viewController.navigationController pushViewController:vc animated:YES];
                    }] makeHudOption:(MWProgressHudOptionAll)] getUserSetting];
                }

            }];
            maker.style.headerView = headerView;
        }
        maker.superView = weakself.viewController.view;
        maker.style.backgroundColor = nil;
        [MWAlerter alertMaker:maker];
    }] makeHudOption:(MWProgressHudOptionAll)] makeDataClass:GCRtcInfo.class] getRtcInfo:self.chatVm.conversation.conversationId];
}

/// 点击空投按钮
- (void)airDropActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    }
    self.chatBar.chatBarStatus = GCChatBarStatusNormal;
    [QX9_GCSummonAirDropView_MY7 showInVC:self.viewController groupId:self.chatVm.conversation.conversationId];
}

/// 单击更多按钮
- (void)moreActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    
    NSString *buttonName = self.chatBar.chatBarStatus == GCChatBarStatusNormal ? @"展开更多": @"关闭更多";
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat) {
    }
    else if (self.chatVm.conversation.type == GCConversationTypeChat){
    }
    // 群聊 如果未更新数据成功，需要再请求一次接口
    if (self.chatVm.conversation.type == GCConversationTypeGroupChat &&  !self.chatVm.chatBarModel.isUpdateSuccess) {
        __weak typeof(self) weakSelf = self;
        [[[[self.api makeDataClass:QX9_GCChatActivityModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
            
            if (response.isSuccess) {
                weakSelf.chatVm.chatBarModel.isUpdateSuccess = YES;
                [weakSelf.chatVm updateChatBarMoreItems:response.data];
            }
            weakSelf.chatBar.chatBarStatus = weakSelf.chatBar.chatBarStatus == GCChatBarStatusMore ? GCChatBarStatusNormal : GCChatBarStatusMore;
            
        }] makeDataKeyPath:@"data.items"] getFamilyActivityList:GCActivityJumpTypeNone];
        return;
    }
    // 单聊 直接弹出
    self.chatBar.chatBarStatus = self.chatBar.chatBarStatus == GCChatBarStatusMore ? GCChatBarStatusNormal : GCChatBarStatusMore;
}

/// 单聊 - 点击更多 - 家族邀请
- (void)familyInviteActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    
}

/// 单聊 - 点击更多 - 守护他
- (void)guideActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    WeakSelf(self);
    // 守护天使信息接口
    [[[[self.viewController.api makeHudOption:MWProgressHudOptionAll] makeDataClass:GCGuardianModel.class] makeCompletionHandler:^(MWResponseModel *response) {

        GCGuardianModel *guardianModel = response.data;
        // 提升亲密度
        if (guardianModel.user.userId == MWCache.user.userId && MWCache.user.userId > 0) {

            [MWAlerter alertIMGuardWithChatUser:weakself.chatVm.conversation.user guardianModel:guardianModel conditionModel:nil bunttonAction:^(NSInteger index) {
                // 提升亲密度
                // 礼物列表
                UIViewController * vc = [GCGiftModuleService getGiftStoreViewControllerWithUserId:weakself.chatVm.conversation.user.userId sendCompletion:^(GCGiftModel *model, NSUInteger count) {
                    GCLog(@"送礼物");
                    // 需要返回聊天页面
                    UIViewController *tempVC = [GoChat currentVc];
                    [tempVC.navigationController popViewControllerAnimated:YES];
                }];
                [weakself.viewController.navigationController pushViewController:vc animated:YES];
            }];
        }
        // 成为守护天使
        else{
            // 成功守护天使的条件
            [[[[weakself.viewController.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCGuardianBecomeConditionModel.class] makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    GCLog(@"成为守护天使条件返回金币数");
                    GCGuardianBecomeConditionModel *conditionModel = response.data;
                    [MWAlerter alertIMGuardWithChatUser:weakself.chatVm.conversation.user guardianModel:guardianModel conditionModel:conditionModel bunttonAction:^(NSInteger index) {
                        // 守护她/他
                        // 请求成为守护天使接口
                        [[weakself.viewController.view.api makeCompletionHandler:^(MWResponseModel *response) {
                            if (response.isSuccess) {
                                MWToast.showMsg([NSString stringWithFormat:@"恭喜，你已成为%@的守护天使",self.chatVm.conversation.user.nickname]);
                            }
                            else{
                                // 余额不足
                                if (response.code == GCResponseCodeFailedLackCoin ||
                                    response.code == GCResponseCodeFailedLackCoinTotal) {
                                    [MWAlerter alertBalanceNotEnoughWithFrontPage:@"购买守护" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
                                } else {
                                    MWToast.showMsg(response.msg);
                                }
                            }
                        }] getGuardianBecomeWithUserId:weakself.chatVm.conversation.user.userId];
                    }];
                }
            }]getGuardianBecomeConditionWithUserId:weakself.chatVm.conversation.user.userId];
        }
    }]getGuardianInfoWithUserId:self.chatVm.conversation.user.userId];
}

/// 单聊- 点击更多 - 赠送贵族
- (void)presentNobelActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    int64_t nobleId = self.chatVm.conversation.user.noble.nobleId;
    if (nobleId < 1) nobleId = 1;
    [self.viewController.navigationController pushViewController:[GCMineModuleService getNobleViewControllerWithNobleId:nobleId isSendMode:YES targetUserId:self.chatVm.conversation.conversationId] animated:YES];

}

/// 群聊 - 点击更多 - 骰子
- (void)diceActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    int randValue = arc4random_uniform(6);
    [self sendDiceMessage:randValue+1];

}

/// 群聊 - 点击更多 - 猜拳
- (void)fingerGuessingActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    int randValue = arc4random_uniform(3);
    [self sendFingerGuessingMessage:randValue+1];
    
}

/// 群聊 - 点击更多 - 活动
- (void)chatBar:(QX9_GCChatBar_MY7 *)chatBar didSelectedActivityItem:(GCChatBarMoreItem *)item {
    [self didSelectedActivityAction:item.activity];
    
}

/// 点击图片按钮
- (void)imageActionOnChatBar:(QX9_GCChatBar_MY7 *)chatBar {
    if (MWCache.user.isBanned) {
        MWToast.showMsg(GCKey_BannedTip);
        return;
    }
    
    UIFont *titleFont = [UIFont systemFontOfSize:16 weight:UIFontWeightRegular];

    // 1) 文字
    NSMutableAttributedString *burnTitle =
        [[NSMutableAttributedString alloc] initWithString:@"图片（阅后即焚）  "
                                               attributes:@{
                                                   NSFontAttributeName: titleFont,
                                                   NSForegroundColorAttributeName: UIColor.labelColor
                                               }];

    // 2) 图片（把你的闪电图标放到 Assets，并替换名字）
    UIImage *icon = [GCIMModuleService imageNamed:@"im_chat_xin_fen"]; // 也可配 template 并设置 tintColor
    NSTextAttachment *attach = [NSTextAttachment new];
    attach.image = icon;

    // 让图标与文字等高并轻微下沉对齐基线
    attach.bounds = CGRectMake(0, -2,
                               16, 16);
    [burnTitle appendAttributedString:[NSAttributedString attributedStringWithAttachment:attach]];

    // 3) 组装 items
    NSArray *items = (self.chatVm.conversation.type == GCConversationTypeChat)
        ? @[burnTitle, @"图片", @"小视频"]
        : @[@"图片"];
    
//    NSArray *items = self.chatVm.conversation.type == GCConversationTypeChat ? @[@"图片（阅后即焚）",@"图片",@"小视频"] : @[@"图片"];
    
    WeakSelf(self);
    [MWAlerter alertSheetTitle:@"更多" items:items itemAction:^(MWAlerter *alerter, NSInteger index) {
        
        if (index == 0) {
            NSString *str = @"图片（阅后即焚）";
            if (weakself.chatVm.conversation.type == GCConversationTypeChat) {
            }
            // 已经注销toast
            if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
                MWToast.showMsg(GCKey_AccountRevokedTip);
                return;
            }
            [self pickImageFen];
            return;
        }
        if (index == 1) {
            NSString *str = @"图片";
            if (weakself.chatVm.conversation.type == GCConversationTypeChat) {
            }
            // 已经注销toast
            if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
                MWToast.showMsg(GCKey_AccountRevokedTip);
                return;
            }
            [self pickImage];
            return;
        }
        if (index == 2) {
            NSString *str = @"视频";
            if (weakself.chatVm.conversation.type == GCConversationTypeChat) {
            }
            // 已经注销toast
            if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
                MWToast.showMsg(GCKey_AccountRevokedTip);
                return;
            }
            [self tackVideoAction];
            return;
        }
//        NSString *str = @"图片";
//        if (index == 1) str = @"视频";
//        if (weakself.chatVm.conversation.type == GCConversationTypeChat) {
//        }
//        // 已经注销toast
//        if (self.chatVm.conversation.user.revoked == GCAccountRevokedStatusRevoked) {
//            MWToast.showMsg(GCKey_AccountRevokedTip);
//            return;
//        }
//        
//        index ? [self tackVideoAction] : [self pickImage];
    }];
}


#pragma mark - 相册
/// 选择图片
- (void)pickImage {
    fen = NO;
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowPreview = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.viewController presentViewController:imagePickerController animated:YES completion:nil];
    }];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcStart) name:GCNotification_RtcCallStart object:nil];
}

- (void)pickImageFen {
    fen = YES;
    [GCModuleService getImagePickerWithSelectMaxCount:1 delegate:self completion:^(TZImagePickerController * _Nullable imagePickerController) {
        if (!imagePickerController) {
            return;
        }
        imagePickerController.allowPickingVideo = NO;
        imagePickerController.maxImagesCount = 1;
        imagePickerController.allowPreview = NO;
        imagePickerController.modalPresentationStyle = UIModalPresentationFullScreen;
        [self.viewController presentViewController:imagePickerController animated:YES completion:nil];
    }];
    
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcStart) name:GCNotification_RtcCallStart object:nil];
}


- (void)rtcStart {
    if ([[GoChat currentVc].navigationController isKindOfClass:TZImagePickerController.class]) {
        [[GoChat currentVc].navigationController dismissViewControllerAnimated:NO completion:nil];
    }
    if ([[GoChat currentVc].navigationController isKindOfClass:UIImagePickerController.class]) {
        [[GoChat currentVc].navigationController dismissViewControllerAnimated:NO completion:^{
            [self rtcStart];
        }];
    }

//    if (self.imagePickerController) {
//        [self.imagePickerController dismissViewControllerAnimated:NO completion:nil];
//    }
}

/// TZImagePickerControllerDelegate - 选择完图片
- (void)imagePickerController:(TZImagePickerController *)picker didFinishPickingPhotos:(NSArray<UIImage *> *)photos sourceAssets:(NSArray *)assets isSelectOriginalPhoto:(BOOL)isSelectOriginalPhoto infos:(NSArray<NSDictionary *> *)infos {
    if (fen == YES) {
        NSLog(@"阅后即焚");
        WeakSelf(self);
        for (int i = 0; i < assets.count; i++) {
            PHAsset *asset = assets[i];
            [QX9_GCFileTool_MY7 writePHAsset:asset completion:^(NSString *path, UIImage *image, NSData *imageData, AVURLAsset *avasset, NSError *error) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!error) {
                        if (asset.mediaType == PHAssetMediaTypeImage) {
                            [weakself endEditing];
                            NSString *relativePath = [QX9_GCFileTool_MY7 relativePathForUrl:path];
                            [SDImageCache.sharedImageCache storeImage:image forKey:relativePath completion:nil];
                            [weakself sendImageFenMessage:relativePath size:image.size fileLength:imageData.length original:isSelectOriginalPhoto];
                        }
                    }
                });
            }];
        }
        
    }else{
        WeakSelf(self);
        for (int i = 0; i < assets.count; i++) {
            PHAsset *asset = assets[i];
            [QX9_GCFileTool_MY7 writePHAsset:asset completion:^(NSString *path, UIImage *image, NSData *imageData, AVURLAsset *avasset, NSError *error) {
                dispatch_async(dispatch_get_main_queue(), ^{
                    if (!error) {
                        if (asset.mediaType == PHAssetMediaTypeImage) {
                            [weakself endEditing];
                            NSString *relativePath = [QX9_GCFileTool_MY7 relativePathForUrl:path];
                            [SDImageCache.sharedImageCache storeImage:image forKey:relativePath completion:nil];
                            [weakself sendImageMessage:relativePath size:image.size fileLength:imageData.length original:isSelectOriginalPhoto];
                        }
                    }
                });
            }];
        }
    }
}

#pragma mark - 拍摄视频
- (void)tackVideoAction {
    if ([GCRtcModuleService tipRtcIfHasCall:YES]) return;

    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Camera];
    if (!permission) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Camera completion:^(BOOL granted, BOOL firstTime) {
            if (!granted) {
                
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的相机。点击“设置”前往系统设置允许%@访问您的相机",kAppName,kAppName];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:YES];
            }
        }];
        return;
    }
    BOOL permissionMic = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Microphone];
    if (!permissionMic) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Microphone completion:^(BOOL granted, BOOL firstTime) {
            if (!granted) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的麦克风。点击“设置”前往系统设置允许%@访问您的麦克风",kAppName,kAppName];
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:YES];
            }
        }];
        return;
    }

    QX9_GCChatCameraViewController_MY7 *vc = [[QX9_GCChatCameraViewController_MY7 alloc] init];
    vc.delegate = self;
    GCNavigationController *nav = [[GCNavigationController alloc] initWithRootViewController:vc];
    [self.viewController presentViewController:nav animated:YES completion:nil];
//    [self.viewController.navigationController pushViewController:vc animated:YES];
}

/// GCChatCameraViewControllerDelegate 拍摄结束
- (void)takeVideoDidSuccess:(NSString *)filePath thumImg:(NSString *)thumUrl duration:(NSTimeInterval)duration size:(CGSize)size fileLength:(NSInteger)fileLength {
    [self sendVideoMessage:filePath coverUrl:thumUrl size:size fileLength:fileLength duration:duration];
}


#pragma mark - GCCommonExpressionViewControllerDelegate 选中常用语
- (void)commonExpressionVc:(QX9_GCCommonExpressionViewController_MY7 *)commonExpressionVc didSelectedCommonExpression:(NSString *)commonExpression {
    NSString *string = [commonExpression stringByTrimmingCharactersInSet:NSCharacterSet.whitespaceAndNewlineCharacterSet];
    if (!string.length) {
        MWToast.showMsg(@"请输入内容");
        return;
    };

    // 构造消息
    GCMessageContent *content = [GCMessageContent contentWithText:commonExpression];
    content.top = NO;
    GCMessage *message = [GCMessage sendMessageWithConversationType:self.chatVm.conversation.type conversationId:self.chatVm.conversation.conversationId content:content];
    message.source = GCMessageSource_Comm;
    // 发送消息
    [self sendMessage:message progress:nil];

}


#pragma mark - 更新更多面板
- (void)updateMoreView {
    // 单聊，更新守护性别
    if (self.chatVm.conversation.type == GCConversationTypeChat) {
        [self.chatVm updateChatBarMoreItems:nil];
    }
    [self.chatBar updateMoreView];
}


- (void)showVideoCardTips
{
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self videoTipsCardView:@"视频体验卡可免费通话60s" appdendView:self.chatBar.barHeaderView.imageBtn withSuperView:self.viewController.view];
    });
}

- (UIView *)videoTipsCardView:(NSString *)text
                  appdendView:(UIView *)appdendView
                withSuperView:(UIView *)superView
{
    CGFloat bgView_H = 39;
    CGFloat arrow_H = 8;
    
    CGFloat container_H = bgView_H +arrow_H;
    CGFloat container_W = 204;
    
    [appdendView layoutIfNeeded];
    
    UIView *windowView = superView;
    //UIView *windowView = self.chatVm;
    
    CGRect appdendRect = [appdendView.superview convertRect:appdendView.frame toView:windowView];
    
    CGFloat container_Y = CGRectGetMinY(appdendRect) -container_H - 10;
    CGFloat container_X = 60;


    
    UIView *container = UIView.new;
    container.backgroundColor = [UIColor clearColor];
    container.frame = CGRectMake(container_X, container_Y, container_W, container_H);
    [windowView addSubview:container];
    
    //im_tips_icon im_tips_arrow
    UIImageView *bgImgV = UIImageView.new;
    bgImgV.userInteractionEnabled = YES;
    bgImgV.frame = CGRectMake(0, 0, container_W, bgView_H);
    bgImgV.image = [GCIMModuleService imageNamed:@"im_tips_bg"];
    [container addSubview:bgImgV];
    
    UILabel *tipsLabel = UILabel.new;
    [bgImgV addSubview:tipsLabel];
    tipsLabel.font = GCFont(12);
    tipsLabel.textColor = [UIColor whiteColor];
    tipsLabel.text = text;
    [tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(bgImgV.mas_centerY);
        make.left.equalTo(container.mas_left).offset(5);
        make.height.equalTo(@(20));
    }];
    
    UIImageView *cardImgV = UIImageView.new;
    cardImgV.userInteractionEnabled = YES;
    [bgImgV addSubview:cardImgV];
    cardImgV.image = [GCIMModuleService imageNamed:@"im_tips_icon"];
    [cardImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(bgImgV.mas_top);
        make.right.equalTo(bgImgV.mas_right).offset(0);
        make.height.equalTo(@(bgView_H));
        make.width.equalTo(@(52));
    }];
    
    UIImageView *arrowImg = UIImageView.new;
    arrowImg.userInteractionEnabled = YES;
    arrowImg.image = [GCIMModuleService imageNamed:@"im_tips_arrow"];
    [container addSubview:arrowImg];
    
    CGFloat arrowImg_centerX = appdendRect.size.width*2+appdendRect.size.width/2.0f - container_X;
    
    [arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(container.mas_top).offset(bgView_H-0.5);
        //make.right.equalTo(container.mas_right).offset(-15);
        make.centerX.equalTo(container.mas_left).offset(arrowImg_centerX);
        make.height.equalTo(@(8));
        make.width.equalTo(@(11));
    }];
    
    UITapGestureRecognizer *coverTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(hiddenTips:)];
    [container addGestureRecognizer:coverTap];
    
    return container;
    
}


- (void)hiddenTips:(UITapGestureRecognizer *)tapGes
{
    UIView *container = tapGes.view;
    [container removeFromSuperview];
    container = nil;
}


@end
