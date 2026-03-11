//
//  GCAudioRoomPresenter+RoomInfo.m
//  GCRoom
//
//  Created by alfie on 2022/4/2.
//

#import "GCAudioRoomPresenter+RoomInfo.h"
#import "GCAudioRoomPresenter+Message.h"
#import "QX9_GCCreateAudioRoomViewController_MY7.h"
#import "QX9_GCRoomAuctionedListViewController_MY7.h"

@implementation GCAudioRoomPresenter (RoomInfo)

#pragma mark - 弹出房间信息弹窗
/// 展示信息弹窗
- (void)showRoomInfoView {
    self.roomVm.mode == GCRoomModeFamily ? [self showFamilyInfoView] : [self showPlayRoomInfoView];
}

/// 显示家族语聊房的信息弹窗
- (void)showFamilyInfoView {
    QX9_GCAudioRoomInfoView_MY7 *infoView = [[QX9_GCAudioRoomInfoView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 306 + SafeArea_H))];
    infoView.backgroundColor = UIColor.whiteColor;
    infoView.delegate = self;
    [infoView attachData:self.roomVm];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:infoView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_RoomInfo;
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = UIColor.clearColor;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [[MWAlerter getAlerterId:GCAlerterId_RoomSetting] pushAlerterMaker:maker];
    self.roomInfo = infoView;
}

/// 显示娱乐语聊房的设置弹窗
- (void)showPlayRoomInfoView {
    // 是否是房主（房主才可 新增管理员 和 更改房间类型）
    QX9_GCAudioPlayRoomInfoView_MY7 *infoView;
    if (self.roomVm.room.ownerId == MWCache.user.userId) {
        infoView = [[QX9_GCAudioPlayRoomInfoView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 358 + SafeArea_H))];
    }
    else{
        // 扣除管理员入口的 40高度
        infoView = [[QX9_GCAudioPlayRoomInfoView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 358 - 40 - 40 + SafeArea_H))];
    }
    infoView.delegate = self;
    [infoView attachData:self.roomVm];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:infoView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_PlayRoomInfoSetting;
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = UIColor.clearColor;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [[MWAlerter getAlerterId:GCAlerterId_RoomSetting] pushAlerterMaker:maker];
    self.playRoomInfo = (QX9_GCAudioPlayRoomInfoView_MY7 *)infoView;
}


#pragma mark - GCAudioPlayRoomInfoViewDelegate
/// 娱乐房更新了房间信息回调
- (void)roomInfoView:(QX9_GCAudioPlayRoomInfoView_MY7 *)roomInfoView didUpdateRoomInfoType:(GCRoomInfoType)type value:(NSString *)value {
    switch (type) {
            // 房间名
        case GCRoomInfoTypeName: {
            self.roomVm.room.name = value;
        }
            break;
            // 私密模式
        case GCRoomInfoTypePermission: {
            self.roomVm.room.permission = value.integerValue;
        }
            break;
            // 上麦权限
        case GCRoomInfoTypeOnMicFree: {
            self.roomVm.room.micPermission = value.integerValue;
        }
            break;
            // 房间类型
        case GCRoomInfoTypeMode: {
            GCRoomMode mode = value.integerValue;
            if (self.roomVm.mode == mode) return;
            [self.roomVm updateRoomMode:mode];
            [self insertSystemTipMessage:[NSString stringWithFormat:@"房间模式已切换到%@",mode == GCRoomModeAuction ? @"关系拍拍": @"心动交友"]];
        }
            break;
            
        default:
            break;
    }
}


#pragma mark - GCAudioRoomInfoViewDelegate 房间信息
/// 点击房间名称
- (void)roomNameActionOnInfoView:(QX9_GCAudioRoomInfoView_MY7 *)infoView{
    QX9_GCAudioRoomNameSettingView_MY7 *roomView = [[QX9_GCAudioRoomNameSettingView_MY7 alloc] showEditRoomNameWithRooName:self.roomVm.room.name withFullBackgroundColor:UIColor.clearColor];
    roomView.delegate = self;
}

/// 点击权限
- (void)roomPerssionActionOnInfoView:(QX9_GCAudioRoomInfoView_MY7 *)infoView{
    WeakSelf(self);
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"房间权限" items:@[@"房间公开", @"仅家族可进"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        StrongSelf(self)
        GCRoomPermission perssion = index == 0 ? GCRoomPermissionOpen : GCRoomPermissionFamily;
        if (self.roomVm.room.permission != perssion) {
            [self requestUpdateWithPerssion:perssion];
        }
    }];
    maker.style.backgroundColor = nil;
    [[MWAlerter getAlerterId:GCAlerterId_RoomInfo] pushAlerterMaker:maker];
}

/// 点击房间背景
- (void)roomBackgroundImageActionOnInfoView:(QX9_GCAudioRoomInfoView_MY7 *)infoView {
    QX9_GCAudioRoomBackgroundSettingView_MY7 *roomBgSelectView = [[QX9_GCAudioRoomBackgroundSettingView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 174 + SafeArea_H))];
    roomBgSelectView.backgroundColor = UIColor.whiteColor;
    roomBgSelectView.delegate = self;
    [roomBgSelectView attachDataWithImageIndex:self.roomVm.room.backgroundImageId];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:roomBgSelectView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_RoomBackground;
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = nil;
    [[MWAlerter getAlerterId:GCAlerterId_RoomInfo] pushAlerterMaker:maker];
    WeakSelf(self);
    int64_t lastIndex = self.roomVm.room.backgroundImageId;
    maker.willHideHandle = ^(MWAlerter *alerter, MWAlerterHideReason reason) {
        StrongSelf(self);
        // 点击外部隐藏
        if (reason == MWAlerterHideReasonByOutsideClick) {
            if (lastIndex != self.roomVm.room.backgroundImageId) {
                [self updateLocalBgImageWithBgImageIndex:lastIndex];
            }
        }
    };
}


#pragma mark - 房间名代理 GCAudioRoomNameSettingViewDelegate
/** 点击保存 */
- (void)roomNameViewActionSaveWithView:(QX9_GCAudioRoomNameSettingView_MY7 *)view roomName:(NSString *)roomName{
    if (![self.roomVm.room.name isEqualToString:roomName]) {
        [self requestUPdateWithRoomName:roomName];
    }
}

#pragma mark - event
// 更新本地房间背景
-(void)updateLocalBgImageWithBgImageIndex:(NSInteger)bgImageIndex{
    self.roomVm.room.backgroundImageId = bgImageIndex;
    [self updateBackgroundImage];
    // 刷新列表
    [self.roomInfo attachData:self.roomVm];
}

#pragma mark - 背景选择代理 GCAudioRoomBackgroundSettingViewDelegate
/// 选中某张背景图片
- (void)backgroundSettingView:(QX9_GCAudioRoomBackgroundSettingView_MY7 *)backgroundSettingView didSelectedBackgroundImage:(NSString *)imageUrl imageIndex:(NSInteger)imageIndex originIndex:(NSInteger)originIndex{
    [self updateLocalBgImageWithBgImageIndex:imageIndex];
}

/// 更新背景图片(点击保存)
- (void)backgroundSettingView:(QX9_GCAudioRoomBackgroundSettingView_MY7 *)backgroundSettingView saveBackgroundImage:(NSString *)imageUrl imageIndex:(NSInteger)imageIndex originIndex:(NSInteger)originIndex{
    
    if (imageIndex != originIndex) {
        [self requestUpdateWithRoomBgIndex:imageIndex lastBgIndex:originIndex];
    }
    else{
        // 隐藏列表
        [MWAlerter hideAlerterId:GCAlerterId_RoomBackground];
    }
}


#pragma mark - 接口

// 更新房间名
-(void)requestUPdateWithRoomName:(NSString *)roomName{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                StrongSelf(self);
                self.roomVm.room.name = roomName;
                // 刷新列表
                [self.roomInfo attachData:self.roomVm];
            }
    }]updatName:roomName forRoom:self.roomVm.room.roomId mode:self.roomVm.mode];
}
// 更新房间权限
-(void)requestUpdateWithPerssion:(GCRoomPermission)perssion{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                StrongSelf(self);
                self.roomVm.room.permission = perssion;
                // 刷新列表
                [self.roomInfo attachData:self.roomVm];
            }
    }]updatPerssion:perssion forRoom:self.roomVm.room.roomId mode:self.roomVm.mode];
}

// 更新房间背景
-(void)requestUpdateWithRoomBgIndex:(NSInteger)roomBgIndex lastBgIndex:(NSInteger)lastBgIndex{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                StrongSelf(self);
                [self updateLocalBgImageWithBgImageIndex:roomBgIndex];
            }
            else{
                [self updateLocalBgImageWithBgImageIndex:lastBgIndex];
            }
        // 隐藏列表
        [MWAlerter hideAlerterId:GCAlerterId_RoomBackground];
    }]updatBackgroundImage:roomBgIndex forRoom:self.roomVm.room.roomId mode:self.roomVm.mode];
}


/// 清空房间成员的热度
- (void)clearMemberHot {
    for (GCRoomMicModel *mic in self.roomVm.mics) {
        mic.member.hot = 0;
    }
}
@end
