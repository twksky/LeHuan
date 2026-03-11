//
//  GCVoiceSignatureViewController.m
//  GCMine
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCVoiceSignatureViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/UIButton+Extension.h>
#import <YYText/YYText.h>
#import "QX9_GCVoiceEditBottomView_MY7.h"
#import <MWAmrRecord/MWAmrRecord.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCVoiceSignatureViewController_MY7 ()<MWAmrRecordDelegate>

/// 标题
@property (nonatomic, strong) UILabel * titleLab;
/// 换一个按钮
@property (nonatomic, strong) UIButton * changeBtn;
/// 内容显示
@property (nonatomic, strong) YYLabel  * contentLab;
/* 提交录音按钮 */
@property(nonatomic,strong)UIButton *tempSubmintBtn;
/// 播放录制底部视图
@property (nonatomic, strong) QX9_GCVoiceEditBottomView_MY7 * voiceEditV;
/// 录音
@property (nonatomic, strong) MWAmrRecord * record;
/** 语音签名文本 */
@property (nonatomic, strong) NSMutableArray *voiceSignTextArr;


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
    [self initNavigationItemWithTitle:@"" backgroundColor:nil showLine:NO];
    self.view.backgroundColor = GCColor_Background;
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(cusBackAction)];
    
    [self.view addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.top.offset(8 + NaviBar_H);
    }];
    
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
    
    [self.view addSubview:self.voiceEditV];
    [self.voiceEditV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.bottom.offset(-(86 + SafeArea_H));
    }];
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
    NSLog(@"");
    [self.voiceEditV stopAnimation];
}

///开始录音
- (void)amrRecordDidStartRecord:(MWAmrRecord *)record {
    NSLog(@"");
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
    NSLog(@"");
    [self.voiceEditV stopAnimation];
    if (error) {
        MWToast.showMsg(@"音频最短不得低于5s哦~");
    } else {
        [self.voiceEditV showRecordUI:NO];
        [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
    }
   
}
#pragma mark- Record play
///开始播放
- (void)amrRecordVoiceDidPlay:(MWAmrRecord *)record {
    NSLog(@"");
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
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Semibold(26);
        _titleLab.text = @"读一段话";
    }
    return _titleLab;
}
        
 
- (UIButton *)changeBtn {
    if (!_changeBtn) {
        _changeBtn = [UIButton new];
        [_changeBtn addTarget:self action:@selector(changeTextAction)  forControlEvents:UIControlEventTouchUpInside];
        [_changeBtn setBackgroundImage:[UIImage imageWithColor:[UIColor whiteColor]] forState:UIControlStateNormal];
        [_changeBtn setImage:[GCMineModuleService imageNamed:@"voiceEditRefreshSmall"] forState:UIControlStateNormal];
        _changeBtn.titleLabel.font = GCFont_Regular(12);
        [_changeBtn setTitle:@"换一批" forState:UIControlStateNormal];
        [_changeBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _changeBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 10);
        
        [_changeBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:0];
    }
    return _changeBtn;
}
        
 
- (YYLabel *)contentLab {
    if (!_contentLab) {
        _contentLab = [[YYLabel alloc] init];
        _contentLab.textColor = GCColor_Text1;
        _contentLab.font = GCFont_Regular(14);
        _contentLab.textContainerInset = UIEdgeInsetsMake(24, 18, 24, 18);
        _contentLab.backgroundColor = [UIColor whiteColor];
        _contentLab.numberOfLines = 0;
    }
    return _contentLab;
}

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
                NSString *msg = [NSString stringWithFormat:@"%@需要访问您的麦克风。点击“设置”前往系统设置允许%@访问您的麦克风",kAppName,kAppName];
                
                [MWAlerter alertTitle:nil msg:msg leftTitle:@"取消" leftAction:nil rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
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
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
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
    [[self.api makeHudOption:MWProgressHudOptionAll] uploadVoiceSignFileData:fileData progress:^(float progress) {
        
    } completion:^(NSString *url) {
        [self requestUploadVoiceSignWithVoiceUrl:url len:len];
    }];
}
// 上传语音签名
-(void)requestUploadVoiceSignWithVoiceUrl:(NSString *)voiceUrl len:(int32_t)len {
    WeakSelf(self);
    self.tempSubmintBtn.enabled = NO;
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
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
    GCUserModel *userModel = MWCache.user;
    userModel.voiceSignature = voiceUrl;
    userModel.voiceLen = ceilf(self.record.finishRecordDuration);
    MWCache.user = userModel;
    
    MWToast.showMsg(@"语音签名已上传，等待审核中");
    [self.navigationController popViewControllerAnimated:YES];
}
@end
