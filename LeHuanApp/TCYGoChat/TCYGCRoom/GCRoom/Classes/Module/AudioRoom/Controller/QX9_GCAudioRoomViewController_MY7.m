//
//  GCAudioRoomViewController.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "QX9_GCAudioRoomViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "GCAudioRoomPresenter.h"
#import "GCAudioRoomPresenter+Room.h"
#import "GCAudioRoomPresenter+Message.h"
#import "GCAudioRoomPresenter+Float.h"
#import "GCAudioRoomPresenter+Engine.h"

#import <AFModule/AFDeviceObserver.h>
#import <AVFoundation/AVFoundation.h>
#import <CoreTelephony/CTCallCenter.h>
#import <CoreTelephony/CTCall.h>
#import <GCPublic/QX9_GCInputView_MY7.h>

@interface QX9_GCAudioRoomViewController_MY7 () <AFDeviceDelegate>

/** presenter */
@property (nonatomic, strong) GCAudioRoomPresenter  *presenter;

/** 页面是否消失 */
@property (nonatomic, assign) BOOL            isDisappear;

@end

@implementation QX9_GCAudioRoomViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    
    IQKeyboardManager.sharedManager.enable = NO;
    IQKeyboardManager.sharedManager.enableAutoToolbar = NO;

    self.hidesNavigationBar = YES;
    self.statusBarStyle = MWStatusBarStyleLightContent;
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionaEdge;

    // 配置UI
    [self.presenter configSubViews];

    // 加载历史消息
    [self.presenter getHistoryMsg];
    [GCApi.new getMatchMakingLevelInfo];

    // Socket重连通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedSocketLoggedIn:) name:GCNotification_SocketLoggedIn object:nil];
    // Token失效、异地登录通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedUnavailableRoomNotification:) name:GCNotification_NeedsLogin object:nil];
    // 即将退出登录通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedWillLogoutNotification:) name:GCNotification_Logout object:nil];
    // 被封禁通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedUnavailableRoomNotification:) name:GCNotification_AccountBanned object:nil];
    // 音视频通话结束通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(didReceivedRtcEnd) name:GCNotification_RtcCallEnd object:nil];
    /// 添加系统来电通知
    [AFDeviceObserver addCallObserver:self];
}

- (void)viewWillDisappear:(BOOL)animated {
    [super viewWillDisappear:animated];
    [self.presenter endEditing];
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    // 页面Pop消失
    if (!self.navigationController) {
        // currentRoomVc为自己，代表是要进入后台模式
        if (GCRoomModuleService.currentRoomVc == self) {
            if (self.presenter.roomVm.bannedReason) {
                GCRoomModuleService.currentRoomVc = nil;
            } else {
                [self.presenter onBackgroundRoomMode];
            }
        }
        // 隐藏弹窗
        [MWAlerter hideAlerterCategory:GCAlerterCategoryAudioRoom];
        [GCGiftModuleService hideSendGiftView];
    }
    self.isDisappear = YES;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.presenter.chatBar.keyboardEnable = NO;
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    [self.presenter hideFloatView];
    // 页面刚出现时，禁止弹出键盘
    if (!self.presenter.chatBar.keyboardEnable && self.isDisappear) {
        [self.presenter.chatBar.inputView.textView resignFirstResponder];
    }
    self.presenter.chatBar.keyboardEnable = YES;
    self.isDisappear = NO;
}



#pragma mark - Getter
/// Presenter
- (GCAudioRoomPresenter *)presenter {
    if (!_presenter) {
        _presenter = GCAudioRoomPresenter.new;
        _presenter.roomVm.roomId = self.roomId;
        _presenter.roomVm.mode = self.mode;
        _presenter.viewController = self;
        // 收到线上消息的通知
        [NSNotificationCenter.defaultCenter addObserver:_presenter selector:@selector(didReceivedRoomMsgNotification:) name:GCNotification_DidReceivedAudioRoomMessage object:nil];
    //    [NSNotificationCenter.defaultCenter addObserver:_presenter selector:@selector(receiveStartSendGiftCombo:) name:GCNotification_StartSendGiftCombo object:nil];
    }
    return _presenter;
}


#pragma mark - 房间相关
/// 加入房间后跳转语聊房
- (void)pushRoomVcAfterJoinedRoom {
    [self.presenter joinRoom:YES mode:self.mode]; 
}

/// 离开房间
- (void)leaveRoom:(GCLeaveRoomOption)option {
    [self.presenter leaveRoom:option newOwnerId:0 completion:nil]; 
}


#pragma mark - 通知
/// Socket重连通知
- (void)didReceivedSocketLoggedIn:(NSNotification *)noti {
    [self.presenter joinRoom:NO mode:self.mode];
}

/// 强制退出通知，（如Token失效，账号封禁，系统来电）
- (void)didReceivedUnavailableRoomNotification:(NSNotification *)notification {
    MWLog(@"-------------------------- 语聊房收到强制退出通知:%@ --------------------------", notification.name);
    // 退出房间，页面不动
    [self.presenter enableEngineRoom:NO];
}

/// 退出登录通知
- (void)didReceivedWillLogoutNotification:(NSNotification *)notification {
    MWLog(@"-------------------------- 语聊房收到退出登录通知:%@ --------------------------", notification.name);
    // 退出房间，释放页面
    [self.presenter leaveRoom:GCLeaveRoomOptionDefault newOwnerId:0 completion:nil];
}

/// 来电状态改变的回调
- (void)deviceDidChangeCallStatu:(NSString *)callStatus {
    dispatch_async(dispatch_get_main_queue(), ^{
        if (callStatus == CTCallStateConnected) {
            [self.presenter enableEngineRoom:NO];
        } else if (callStatus == CTCallStateDisconnected) {
            [self.presenter enableEngineRoom:YES];
        }
    });
}

/// 音视频结束通知，重新初始化Engine
- (void)didReceivedRtcEnd {
    [self.presenter enableEngineRoom:YES];
}


//#pragma mark - 进入后台
//- (void)applicationDidEnterBackgroundNotification {
//    if (!self.hasCall) return;
//
//    [AVAudioSession.sharedInstance setCategory:AVAudioSessionCategoryPlayAndRecord withOptions:AVAudioSessionCategoryOptionMixWithOthers | AVAudioSessionCategoryOptionAllowBluetooth error:nil];
//    if (self.vm.isAudio) {
//        if (self.vm.local.speakerEnable && !AFDeviceObserver.usingAudioPort) {
//            [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
//        }
//    } else {
//        if (!AFDeviceObserver.usingAudioPort) {
//            [AVAudioSession.sharedInstance overrideOutputAudioPort:AVAudioSessionPortOverrideSpeaker error:nil];
//        }
//    }
////    MWLogCategory(MOLogCategoryAVAudioSession, @"进入后台，%@耳机", AFDeviceObserver.usingAudioPort ? @"有" : @"没有");
//    [AVAudioSession.sharedInstance setActive:YES error:nil];w
//}


#pragma mark - Touch
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    [self.presenter endEditing];
}



@end
