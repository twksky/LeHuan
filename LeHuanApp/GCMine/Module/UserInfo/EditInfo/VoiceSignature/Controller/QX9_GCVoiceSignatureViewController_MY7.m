//
//  GCVoiceSignatureViewController.m
//  GCMine
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import "GCPublic.h"

#import <YYText/YYText.h>
#import "QX9_GCVoiceEditBottomView_MY7.h"

#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"

#import "UIView+Gradient.h"
#import "MWAmrRecord/MWAmrRecord.h"


@interface QX9_GCVoiceSignatureViewController_MY7 ()<MWAmrRecordDelegate>

/// 标题
@property (nonatomic, strong) UILabel * titleLab;
/// 换一个按钮
@property (nonatomic, strong) UIButton * changeBtn;
/// 内容显示
//@property (nonatomic, strong) YYLabel  * contentLab;

@property (nonatomic, strong) UILabel  * contentLab;
/* 提交录音按钮 */
@property(nonatomic,strong)UIButton *tempSubmintBtn;
/// 播放录制底部视图
@property (nonatomic, strong) QX9_GCVoiceEditBottomView_MY7 * voiceEditV;
/// 录音
@property (nonatomic, strong) MWAmrRecord * record;
/** 语音签名文本 */
@property (nonatomic, strong) NSMutableArray *voiceSignTextArr;

@property (nonatomic, strong) UIView *bgView;

@property (nonatomic, strong) UIView *textBgView;

@end

@implementation QX9_GCVoiceSignatureViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    [self requestVoiceSignText];// 刷新语音签名文本
    
    // 进入后台通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationWillResignActiveNotification object:nil];
}
-(void)viewDidDisappear:(BOOL)animated{
    [super viewDidDisappear:animated];
    [self stopPlayAndStopUI];
}
//-(void)viewWillDisappear:(BOOL)animated{
//    [super viewWillDisappear:animated];
//    [self stopPlayAndStopUI];
//}
-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    [self fmakeTfunc:@"语音签名"];
    self.view.backgroundColor = GCColor_Background;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(cusBackAction)];
    
    [self.view addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10 + NaviBar_H);
        make.left.offset(16);
       
    }];
    
    
    
    [self configTextViews];
    /*
    [self.view addSubview:self.changeBtn];
    [self.changeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-26);
        make.centerY.equalTo(self.titleLab);
        make.height.mas_equalTo(26);
    }];
    self.changeBtn.layer.cornerRadius = 26/2;
    self.changeBtn.clipsToBounds = YES;
    
    [self.view addSubview:self.contentLab];
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(30);
        make.right.offset(-26);
        make.left.offset(26);
    }];
    _contentLab.preferredMaxLayoutWidth = Screen_W - 26*2;
    self.contentLab.layer.cornerRadius = 16;
    self.contentLab.clipsToBounds = YES;
    
    */
    
    [self.view addSubview:self.voiceEditV];
    [self.voiceEditV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.bottom.offset(-(86 + SafeArea_H));
    }];
    
}

- (void)configTextViews
{
    [self.view addSubview:self.bgView];
    [self.bgView addSubview:self.textBgView];
    [self.textBgView addSubview:self.contentLab];
    [self.textBgView addSubview:self.changeBtn];
    
    CGFloat bgOffsetX = 16;
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(5);
        make.left.offset(bgOffsetX);
        make.right.offset(-bgOffsetX);
    }];
    
    CGFloat titleContentOffsetX = 14;
    CGFloat contentTopOffstY = 35;
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(contentTopOffstY);
        make.left.offset(titleContentOffsetX);
        make.right.offset(-titleContentOffsetX);
        make.bottom.offset(-40);
    }];
    
    CGFloat textBgOffsetX = 26;
    
    [self.textBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(90);
        make.left.offset(textBgOffsetX);
        make.right.offset(-textBgOffsetX);
        make.bottom.offset(-14);
    }];
    [self.changeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(0);
        make.top.offset(0);
        make.height.equalTo(@(contentTopOffstY));
        make.width.equalTo(@(80));
    }];
   
    UILabel *textBgLb = UILabel.new;
    textBgLb.font = Fnt(12);
    textBgLb.textColor = [UIColor whiteColor];
    textBgLb.text = @"读一段话";
    [self.textBgView addSubview:textBgLb];
    [textBgLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.changeBtn.mas_centerY);
        make.left.offset(13);
    }];
    
    UILabel *bgTitleLb1 = UILabel.new;
    bgTitleLb1.text = @"你可以自由发挥";
    bgTitleLb1.textColor = UIColor.whiteColor;
    [self.bgView addSubview:bgTitleLb1];
    bgTitleLb1.font = Fnt(20);
    
    UILabel *bgTitleLb2 = UILabel.new;
    bgTitleLb2.text = @"也可朗读以下文字";
    bgTitleLb2.textColor = UIColor.whiteColor;
    [self.bgView addSubview:bgTitleLb2];
    bgTitleLb2.font = Fnt(20);
    
    [bgTitleLb1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(24);
        make.top.offset(18);
    }];
    
    [bgTitleLb2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(24);
        make.top.equalTo(bgTitleLb1.mas_bottom).offset(12);
    }];
    
}

#pragma mark - getter
- (UIView *)bgView
{
    if (!_bgView) {
        _bgView = UIView.new;
        UIColor *color1 = Color(@"#FF4868");
        UIColor *color2 = Color(@"#FE53B0");
        [_bgView setupGradientViewUpDownWithColors:@[color1,color2]];
        GCViewRadius(_bgView, 10);
        
    }
    return _bgView;
}


- (UIView *)textBgView
{
    if (!_textBgView) {
        _textBgView = UIView.new;
        _textBgView.backgroundColor = [UIColor colorWithWhite:1 alpha:0.3];
        GCViewRadius(_textBgView, 10);
        
    }
    return _textBgView;
}

/// 播放时间 减的时间
/// @param recordTime 时间
- (NSString *)getPlaySecShowStrWithSec:(CGFloat)recordTime {
    
    CGFloat showTimeSec =  self.record.finishRecordDuration - recordTime;
//    CGFloat showTimeSec = recordTime;
    int min = showTimeSec/60;
    int sec = (int)showTimeSec%60;
    return  [NSString stringWithFormat:@"%02d:%02d",min,sec];
}

/// 播放时间 正序时间
/// @param recordTime 时间
- (NSString *)getRecordSecShowStrWithSec:(CGFloat)recordTime {
    
    CGFloat showTimeSec =  recordTime;
    
    int min = showTimeSec/60;
    int sec = (int)showTimeSec%60;
    return  [NSString stringWithFormat:@"%02d:%02d",min,sec];
}

#pragma mark- Record Delegate
///开始录音失败 error code ：MWAmrRecordErrorCode
- (void)amrRecordWillStartRecord:(MWAmrRecord *)record error:(NSError *)error {
    LHLog(@"");
    [self.voiceEditV stopAnimation];
}

///开始录音
- (void)amrRecordDidStartRecord:(MWAmrRecord *)record {
    LHLog(@"");
    [self.voiceEditV beginAnimation];
}

/// 录音进度
/// @param record record
/// @param progress 当前时间/recordMaxDura
/// @param recordTime 当前录制时间
/// @param level 麦克风输入音量等级 [0...1]
- (void)amrRecord:(MWAmrRecord *)record recordingProgress:(CGFloat)progress recordTime:(float)recordTime volumeLevel:(float)level {

    [self.voiceEditV updateTime:[self getRecordSecShowStrWithSec:recordTime]];
}

///录音停止，可能是达到最大时间后停止
- (void)amrRecordDidStopRecord:(MWAmrRecord *)record error:(NSError * __nullable)error {
    LHLog(@"");
    [self.voiceEditV stopAnimation];
    if (error) {
        [Global_lh_Current_VC.view showmsg:(@"音频最短不得低于5s哦~")];
    } else {
        [self.voiceEditV showRecordUI:NO];
        [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
    }
   
}
#pragma mark- Record play
///开始播放
- (void)amrRecordVoiceDidPlay:(MWAmrRecord *)record {
    LHLog(@"");
}
///手动停止播放
- (void)amrRecordVoiceDidStopPlay:(MWAmrRecord *)record {
    
    [self.voiceEditV stopPlay];
    
    [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
}
///播放完成
- (void)amrRecordVoiceDidPlayFinished:(MWAmrRecord *)record {
    
    
    [self.voiceEditV stopPlay];
    [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
    
    
}
//播放进度
- (void)amrRecordVoicePlayProgress:(float)progress {
    
    if (self.record.isPlayingRecord) {
        CGFloat recordTime = self.record.finishRecordDuration*progress;
        [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:recordTime]];
    }
   
}

#pragma mark- Event
/// 换一批内容
- (void)changeTextAction {
    [self requestVoiceSignText];// 刷新语音签名文本
}

// 进入后台
-(void)applicationDidEnterBackgroundNotification{
    if (self.voiceEditV.status == GCVoiceEditTypeRecording) {
        [self.voiceEditV showRecordUI:YES];
        self.record = nil;
    }
    [self stopPlayAndStopUI];
}
/// 自定义返回
- (void)cusBackAction {
    
    if (self.record.finishRecordDuration > 0) {
        //提示
        [MWAlerter alertTitle:@"温馨提示" msg:@"退出将会清除当前语音,是否确认退出" leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
            [self stopPlayAndStopUI];
            [self.navigationController popViewControllerAnimated:YES];
        } hideWhenTouchOutside:NO];
    } else {
        [self stopPlayAndStopUI];
        [self.navigationController popViewControllerAnimated:YES];
    }
}

/// 刷新语音签名内容
-(void)reloadVoiceSignText{
    if (self.voiceSignTextArr.count > 0) {
        int random = [NSString gc_getRandomNumber:0 to:self.voiceSignTextArr.count - 1];
        NSString *text = self.voiceSignTextArr[random];
        self.contentLab.text = text;
    }
}

// 停止播放
-(void)stopPlayAndStopUI{
    // 声音停止
    [self.record stopPlayRecorder];
    // UI停止
    [self.voiceEditV stopPlay];
    [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = Color(@"#333333");
        _titleLab.font = Fnt(16);
        _titleLab.text = @"语音签名";
    }
    return _titleLab;
}
        
 
- (UIButton *)changeBtn {
    if (!_changeBtn) {
        _changeBtn = [UIButton new];
        [_changeBtn addTarget:self action:@selector(changeTextAction)  forControlEvents:UIControlEventTouchUpInside];
       // [_changeBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        //[_changeBtn setImage:[UIImage imageNamed:@"voiceEditRefreshSmall"] forState:UIControlStateNormal];
        [_changeBtn setImage:[UIImage imageNamed:@"refresh_small"] forState:UIControlStateNormal];
        _changeBtn.titleLabel.font = Fnt(12);
        [_changeBtn setTitle:@"换一批" forState:UIControlStateNormal];
        [_changeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        _changeBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 10);
        
        [_changeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
    }
    return _changeBtn;
}
        
 

- (UILabel *)contentLab
{
    if (!_contentLab) {
        _contentLab = UILabel.new;
        _contentLab.textColor = UIColor.whiteColor;
        _contentLab.font = Fnt(10);
        _contentLab.numberOfLines = 9;
    }
    return _contentLab;
}

/*
- (YYLabel *)contentLab {
    if (!_contentLab) {
        _contentLab = [[YYLabel alloc] init];
        _contentLab.textColor = GCColor_Text1;
        _contentLab.font = Fnt(14);
        _contentLab.textContainerInset = UIEdgeInsetsMake(24, 18, 24, 18);
        _contentLab.backgroundColor = [UIColor whiteColor];
        _contentLab.numberOfLines = 0;
    }
    return _contentLab;
}*/

- (QX9_GCVoiceEditBottomView_MY7 *)voiceEditV {
    if (!_voiceEditV) {
        
        __weak typeof(self) weakSelf = self;
        _voiceEditV = [[QX9_GCVoiceEditBottomView_MY7 alloc] init];
        
        __weak typeof(_voiceEditV) weakVoiceEditV = _voiceEditV;
        [_voiceEditV setCompleteBlk:^(CGFloat time) {
           //完成
        }];
        [_voiceEditV setPlayBlk:^(BOOL isPlay) {
           //播放暂停
            if (isPlay) {
                
            } else {
                [weakVoiceEditV updateTime:[weakSelf getPlaySecShowStrWithSec:0]];
            }
            [weakSelf.record playFilePath:weakSelf.record.wavRecordPath withPlayBack:YES];
        }];
        WeakSelf(self);
        //提交
        [_voiceEditV setSubmitBlk:^(UIButton * _Nonnull button) {
            StrongSelf(self);
            self.tempSubmintBtn = button;
            NSString * voicePath = self.record.wavRecordPath;
            NSData * voiceData = [NSData dataWithContentsOfFile:voicePath];
            [self stopPlayAndStopUI];
            [self requestUploadVoiceSignWithFileData:voiceData len:self.record.finishRecordDuration];
        }];
        
        [_voiceEditV setBeginRecordBlk:^(BOOL beginRecord) {
            if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
                //录音
                 if (beginRecord) {
                     [weakSelf.record startRecording];
                     [weakSelf checkMicro];
                 } else {
                     [weakVoiceEditV updateTime:[weakSelf getPlaySecShowStrWithSec:0]];
                     [weakSelf.record stopRecording];
                 }
            }
           

        }];
        
        [_voiceEditV setStatusChangeBlk:^(GCVoiceEditType status) {
            if (status == GCVoiceEditTypeRecording) {
                weakSelf.changeBtn.enabled = NO;
            } else {
                weakSelf.changeBtn.enabled = YES;
            }
        }];
        // 重新录制
        [_voiceEditV setReRecordBlk:^{
            StrongSelf(self);
            [self stopPlayAndStopUI];
            self.record = nil;
        }];
    }
    return _voiceEditV;
}
- (MWAmrRecord *)record {
   if (!_record) {
       _record = [[MWAmrRecord alloc] init];
       MWAmrRecordConfig * config = [[MWAmrRecordConfig alloc] init];
       config.recordMinDura = 5;
       config.recordMaxDura = 60;// 阿里云限制1分钟
       _record.recordConfig = config;
       _record.delegate = self;
   }
   return _record;
}
- (NSMutableArray *)voiceSignTextArr {
    if (!_voiceSignTextArr) {
        _voiceSignTextArr = [[NSMutableArray alloc] init];
    }
    return _voiceSignTextArr;
}
#pragma mark - action
// 检查麦克风权限
-(void)checkMicro{
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Microphone];
    if (!permission) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Microphone completion:^(BOOL granted, BOOL firstTime) {
            if (!granted) {
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的麦克风。点击“设置”前往系统设置允许%@访问您的麦克风",@"LeHuan",@"LeHuan"];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    
                } hideWhenTouchOutside:YES];
            }
        }];
        return;
    }
}
#pragma mark -- 接口

// 获取语音签名文本
-(void)requestVoiceSignText{
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            NSDictionary *dic = response.data;
            if (dic[@"text"]) {
                self.voiceSignTextArr = [NSMutableArray arrayWithArray:dic[@"text"]];
                [self reloadVoiceSignText];
            }
        }
    }]getVoiceSignRecordText];
}
// 上传语音签名文件
-(void)requestUploadVoiceSignWithFileData:(NSData *)fileData len:(int32_t)len {
    self.tempSubmintBtn.enabled = NO;
    [self.api uploadVoiceSignFileData:fileData progress:^(float progress) {
        
    } completion:^(NSString *url) {
        [self requestUploadVoiceSignWithVoiceUrl:url len:len];
    }];
}
// 上传语音签名
-(void)requestUploadVoiceSignWithVoiceUrl:(NSString *)voiceUrl len:(int32_t)len {
    WeakSelf(self);
    self.tempSubmintBtn.enabled = NO;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            [self requestUpdateUserInfoWithVoiceUrl:voiceUrl];
        }
        self.tempSubmintBtn.enabled = YES;
    }]setVoiceSignRecordWithText:self.contentLab.text voiceUrl:voiceUrl len:len];
}
// 更新本地用户信息
-(void)requestUpdateUserInfoWithVoiceUrl:(NSString *)voiceUrl{
    // 1、更新本地用户数据
    TAUserModel *userModel = MWCache.user;
    userModel.voiceSignature = voiceUrl;
    userModel.voiceLen = ceilf(self.record.finishRecordDuration);
    MWCache.user = userModel;
    
    [Global_lh_Current_VC.view showmsg:(@"语音签名已上传，等待审核中")];
    [self.navigationController popViewControllerAnimated:YES];
}
@end
