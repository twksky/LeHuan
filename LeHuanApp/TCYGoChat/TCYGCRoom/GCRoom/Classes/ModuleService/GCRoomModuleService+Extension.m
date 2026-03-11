//
//  GCRoomModuleService+Extension.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "GCRoomModuleService+Extension.h"
#import "QX9_GCAudioRoomViewController_MY7.h"
#import "QX9_GCAudioRoomListViewController_MY7.h"
#import "QX9_GCRoomListHorizontalView_MY7.h"
#import "QX9_GCRoomModel_MY7.h"
#import "QX9_GCCreateAudioRoomViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCRoomMainViewController_MY7.h"
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"
#import "QX9_GCCreateAudioPlayRoomRootViewController_MY7.h"
#import "QX9_GCAudioRoomContainController_MY7.h"


#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wobjc-protocol-method-implementation"

@implementation GCRoomModuleService (Extension)

#pragma mark - 获取控制器
/// 保存房间控制器，避免被释放
static QX9_GCAudioRoomViewController_MY7 *CurrentRoomVc;
/// 当前语聊房控制器
+ (UIViewController *)currentRoomVc {
    return CurrentRoomVc;
}
+ (void)setCurrentRoomVc:(QX9_GCAudioRoomViewController_MY7 *)currentRoomVc {
    CurrentRoomVc = currentRoomVc;
}


/// 获取语聊房列表控制器
/// @param createRoomHandler 创建房间
/// @param enterRoomHandler 进入房间
/// @param familyId 家族id
+ (UIViewController *)getAudioRoomListViewControllerWithFamilyId:(int64_t)familyId createRoomHandler:(void (^)(void))createRoomHandler enterRoomHandler:(void(^)(int64_t roomId))enterRoomHandler{
    QX9_GCAudioRoomListViewController_MY7 *roomListVC = QX9_GCAudioRoomListViewController_MY7.new;
    roomListVC.familyId = familyId;
    roomListVC.createRoomActionHandler = ^{
        !createRoomHandler ?: createRoomHandler();
    };
    roomListVC.enterRoomActionHandler = ^(int64_t roomId) {
        !enterRoomHandler ?: enterRoomHandler(roomId);
    };
    roomListVC.familyId = familyId;
    return roomListVC;
}

+ (UIView *)getFamilyDetailRoomListView {
    return QX9_GCRoomListHorizontalView_MY7.new;
}

/// 获取语聊房创建房间
/// @param familyId 家族id
+ (UIViewController *)getCreateAudioRoomViewControllerWithFamilyId:(int64_t)familyId{
    QX9_GCCreateAudioRoomViewController_MY7 *vc = QX9_GCCreateAudioRoomViewController_MY7.new;
    vc.familyId = familyId;
    return vc;
}

/// 获取娱乐房控制器
+ (UIViewController *)getRoomViewController {
    return QX9_GCRoomMainViewController_MY7.new;
}

/// 获取语音娱乐房列表容器
+ (UIViewController *)getAudioRoomListContainController {
    return QX9_GCAudioRoomContainController_MY7.new;
}

#pragma mark - 跳转语聊房

+ (void)enterAudioRoom:(int64_t)roomId mode:(GCRoomMode)mode param:(NSDictionary *)param completion:(MWResponseBlock)completion {
    
    __block MWResponseModel *responseModel = MWResponseModel.new;
    responseModel.code = GCResponseCodeSuccess;
    // 如果当前所在房间就是要加入的房间，直接跳转
    if (CurrentRoomVc && CurrentRoomVc.roomId == roomId && CurrentRoomVc.mode == mode) {
        UINavigationController *navigationController = CurrentRoomVc.navigationController;
        if (!navigationController) {
            // 后台模式，直接从当前控制器跳转
            [GoChat.currentVc.navigationController pushViewController:CurrentRoomVc animated:YES];
        } else {
            // 避免重复跳转，先移除，后跳转
            NSMutableArray *childViewControllers = navigationController.childViewControllers.mutableCopy;
            if (childViewControllers.lastObject == CurrentRoomVc) {
                MWLog(@"-------------------------- 跳转语聊房错误，已经在当前语聊房中 --------------------------");
                return;
            }
            if ([childViewControllers containsObject:CurrentRoomVc]) {
                [childViewControllers removeObject:CurrentRoomVc];
                navigationController.viewControllers = childViewControllers;
            }
            [navigationController pushViewController:CurrentRoomVc animated:YES];
        }
        if (completion) completion(responseModel);
        return;
    }
    // 判断是否正在音视频通话中
    if (GCRtcModuleService.callType != GCCallTypeNone) {
        if (GCRtcModuleService.isAudioCallType) {
            // 语音通话
            MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:[NSString stringWithFormat:@"你当前正在%@，现在进入语聊房将断开连接",(GCRtcModuleService.callType == GCCallTypeAudioMatch ? @"语音速配匹配":@"语音聊天")] leftTitle:@"取消" leftAction:nil rightTitle:@"确认断开并进入" rightAction:^(MWAlerter *alerter) {
                [GCRtcModuleService endCall];
                [self enterAudioRoom:roomId mode:mode param:param completion:completion];
            } hideWhenTouchOutside:NO];
            maker.style.btnAxis = MWAlerterBtnConstraintAxisVerticalRight;
            maker.alerterId = GCAlerterId_RoomRtcBusyTip;
            [MWAlerter alertMaker:maker];
        } else {
            // 视频通话
            MWAlerterMaker *maker = [MWAlerterMaker alertTitle:@"提示" msg:[NSString stringWithFormat:@"你当前正在%@，现在进入语聊房将断开连接",(GCRtcModuleService.callType == GCCallTypeVideoMatch ? @"视频速配匹配":@"视频聊天")] leftTitle:@"取消" leftAction:nil rightTitle:@"确认断开并进入" rightAction:^(MWAlerter *alerter) {
                [GCRtcModuleService endCall];
                [self enterAudioRoom:roomId mode:mode param:param completion:completion];
            } hideWhenTouchOutside:NO];
            maker.alerterId = GCAlerterId_RoomRtcBusyTip;
            maker.style.btnAxis = MWAlerterBtnConstraintAxisVerticalRight;
            [MWAlerter alertMaker:maker];
        }
    }
    // 请求当前所在房间
    [[[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeSuccessHandler:^(MWResponseModel *response) {
        GCCurrentRoomInfo *data = response.data;
        BOOL isSameRoom = (data.roomId == roomId && [data isSameRoomMode:mode]);
        if (data.ownerId == MWCache.user.userId && !isSameRoom) {
            // 弹出确认弹窗
            MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"不可进入房间" msg:@"你当前身份仍为房主，不可进入其他房间哦~" leftTitle:@"返回至自己的房间" leftAction:^(MWAlerter *alerter) {
                if (CurrentRoomVc && CurrentRoomVc.roomId == data.roomId) {
                    // 如果当前所在房间就是自己的房间，直接跳转
                    [GoChat.currentVc.navigationController pushViewController:CurrentRoomVc animated:YES];
                } else {
                    // 当前房间不是自己的房间，构造新的房间
                    [self pushAudioRoom:data.roomId mode:mode param:param];
                }
                if (completion) completion(responseModel);
            } rightTitle:@"退出并进入新房间" rightAction:^(MWAlerter *alerter) {
                [self pushAudioRoom:roomId mode:mode param:param];
                if (completion) completion(responseModel);
            } hideWhenTouchOutside:YES];
            [MWAlerter alertMaker:maker];
        } else {
            [self pushAudioRoom:roomId mode:mode param:param];
            if (completion) completion(responseModel);
        }
    }] makeFailureHandler:^(MWResponseModel *response) {
        
        responseModel = response;
        if (completion) completion(responseModel);
        
    }] makeDataClass:GCCurrentRoomInfo.class] getCurrentAudioRoom];
}

/// 跳转语聊房并加入房间
+ (void)enterAudioRoom:(int64_t)roomId mode:(GCRoomMode)mode completion:(MWResponseBlock)completion {
    [self enterAudioRoom:roomId mode:mode param:nil completion:completion];
}


+ (void)pushAudioRoom:(int64_t)roomId mode:(GCRoomMode)mode param:(NSDictionary *)param {
    QX9_GCAudioRoomViewController_MY7 *roomVc = QX9_GCAudioRoomViewController_MY7.new;
    roomVc.roomId = roomId;
    roomVc.mode = mode;
    if (param && [param.allKeys containsObject:@"token"]) {
        MWCache.shareRoomToken = [param valueForKey:@"token"];
    }
    [roomVc pushRoomVcAfterJoinedRoom];
}


#pragma mark - 离开语聊房
/// 如果当前存在语聊房控制器，则离开语聊房
+ (void)leaveRoom:(GCLeaveRoomOption)option {
    [CurrentRoomVc leaveRoom:option];
}

 
#pragma mark - 进入我的房间逻辑

+ (void)enterMyRoom {
    if (MWCache.myAudioRoomInfo.roomId > 0) {
        [GCRoomModuleService enterAudioRoom:MWCache.myAudioRoomInfo.roomId mode:MWCache.myAudioRoomInfo.type completion:nil];
    } else if (MWCache.myAudioRoomInfo.status == GCRoomStatusInReview) {
        //审核中，需要拉取下数据
        [[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeDataClass:GCAudioPlayRoomDataInfoModel.class] makeCompletionHandler:^(MWResponseModel *response) {
            // 缓存房间信息
            if (response.isSuccess) {
                GCAudioPlayRoomDataInfoModel *infoModel = response.data;
                QX9_GCAudioPlayRoomInfoModel_MY7 *model = infoModel.info;
                MWCache.myAudioRoomInfo = model;
                if (model.roomId > 0) {
                    [GCRoomModuleService enterAudioRoom:MWCache.myAudioRoomInfo.roomId mode:MWCache.myAudioRoomInfo.type completion:nil];
                } else {
                    QX9_GCCreateAudioPlayRoomRootViewController_MY7 *vc = QX9_GCCreateAudioPlayRoomRootViewController_MY7.new;
                    [[GoChat getCurrentNavigation] pushViewController:vc animated:YES];
                }
            }

        }] getAudioPlayRoomInfoWithOwnerId:MWCache.user.userId];
    } else {
        if (!MWCache.user.idAuth || !MWCache.user.realAuth) {
            UIViewController *vc = [GCIMModuleService getAuthViewControllerWithCreateAuthType:GCCreateAuthTypeAudioRoom];
            [[GoChat getCurrentNavigation] pushViewController:vc animated:YES];
            return;
        }
        QX9_GCCreateAudioPlayRoomRootViewController_MY7 *vc = QX9_GCCreateAudioPlayRoomRootViewController_MY7.new;
        [[GoChat getCurrentNavigation] pushViewController:vc animated:YES];
    }
}

@end

#pragma clang diagnostic pop
