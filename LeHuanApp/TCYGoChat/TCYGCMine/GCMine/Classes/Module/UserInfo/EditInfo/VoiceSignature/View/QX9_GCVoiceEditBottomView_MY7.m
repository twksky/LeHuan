//
//  GCVoiceEditBottomView.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/28.
//

#import "QX9_GCVoiceEditBottomView_MY7.h"
#import "QX9_GCVoiceControlView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCVoiceEditBottomView_MY7 ()

/// 描述
@property (nonatomic, strong) UILabel * desLab;
/// 时间秒
@property (nonatomic, strong) UILabel * timeLab;

/// 录制按钮
@property (nonatomic, strong) QX9_GCVoiceControlView_MY7 * recordBtn;

/// 重试按钮
@property (nonatomic, strong) UIButton * refreshBtn;

/// 播放暂停按钮
@property (nonatomic, strong) UIButton * playBtn;

/// 完成按钮
@property (nonatomic, strong) UIButton * submitBtn;

@property (nonatomic, assign) GCVoiceEditType status;

@end

@implementation QX9_GCVoiceEditBottomView_MY7

#pragma mark- Public
/// 播放动画
- (void)beginAnimation {
    self.desLab.hidden = YES;
    [self timeLabWithIsHiden:NO];
    [self.recordBtn beginAnimation];
    !self.statusChangeBlk?:self.statusChangeBlk(GCVoiceEditTypeRecording);
    self.status = GCVoiceEditTypeRecording;
}
/// 停止动画
- (void)stopAnimation {
    self.desLab.hidden = NO;
    [self timeLabWithIsHiden:YES];
    [self.recordBtn stopAnimation];
    !self.statusChangeBlk?:self.statusChangeBlk(GCVoiceEditTypeDefault);
    self.status = GCVoiceEditTypeDefault;
}

/// 更新时间
/// @param time 秒数
- (void)updateTime:(NSString *)time {
    self.timeLab.text = time;
}
/// 停止播放
- (void)stopPlay {
    self.playBtn.selected = NO;
    !self.statusChangeBlk?:self.statusChangeBlk(GCVoiceEditTypePause);
    self.status = GCVoiceEditTypePause;
}
#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark - data isHideTime
-(void)setIsHideTime:(BOOL)isHideTime{
    _isHideTime = isHideTime;
    self.recordBtn.maxTime = 60;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    [self addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.offset(0);
    }];
    self.desLab.text = @"点击开始录音吧~";
    
    [self addSubview:self.recordBtn];
    [self.recordBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.desLab.mas_bottom).offset(10);
        make.width.height.mas_equalTo(100);
        make.centerX.offset(0);
        make.bottom.offset(-10);
    }];
    self.recordBtn.layer.cornerRadius = 50;
    self.recordBtn.clipsToBounds = YES;
    
    //录制完成的views
    [self addSubview:self.timeLab];
    [self.timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.offset(0);
    }];
    
    [self addSubview:self.playBtn];
    [self.playBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.desLab.mas_bottom).offset(10);
        make.width.height.mas_equalTo(100);
        make.centerX.offset(0);
    }];
    self.playBtn.layer.cornerRadius = 50;
    self.playBtn.clipsToBounds = YES;
    
    [self addSubview:self.refreshBtn];
    [self.refreshBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.playBtn.mas_left).offset(-30);
        make.centerY.equalTo(self.playBtn);
        make.width.height.mas_equalTo(44);
        
    }];
    self.refreshBtn.layer.cornerRadius = 22;
    self.refreshBtn.clipsToBounds = YES;
    
    [self addSubview:self.submitBtn];
    [self.submitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.playBtn.mas_right).offset(30);
        make.centerY.equalTo(self.playBtn);
        make.width.height.mas_equalTo(44);
    }];
    self.submitBtn.layer.cornerRadius = 22;
    self.submitBtn.clipsToBounds = YES;
 
    [self showRecordUI:YES];
}

/// 是否显示录制UI
/// @param showRecordUI 是否
- (void)showRecordUI:(BOOL)showRecordUI {
    if (showRecordUI) {
        
        [self stopAnimation];
        
        self.recordBtn.hidden = NO;
        self.desLab.hidden = NO;
        [self timeLabWithIsHiden:YES];
        
        self.playBtn.hidden = YES;
        self.refreshBtn.hidden = YES;
        self.submitBtn.hidden = YES;
        !self.statusChangeBlk?:self.statusChangeBlk(GCVoiceEditTypeDefault);
        self.status = GCVoiceEditTypeDefault;
         
    } else {
        
        [self stopAnimation];
        
        self.recordBtn.hidden = YES;
        self.desLab.hidden = YES;
        [self timeLabWithIsHiden:NO];
        
        self.playBtn.hidden = NO;
        self.refreshBtn.hidden = NO;
        self.submitBtn.hidden = NO;
        !self.statusChangeBlk?:self.statusChangeBlk(GCVoiceEditTypePause);
        self.status = GCVoiceEditTypePause;
        
    }
}

#pragma mark- Event

/// 录制
/// @param sender 按钮
- (void)progressAction:(QX9_GCVoiceControlView_MY7 *)sender {

    !self.beginRecordBlk?:self.beginRecordBlk(!sender.selected);
    
}

/// 刷新重新录制
- (void)refreshAction {
    !self.reRecordBlk ?: self.reRecordBlk();
    [self showRecordUI:YES];
}

/// 播放暂停
/// @param sender 按钮
- (void)playOrPauseAction:(UIButton *)sender {
    sender.selected = !sender.selected;
    !self.playBlk?:self.playBlk(sender.selected);
    !self.statusChangeBlk?:self.statusChangeBlk(sender.selected?GCVoiceEditTypePlay:GCVoiceEditTypePause);
    self.status = sender.selected?GCVoiceEditTypePlay:GCVoiceEditTypePause;
}

/// 提交
- (void)submitAction:(UIButton *)button {
    !self.submitBlk?:self.submitBlk(button);
}

/// 时间的显示 和 隐藏
-(void)timeLabWithIsHiden:(BOOL)isHiden{
    if (_isHideTime) {
        self.timeLab.hidden = _isHideTime;
    }
    else{
        self.timeLab.hidden = isHiden;
    }
}

#pragma mark- Getting
- (UILabel *)desLab {
    if (!_desLab) {
        _desLab = [[UILabel alloc] init];
        _desLab.textColor = GCColor_Text4;
        _desLab.font = GCFont_Regular(14);
    }
    return _desLab;
}

- (UILabel *)timeLab {
    if (!_timeLab) {
        _timeLab = [[UILabel alloc] init];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_GilroyBold(20);
    }
    return _timeLab;
}
        
 
- (QX9_GCVoiceControlView_MY7 *)recordBtn {
    if (!_recordBtn) {
        _recordBtn = [[QX9_GCVoiceControlView_MY7 alloc] init];
        _recordBtn.cycleColor = GCColorFromString(@"#FFB5EA");
        _recordBtn.cycleWidth = 7;
        _recordBtn.maxTime = 60; //最多1分钟(阿里云限制) 最小 5s
        
        _recordBtn.backgroundColor = GCColor_Red;
        
        [_recordBtn setImage:[GCMineModuleService imageNamed:@"voiceEditRcMicr"] forState:UIControlStateNormal];
        [_recordBtn setImage:[GCMineModuleService imageNamed:@"voiceEditRcPause"] forState:UIControlStateSelected];
        [_recordBtn setImage:[GCMineModuleService imageNamed:@"voiceEditRcPause"] forState:UIControlStateHighlighted];
        
        _recordBtn.layer.cornerRadius = CGRectGetWidth(_recordBtn.frame)/2;
        _recordBtn.clipsToBounds = YES;
    
        [_recordBtn addTarget:self action:@selector(progressAction:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _recordBtn;
}
        
 
- (UIButton *)refreshBtn {
    if (!_refreshBtn) {
        _refreshBtn = [UIButton new];
        [_refreshBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [_refreshBtn setImage:[GCMineModuleService imageNamed:@"voiceEditRefresh"] forState:UIControlStateNormal];
        [_refreshBtn addTarget:self action:@selector(refreshAction)  forControlEvents:UIControlEventTouchUpInside];
    }
    return _refreshBtn;
}
        
 
- (UIButton *)playBtn {
    if (!_playBtn) {
        _playBtn = [UIButton new];
        [_playBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"voiceEditPlay"] forState:UIControlStateNormal];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"voiceEditPause"] forState:UIControlStateSelected];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"voiceEditPause"] forState:UIControlStateHighlighted];
        [_playBtn addTarget:self action:@selector(playOrPauseAction:)  forControlEvents:UIControlEventTouchUpInside];

    }
    return _playBtn;
}
        
 
- (UIButton *)submitBtn {
    if (!_submitBtn) {
        _submitBtn = [UIButton new];
        [_submitBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [_submitBtn setImage:[GCMineModuleService imageNamed:@"voiceEditCom"] forState:UIControlStateNormal];
     
        [_submitBtn addTarget:self action:@selector(submitAction:)  forControlEvents:UIControlEventTouchUpInside];
    }
    return _submitBtn;
}
        



@end

