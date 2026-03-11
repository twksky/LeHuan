//
//  GCAudioRoomPresenter+Setting.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "GCAudioRoomPresenter+Setting.h"
#import "GCAudioRoomPresenter+RoomInfo.h"
#import "GCAudioRoomPresenter+Message.h"
#import "QX9_GCRoomInviteFriendViewController_MY7.h"

@implementation GCAudioRoomPresenter (Setting)

#pragma mark - 🌺🌺 设置
#pragma mark - 显示设置弹窗
- (void)showSettingView {
    // 计算高度
    NSArray *items = self.roomVm.settingItems;
    int lines = (int)(items.count / 4);
    if (items.count % 4 > 0) lines++;
    CGFloat height = 48 + 34 + lines * 80;
    QX9_GCAudioRoomSettingView_MY7 *settingView = [[QX9_GCAudioRoomSettingView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, height))];
    self.settingView = settingView;
    settingView.delegate = self;
    [settingView attachData:items mode:self.roomVm.mode];
    // 弹出
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:settingView alertOption:(MWAlerterOptionBottom) hideWhenTouchOutside:YES];
    maker.superView = self.viewController.view;
    maker.alerterId = GCAlerterId_RoomSetting;
    maker.level = GCViewLevel_AudioRoomSetting;
    maker.style.itemMargin = UIEdgeInsetsZero;
    maker.style.backgroundColor = nil;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
}


#pragma mark - GCAudioRoomSettingViewDelegate
/// 选中Item
- (void)roomSettingView:(QX9_GCAudioRoomSettingView_MY7 *)roomSettingView didSelectedItem:(QX9_GCRoomSettingItemModel_MY7 *)item {
    switch (item.type) {
            // 房间信息
        case GCRoomSettingItemTypeInfo:
            [self showRoomInfoView];
            break;
           
            // 邀请好友
        case GCRoomSettingItemTypeInviteFriend:
            [self inviteFriendAction];
            break;
            
            // 关闭特效
        case GCRoomSettingItemTypeCloseSpecialEffects:
            [self closeSpecialEffectsAction];
            break;
            
            // 关闭效果
        case GCRoomSettingItemTypeCloseEffects:
            [self closeEffectsAction];
            break;
            
            // 清空热度
        case GCRoomSettingItemTypeClearHot:
            [self clearHotAction];
            break;
            
        default:
            break;
    }
}

/// 邀请好友
- (void)inviteFriendAction {
    __weak typeof(self) weakSelf = self;
    UIViewController *inviteVc = [GCIMModuleService getMessageForwardVCForAudioRoomInvite:self.roomVm.mode != GCRoomModeFamily selectUserOrFamilyHandler:^(GCUserModel *user, GCFamilyModel *family) {
        if (user) {
            [weakSelf sendShareRoomMessage:user.userId conversationType:(GCConversationTypeChat)];
        } else {
            [weakSelf sendShareRoomMessage:family.familyId conversationType:(GCConversationTypeGroupChat)];
        }
    }];
    [self.viewController.navigationController pushViewController:inviteVc animated:YES];
}

/// 关闭特效
- (void)closeSpecialEffectsAction {
    BOOL audioRoomEffectEnable = !MWCache.audioRoomEffectEnable;
    MWCache.audioRoomEffectEnable = audioRoomEffectEnable;
    [MWAlerter hideAlerterId:GCAlerterId_RoomSetting];
    MWToast.showMsg(audioRoomEffectEnable ? @"特效已打开" : @"特效已关闭");
}

/// 关闭效果
- (void)closeEffectsAction {
    
}

/// 清空热度
- (void)clearHotAction {
    __weak typeof(self) weakSelf = self;
    // 弹窗确认
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"清空热度" msg:@"是否确认清空当前语聊房的麦上用户热度？" leftTitle:@"否" leftAction:nil rightTitle:@"是" rightAction:^(MWAlerter *alerter) {
        // 清空热度
        [[[weakSelf.viewController.api makeHudOption:(MWProgressHudOptionAll)] makeSuccessHandler:^(MWResponseModel *response) {
            // 清空成功，更新本地数据
//            weakSelf.roomVm.room.hot = 0;
            for (GCRoomMicModel *mic in weakSelf.roomVm.mics) {
                mic.member.hot = 0;
            }
            [MWAlerter hideAlerterId:GCAlerterId_RoomSetting];
            MWToast.showMsg(@"热度已清空");
        }] clearAudioRoomHot:weakSelf.roomVm.roomId mode:weakSelf.roomVm.mode];
    } hideWhenTouchOutside:YES];
    maker.style.backgroundColor = nil;
    [[MWAlerter getAlerterId:GCAlerterId_RoomSetting] pushAlerterMaker:maker];
}


#pragma mark - GCAudioRoomAnnouncementView 公告



@end
