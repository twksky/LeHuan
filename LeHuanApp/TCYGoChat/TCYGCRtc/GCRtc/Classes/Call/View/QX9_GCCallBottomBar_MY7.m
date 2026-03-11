//
//  GCCallBottomBar.m
//  GCRtc
//
//  Created by alfie on 2022/2/1.
//

#import "QX9_GCCallBottomBar_MY7.h"
#import <AFModule/AFDeviceObserver.h>
#import <AVFoundation/AVFoundation.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>
#import "QX9_GCRtcViewModel_MY7.h"
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import "GCApplicationProxy.h"

@interface QX9_GCCallBottomBar_MY7 ()

/** vm */
@property (nonatomic, weak) QX9_GCRtcViewModel_MY7     *vm;



@end

@implementation QX9_GCCallBottomBar_MY7

#define Bottom_Inset (SafeArea_H + 50)
static CGFloat btn_w = 70.f;  /// 大的按钮的宽
static CGFloat btn_h = 102.f; /// 大的按钮的宽
static CGFloat title_topL = 80.f; /// 大的按钮标题顶部缩进
static CGFloat title_leftL = 70.f; /// 大的按钮标题左边缩进
static CGFloat btn_smallW = 50.f;  /// 小的按钮的宽
static CGFloat btn_smallH = 78.f; /// 小的按钮的高
static CGFloat title_topS = 56.f; /// 小的按钮标题顶部缩进
static CGFloat title_leftS = 50.f; /// 小的按钮标题左边缩进


#pragma mark - 构造
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(aVAudioSessionRouteChangeNotification:) name:@"MOAudioSessionRouteChangeNotification" object:nil];
    }
    return self;
}


#pragma mark - Getter
/// 拒绝//取消 按钮
- (UIButton *)hangupBtn {
    if (!_hangupBtn) {
        _hangupBtn = [[[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_hangup"]] makeTitle:@"拒绝"] makeTitleFont:GCFont_Regular(14)];
        [_hangupBtn addTarget:self action:@selector(hangupAction) forControlEvents:(UIControlEventTouchUpInside)];
        _hangupBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _hangupBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topL, -title_leftL, 0, 0);
        [self addSubview:_hangupBtn];
    }
    return _hangupBtn;
}


/// 拒绝/挂断/取消 按钮
- (UIButton *)guaduanBtn {
    if (!_guaduanBtn) {
        _guaduanBtn = [[[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_hangup2"]] makeTitle:@"挂断"] makeTitleFont:GCFont_Regular(14)];
        [_guaduanBtn addTarget:self action:@selector(hangupAction) forControlEvents:(UIControlEventTouchUpInside)];
       // _guaduanBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
       // _guaduanBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topL, -title_leftL, 0, 0);
        
        _guaduanBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _guaduanBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS - 28, 0, -28);
        [self addSubview:_guaduanBtn];
    }
    return _guaduanBtn;
}


/// 接听按钮
- (UIButton *)answerBtn {
    if (!_answerBtn) {
        _answerBtn = [[[UIButton.new makeImage:self.vm.isAudio ? [GCRtcModuleService imageNamed:@"rtc_anwser"] : [GCRtcModuleService imageNamed:@"rtc_answer_video"]] makeTitle:@"接听"] makeTitleFont:GCFont_Regular(14)];
        [_answerBtn addTarget:self action:@selector(answerAction) forControlEvents:(UIControlEventTouchUpInside)];
        _answerBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _answerBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topL, -title_leftL, 0, 0);
        [self addSubview:_answerBtn];
    }
    return _answerBtn;
}

/// 打开关闭摄像头按钮
- (UIButton *)cameraEnableBtn {
    if (!_cameraEnableBtn) {
        _cameraEnableBtn = [[[[[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_closeCamera"]] makeTitle:@"关闭摄像头"] makeTitleFont:GCFont_Regular(14)] makeSelectedTitle:@"开启摄像头"] makeSelectedImage:[GCRtcModuleService imageNamed:@"rtc_openCamera"]];
        
        [_cameraEnableBtn addTarget:self action:@selector(enableCameraAction) forControlEvents:(UIControlEventTouchUpInside)];
        _cameraEnableBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _cameraEnableBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS - 28, 0, -28);
        [self addSubview:_cameraEnableBtn];
        _cameraEnableBtn.selected = !self.vm.local.cameraEnable;
        __weak typeof(_cameraEnableBtn) weakBtn = _cameraEnableBtn;
        [_cameraEnableBtn.KVOController observe:self.vm.local keyPath:MWProperty(self.vm.local, cameraEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            weakBtn.selected = !object.cameraEnable;
        }];
        //男用户显示开启摄像头，女用户不显示
        _cameraEnableBtn.hidden = ![self.vm.local.user isMale];
    }
    return _cameraEnableBtn;
}


- (UIButton *)lookOtherBtn {
    if (!_lookOtherBtn) {
        _lookOtherBtn = [[[[[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_notlook_normal"]] makeTitle:@"不看对方"] makeTitleFont:GCFont_Regular(14)] makeSelectedTitle:@"看对方"] makeSelectedImage:[GCRtcModuleService imageNamed:@"rtc_notlook_select"]];
        
        [_lookOtherBtn addTarget:self action:@selector(enableLookOther) forControlEvents:(UIControlEventTouchUpInside)];
        _lookOtherBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _lookOtherBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS - 28, 0, -28);
        [self addSubview:_lookOtherBtn];
        _lookOtherBtn.selected = self.vm.local.isLookOther;
        __weak typeof(_lookOtherBtn) weakBtn = _lookOtherBtn;
        [_lookOtherBtn.KVOController observe:self.vm.local keyPath:MWProperty(self.vm.local, isLookOther) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            weakBtn.selected = object.isLookOther;
        }];
        //男用户显示开启摄像头，女用户不显示
        // 女用户显示
        _lookOtherBtn.hidden = ![self.vm.local.user isFemale];
    }
    return _lookOtherBtn;
}



/// 切换摄像头按钮
- (UIButton *)switchCameraBtn {
    if (!_switchCameraBtn) {
        _switchCameraBtn = [[[[[[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_switchCamera_normal"]] makeTitle:@"切换摄像头"] makeTitleFont:GCFont_Regular(14)] makeTitleColor:UIColor.whiteColor] makeDisableImage:[GCRtcModuleService imageNamed:@"rtc_switchCamera_disable"]] makeDisableTitleColor:[UIColor.whiteColor colorWithAlphaComponent:0.3]];
        [_switchCameraBtn addTarget:self action:@selector(switchCameraAction) forControlEvents:(UIControlEventTouchUpInside)];
        _switchCameraBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _switchCameraBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS - 28, 0, -28);
        [self addSubview:_switchCameraBtn];
        _switchCameraBtn.enabled = self.vm.local.cameraEnable;
        __weak typeof(_switchCameraBtn) weakBtn = _switchCameraBtn;
        [_switchCameraBtn.KVOController observe:self.vm.local keyPath:MWProperty(self.vm.local, cameraEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            weakBtn.enabled = object.cameraEnable;
        }];
    }
    return _switchCameraBtn;
}


/// 美颜默认开启
- (UIButton *)beautyBtn {
    if (!_beautyBtn) {
        _beautyBtn = [[[[[UIButton.new makeImage:[GCRtcModuleService imageNamed:@"rtc_beauty_normal"]] makeTitle:@"美颜"] makeTitleFont:GCFont_Regular(14)] makeSelectedTitle:@"美颜"] makeSelectedImage:[GCRtcModuleService imageNamed:@"rtc_beauty_select"]];
        
        [_beautyBtn addTarget:self action:@selector(beautyAction) forControlEvents:(UIControlEventTouchUpInside)];
        _beautyBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _beautyBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS - 28, 0, -28);
        [self addSubview:_beautyBtn];
        _beautyBtn.selected = !self.vm.local.noBeautyEnable;
        __weak typeof(_beautyBtn) weakBtn = _beautyBtn;
        [_beautyBtn.KVOController observe:self.vm.local keyPath:MWProperty(self.vm.local, noBeautyEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            weakBtn.selected = !object.noBeautyEnable;
        }];
    }
    return _beautyBtn;
}



/// 静音按钮
- (UIButton *)muteBtn {
    if (!_muteBtn) {
        _muteBtn = [[[[[UIButton new] makeImage:[GCRtcModuleService imageNamed:@"rtc_mute_normal"]] makeTitle:@"静音"] makeTitleFont:GCFont_Regular(14)] makeSelectedImage:[GCRtcModuleService imageNamed:@"rtc_mute_select"]];
        _muteBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _muteBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS, 0, 0);
        [_muteBtn addTarget:self action:@selector(muteAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_muteBtn];
        _muteBtn.selected = self.vm.local.microphoneEnable;
        __weak typeof(_muteBtn) weakBtn = _muteBtn;
        [_muteBtn.KVOController observe:self.vm.local keyPath:MWProperty(self.vm.local, microphoneEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            weakBtn.selected = object.microphoneEnable;
        }];
    }
    return _muteBtn;
}

/// 扬声器按钮
- (UIButton *)speakerBtn {
    if (!_speakerBtn) {
        _speakerBtn = [[[[[UIButton new] makeImage:[GCRtcModuleService imageNamed:@"rtc_speaker_normal"]] makeTitle:@"扬声器"] makeTitleFont:GCFont_Regular(14)] makeSelectedImage:[GCRtcModuleService imageNamed:@"rtc_speaker_select"]];
        _speakerBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _speakerBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS, 0, 0);
        [_speakerBtn addTarget:self action:@selector(speakerAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_speakerBtn];
//        _speakerBtn.enabled = !AFDeviceObserver.usingAudioPort;
        _speakerBtn.selected = self.vm.local.speakerEnable;
        __weak typeof(_speakerBtn) weakBtn = _speakerBtn;
        [_speakerBtn.KVOController observe:self.vm.local keyPath:MWProperty(self.vm.local, speakerEnable) options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCRtcMember_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            weakBtn.selected = object.speakerEnable;
        }];
    }
    return _speakerBtn;
}

/// 收起按钮

/*
- (UIButton *)scaleBtn {
    if (!_scaleBtn) {
        _scaleBtn = [[[[UIButton new] makeImage:[GCRtcModuleService imageNamed:@"rtc_scale"]] makeTitle:@"收起"] makeTitleFont:GCFont_Regular(14)];
        [_scaleBtn addTarget:self action:@selector(scaleAction) forControlEvents:(UIControlEventTouchUpInside)];
        _scaleBtn.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 28, 0);
        _scaleBtn.titleEdgeInsets = UIEdgeInsetsMake(title_topS, -title_leftS, 0, 0);
        [self addSubview:_scaleBtn];
    }
    return _scaleBtn;
}*/

- (UIButton *)scaleBtn {
    if (!_scaleBtn) {
        _scaleBtn = UIButton.new;
        [_scaleBtn setImage:[GCRtcModuleService imageNamed:@"rtc_scale"] forState:UIControlStateNormal];
        [_scaleBtn addTarget:self action:@selector(scaleAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_scaleBtn];
    }
    return _scaleBtn;
}


- (QX9_GCStrokeLabel_MY7 *)openCameraTips
{
    if(!_openCameraTips){
        _openCameraTips = [[[QX9_GCStrokeLabel_MY7.new makeTextColor:[UIColor colorWithWhite:1 alpha:0.8]] makeFont:GCFont_Regular(14)] makeAlignment:(NSTextAlignmentCenter)];
        _openCameraTips.strokeWidth = 1;
        _openCameraTips.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _openCameraTips.shadowOffset = CGSizeMake(1, 1);
        //_roomTipsLabel.backgroundColor = UIColor.redColor;
        _openCameraTips.text = @"点击开启头像";
        [self addSubview:_openCameraTips];
        
        [_openCameraTips mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.cameraEnableBtn.mas_centerX);
            make.bottom.equalTo(self.cameraEnableBtn.mas_top).offset(-10);
            //make.width.offset(btn_smallW);
            make.height.offset(20);
        }];
        
    }
    return _openCameraTips;
}


- (void)showCameraTips:(BOOL)show
{
    self.openCameraTips.hidden = !show;
}

- (void)removeCameraTips
{
    if(_openCameraTips){
        MWRemoveView(_openCameraTips);
    }
}

- (void)flickerCameraTips
{
    self.openCameraTips.hidden = !self.openCameraTips.hidden;
}

#pragma mark - 更新UI
/// 更新状态
- (void)updateWithViewModel:(QX9_GCRtcViewModel_MY7 *)vm {
    self.vm = vm;
    
    switch (vm.status) {
        // 邀请中
        case GCCallStatusDialing:
        case GCCallStatusInviting: {
            if(self.vm.isAudio){
                [self updateForInvitingStatusAudio_New];
            }else{
                [self updateForInvitingStatus_New];
            }
        }
            break;
            
        // 连接中
        // 通话中
        case GCCallStatusConnecting:
        case GCCallStatusCalling: {
            if(self.vm.isAudio){
                [self updateForCallingStatusAudio_New];
            }else{
                [self updateForCallingStatus_New];
            }
        }
            break;
                        
        default:
            break;
    }
}

- (void)updateForInvitingStatus_New
{
    
    if(self.vm.local.isCaller){
        
        [self updateForCommonStatus];
        
    }else{
        [self.hangupBtn makeTitle:@"拒绝"];
        CGFloat space = GCScaleFloat(72);
        [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(space);
            make.width.offset(btn_w);
            make.height.offset(btn_h);
            make.bottom.offset(-Bottom_Inset);
        }];
        
        [self.answerBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-space);
            make.centerY.width.height.equalTo(self.hangupBtn);
        }];
        
        // 不看对方或者关闭摄像头
        // 如果是女用户显示 不看对方
        UIButton *commonBtn = [self.vm.local.user isFemale] ? self.lookOtherBtn : self.cameraEnableBtn;
        [commonBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.bottom.equalTo(self.hangupBtn.mas_top).offset(-10);
            make.width.offset(btn_smallW);
            make.height.offset(btn_smallH);
        }];
    
    }
}

- (void)updateForCommonStatus
{
   /*
    [self.hangupBtn makeTitle:@"挂断"];
    [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.offset(btn_w);
        make.height.offset(btn_h);
        make.bottom.offset(-Bottom_Inset);
    }];*/
    
    
    CGFloat space = GCScaleFloat(20);
    CGFloat smallW = btn_smallW;
    CGFloat smallH = btn_smallH;
    
    
    [self.switchCameraBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.offset(smallW);
        make.height.offset(smallH);
        make.bottom.offset(-Bottom_Inset);
    }];
    
    // 如果是女用户显示 不看对方
    UIButton *commonBtn = [self.vm.local.user isFemale] ? self.lookOtherBtn : self.cameraEnableBtn;
    
    // 左边 (不看对方、静音)
    [commonBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.switchCameraBtn.mas_centerY);
        make.right.equalTo(self.switchCameraBtn.mas_left).offset(-space);
        make.width.offset(smallW);
        make.height.offset(smallH);
    }];
    
    // 麦克风开关
    [self.muteBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.switchCameraBtn.mas_centerY);
        make.right.equalTo(commonBtn.mas_left).offset(-space);
        make.width.offset(smallW);
        make.height.offset(smallH);
    }];
    
    
    // 右边 (美颜、挂断)
    [self.beautyBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.switchCameraBtn.mas_centerY);
        make.left.equalTo(self.switchCameraBtn.mas_right).offset(space);
        make.width.offset(smallW);
        make.height.offset(smallH);
    }];
    
    [self.guaduanBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.switchCameraBtn.mas_centerY);
        make.left.equalTo(self.beautyBtn.mas_right).offset(space);
        make.width.offset(smallW);
        make.height.offset(smallH);
    }];
}


- (void)updateForCallingStatus_New
{
    [self updateForCommonStatus];
    MWRemoveView(_answerBtn);
    MWRemoveView(_hangupBtn);
}




- (void)updateForInvitingStatusAudio_New
{
    if(self.vm.local.isCaller){
        // 发起
        [self.hangupBtn makeTitle:@"取消"];
        [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.width.offset(btn_w);
            make.height.offset(btn_h);
            make.bottom.offset(-Bottom_Inset);
        }];
    }else{
        //接听
        [self.hangupBtn makeTitle:@"拒绝"];
        CGFloat space = GCScaleFloat(72);
        [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(space);
            make.width.offset(btn_w);
            make.height.offset(btn_h);
            make.bottom.offset(-Bottom_Inset);
        }];
        [self.answerBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-space);
            make.centerY.width.height.equalTo(self.hangupBtn);
        }];
    }
    
    
}


- (void)updateForCallingStatusAudio_New
{
    [self.hangupBtn makeTitle:@"挂断"];
    [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.offset(btn_w);
        make.height.offset(btn_h);
        make.bottom.offset(-Bottom_Inset);
    }];
    
    CGFloat space = (Screen_W - btn_smallW * 3)/4;
    [self.muteBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.hangupBtn.mas_centerY);
        make.right.equalTo(self.hangupBtn.mas_left).offset(-space);
        make.width.offset(btn_smallW);
        make.height.offset(btn_smallH);
    }];
    [self.speakerBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.width.height.equalTo(self.muteBtn);
        make.left.equalTo(self.hangupBtn.mas_right).offset(space);
    }];
    
    MWRemoveView(_answerBtn);
}


/// 更新UI - 拨号、邀请中状态
- (void)updateForInvitingStatus {
    // 呼叫方
    if (self.vm.local.isCaller) {
        if (self.vm.isAudio) {
            // 音频
            [self.hangupBtn makeTitle:@"取消"];
        } else {
            // 视频
            [self.hangupBtn makeTitle:@"挂断"];
            [self.cameraEnableBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.centerX.offset(0);
                make.width.offset(btn_smallW);
                make.height.offset(btn_smallH);
            }];
            [self.lookOtherBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(self.cameraEnableBtn);
            }];
        }
        
        [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.width.offset(btn_w);
            make.height.offset(btn_h);
            make.bottom.offset(-Bottom_Inset);
        }];

        MWRemoveView(_answerBtn);
        MWRemoveView(_hangupBtn);
    }
    
    // 被呼叫方
    else {
        [self.hangupBtn makeTitle:@"拒绝"];
        CGFloat space = GCScaleFloat(72);
        [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(space);
            make.width.offset(btn_w);
            make.height.offset(btn_h);
            make.bottom.offset(-Bottom_Inset);
        }];
        [self.answerBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.right.offset(-space);
            make.centerY.width.height.equalTo(self.hangupBtn);
        }];
        if (self.vm.isAudio) {
            // 语音
            /*
            [self.scaleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {

                make.top.centerX.offset(0);
                make.width.offset(btn_smallW);
                make.height.offset(btn_smallH);
            }];*/
        } else {
            // 视频
            [self.cameraEnableBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.centerX.offset(0);
                make.width.offset(btn_smallW);
                make.height.offset(btn_smallH);
            }];
            
            [self.lookOtherBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.edges.equalTo(self.cameraEnableBtn);
            }];
        }
    }
    MWRemoveView(_muteBtn);
    MWRemoveView(_speakerBtn);
}

/// 更新UI - 连接中、通话中状态
- (void)updateForCallingStatus {
    
    if (self.vm.isAudio) {
        
        
        [self.hangupBtn makeTitle:@"挂断"];
        [self.hangupBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.width.offset(btn_w);
            make.height.offset(btn_h);
            make.bottom.offset(-Bottom_Inset);
        }];
        
        // 语音通话
        CGFloat space = (Screen_W - btn_smallW * 3)/4;
        [self.muteBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.top.offset(0);
            make.left.offset(space);
            make.width.offset(btn_smallW);
            make.height.offset(btn_smallH);
        }];
        [self.speakerBtn mas_remakeConstraints:^(MASConstraintMaker *make) {

            make.centerX.offset(0);
            make.top.width.height.equalTo(self.muteBtn);
        }];
        /*
        [self.scaleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {

            make.right.offset(-space);
            make.top.width.height.equalTo(self.muteBtn);
        }];*/
        MWRemoveView(_answerBtn);
        
    } else {
        // 视频通话
        CGFloat space = GCScaleFloat(46);
       
        [self.switchCameraBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.offset(-space);
            make.width.offset(btn_smallW);
            make.height.offset(btn_smallH);
        }];
        MWRemoveView(_answerBtn);
        MWRemoveView(_hangupBtn);
        MWRemoveView(_cameraEnableBtn);
        MWRemoveView(_lookOtherBtn);
    }
}





#pragma mark - 事件
/// 接听
- (void)answerAction {
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if ([self.delegate respondsToSelector:@selector(answerActionWithBottomBar:)]) {
        [self.delegate answerActionWithBottomBar:self];
    }
}

/// 挂断、拒绝、取消
- (void)hangupAction {
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if ([self.delegate respondsToSelector:@selector(hangupActionWithBottomBar:)]) {
        [self.delegate hangupActionWithBottomBar:self];
    }
}

/// 关闭/开启摄像头
- (void)enableCameraAction {
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if ([self.delegate respondsToSelector:@selector(enableCameraActionWithBottomBar:)]) {
        [self.delegate enableCameraActionWithBottomBar:self];
    }
}

// 不看对方
- (void)enableLookOther
{
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if ([self.delegate respondsToSelector:@selector(lookOtherActionWithBottomBar:)]) {
        [self.delegate lookOtherActionWithBottomBar:self];
    }
}

/// 静音
- (void)muteAction {
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if ([self.delegate respondsToSelector:@selector(muteActionWithBottomBar:)]) {
        [self.delegate muteActionWithBottomBar:self];
    }
}

/// 扬声器
- (void)speakerAction {
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if ([self.delegate respondsToSelector:@selector(speakerActionWithBottomBar:)]) {
        [self.delegate speakerActionWithBottomBar:self];
    }
}

/// 收起
- (void)scaleAction {
    if ([self.delegate respondsToSelector:@selector(scaleActionWithBottomBar:)]) {
        [self.delegate scaleActionWithBottomBar:self];
    }
}

/// 切换摄像头
- (void)switchCameraAction {
    if (!GCModuleService.isSocketLoggedIn) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    if (Global_F_Network_Status == NO) {
        MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        return;
    }
    self.switchCameraBtn.userInteractionEnabled = NO;
    dispatch_after(1, dispatch_get_main_queue(), ^{
        self.switchCameraBtn.userInteractionEnabled = YES;
    });
    if ([self.delegate respondsToSelector:@selector(switchCameraActionWithBottomBar:)]) {
        [self.delegate switchCameraActionWithBottomBar:self];
    }
}


- (void)beautyAction
{
    if ([self.delegate respondsToSelector:@selector(beautyActionWithBottomBar:)]) {
        [self.delegate beautyActionWithBottomBar:self];
    }
}



/// 礼物
- (void)giftAction {
    if ([self.delegate respondsToSelector:@selector(giftActionWithBottomBar:)]) {
        [self.delegate giftActionWithBottomBar:self];
    }
}


#pragma mark - 耳机状态监听
- (void)aVAudioSessionRouteChangeNotification:(NSNotification *)notification {
    AVAudioSessionRouteChangeReason routeChangeReason = [[notification.userInfo valueForKey:AVAudioSessionRouteChangeReasonKey] integerValue];
    dispatch_async(dispatch_get_main_queue(), ^{
        switch (routeChangeReason) {
            case AVAudioSessionRouteChangeReasonNewDeviceAvailable:
                self->_speakerBtn.enabled = NO;
                break;

            case AVAudioSessionRouteChangeReasonOldDeviceUnavailable: {
                self->_speakerBtn.enabled = YES;
            }
                break;

            default:
                break;
        }
    });
}



@end
