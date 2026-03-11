//
//  GCAccostVoiceEditViewController.m
//  AFBrowser
//
//  Created by pst on 2022/5/11.
//

#import "QX9_GCAccostVoiceEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/UIButton+Extension.h>
#import <YYText/YYText.h>
#import "QX9_GCVoiceEditBottomView_MY7.h"
#import <MWAmrRecord/MWAmrRecord.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "TCYGCAccostPlayVoiceView.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCAccostVoiceEditViewController_MY7 ()<MWAmrRecordDelegate>

/* 居中的父视图 */
@property(nonatomic,strong)UIView *centerBgView;
/// 播放录制底部视图
@property (nonatomic, strong) QX9_GCVoiceEditBottomView_MY7 * voiceEditV;
/* 波浪形播放view */
@property(nonatomic,strong)GCAccostPlayVoiceView *playVoiceView;
/// 录音
@property (nonatomic, strong) MWAmrRecord * record;
/* 提交语音按钮，防抖 */
@property(nonatomic,strong)UIButton *tempSubmitBtn;
@end

@implementation QX9_GCAccostVoiceEditViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self configSubview];
    // 进入后台通知
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationDidEnterBackgroundNotification object:nil];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(applicationDidEnterBackgroundNotification) name:UIApplicationWillResignActiveNotification object:nil];
}
-(void)viewWillDisappear:(BOOL)animated{
    [super viewWillDisappear:animated];
    [self stopPlayAndStopUI];
}
-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}
- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark - UI

- (void)configSubview {
    self.view.backgroundColor = GCColor_Background;
    [self initNavigationItemWithTitle:@"语音搭讪录制" backgroundColor:nil showLine:NO];
    // 返回按钮
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] style:(UIBarButtonItemStylePlain) target:self action:@selector(cusBackAction)];
    
    // 录制、播放的父视图，居中
    [self.view addSubview:self.centerBgView];
    [self.centerBgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.offset(0);
        make.centerY.centerX.offset(0);
        make.height.mas_equalTo(36 + 68 + 100);
    }];
    // 波浪线播放view
    [self.centerBgView addSubview:self.playVoiceView];
    [self.playVoiceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.centerX.offset(0);
        make.height.mas_equalTo(36);
        
    }];
    // 录制view
    [self.centerBgView addSubview:self.voiceEditV];
    self.voiceEditV.isHideTime = YES;
    [self.voiceEditV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.playVoiceView.mas_bottom).mas_offset(28);
        make.left.right.bottom.centerX.offset(0);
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
    // 语音josn
    self.playVoiceView.hidden = NO;
    [self.playVoiceView updateShowTime:(int32_t)recordTime%60 isPlayAnimation:YES];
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
        
        if (self.record.finishRecordDuration >= 5) {
            // 语音josn
            self.playVoiceView.hidden = NO;
            [self.playVoiceView updateShowTime:self.record.finishRecordDuration isPlayAnimation:NO];
        }
        else{
            // 语音josn
            self.playVoiceView.hidden = YES;
        }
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
    
    // 语音josn
    if (record.finishRecordDuration >= 5) {
        self.playVoiceView.hidden = NO;
        [self.playVoiceView updateShowTime:(int)record.finishRecordDuration isPlayAnimation:NO];
    }
    else{
        self.playVoiceView.hidden = YES;
    }
    
}
///播放完成
- (void)amrRecordVoiceDidPlayFinished:(MWAmrRecord *)record {
    
    
    [self.voiceEditV stopPlay];
    [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
    // 语音josn
    if (record.finishRecordDuration >= 5) {
        self.playVoiceView.hidden = NO;
        [self.playVoiceView updateShowTime:(int)self.record.finishRecordDuration isPlayAnimation:NO];
    }
    else{
        self.playVoiceView.hidden = YES;
    }
}
//播放进度
- (void)amrRecordVoicePlayProgress:(float)progress {
    
    if (self.record.isPlayingRecord) {
        CGFloat recordTime = self.record.finishRecordDuration*progress;
        [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:recordTime]];
        // 语音josn
        self.playVoiceView.hidden = NO;
        [self.playVoiceView updateShowTime:(int)self.record.finishRecordDuration - self.record.finishRecordDuration*progress isPlayAnimation:YES];
    }
   
}

#pragma mark - 通知
// 进入后台
-(void)applicationDidEnterBackgroundNotification{
    
    if (self.voiceEditV.status == GCVoiceEditTypeRecording) {
        [self.voiceEditV showRecordUI:YES];
        self.record = nil;
    }
    [self stopPlayAndStopUI];
}

#pragma mark- event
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

// 停止播放
-(void)stopPlayAndStopUI{
    // 声音停止
    [self.record stopPlayRecorder];
    // UI停止
    [self.voiceEditV stopPlay];
    [self.voiceEditV updateTime:[self getPlaySecShowStrWithSec:0]];
    
    // 语音josn
    if (self.record.finishRecordDuration >= 5) {
        self.playVoiceView.hidden = NO;
        [self.playVoiceView updateShowTime:(int)self.record.finishRecordDuration isPlayAnimation:NO];
    }
    else{
        self.playVoiceView.hidden = YES;
    }
}
#pragma mark - lazy
-(UIView *)centerBgView{
    if (!_centerBgView) {
        _centerBgView = [UIView new];
        _centerBgView.userInteractionEnabled = YES;
    }
    return _centerBgView;
}
-(GCAccostPlayVoiceView *)playVoiceView{
    if (!_playVoiceView) {
        _playVoiceView = [[GCAccostPlayVoiceView alloc] initWithFrame:CGRectZero viewType:GCAccostPlayVoiceViewTypeEdit];
        _playVoiceView.userInteractionEnabled = NO;
        _playVoiceView.hidden = YES;
    }
    return _playVoiceView;
}
// 录制view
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
                // 语音josn
                if (weakSelf.record.finishRecordDuration >= 5) {
                    weakSelf.playVoiceView.hidden = NO;
                    [weakSelf.playVoiceView updateShowTime:(int)weakSelf.record.finishRecordDuration isPlayAnimation:NO];
                }
                else{
                    weakSelf.playVoiceView.hidden = YES;
                }
            }
            [weakSelf.record playFilePath:weakSelf.record.wavRecordPath withPlayBack:YES];
        }];
        WeakSelf(self);
        //提交
        [_voiceEditV setSubmitBlk:^(UIButton * _Nonnull button) {
            StrongSelf(self);
            self.tempSubmitBtn = button;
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
                     
                     // 语音josn
                     if (weakSelf.record.finishRecordDuration >= 5) {
                         weakSelf.playVoiceView.hidden = NO;
                         [weakSelf.playVoiceView updateShowTime:(int)weakSelf.record.finishRecordDuration isPlayAnimation:NO];
                     }
                     else{
                         weakSelf.playVoiceView.hidden = YES;
                     }
                 }
            }
           

        }];
        // 录制状态改变
        [_voiceEditV setStatusChangeBlk:^(GCVoiceEditType status) {
            
        }];
        // 重新录制
        [_voiceEditV setReRecordBlk:^{
            StrongSelf(self);
            [self stopPlayAndStopUI];
            self.record = nil;
            // 语音josn
            if (self.record.finishRecordDuration >= 5) {
                self.playVoiceView.hidden = NO;
                [self.playVoiceView updateShowTime:(int)self.record.finishRecordDuration isPlayAnimation:NO];
            }
            else{
                self.playVoiceView.hidden = YES;
            }
        }];
    }
    return _voiceEditV;
}
- (MWAmrRecord *)record {
   if (!_record) {
       _record = [[MWAmrRecord alloc] init];
       MWAmrRecordConfig * config = [[MWAmrRecordConfig alloc] init];
       config.recordMinDura = 5;
       config.recordMaxDura = 60;
       _record.recordConfig = config;
       _record.delegate = self;
   }
   return _record;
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
// 上传语音文件
-(void)requestUploadVoiceSignWithFileData:(NSData *)fileData len:(int32_t)len {
    self.tempSubmitBtn.enabled = NO;
    [[self.api makeHudOption:MWProgressHudOptionAll] uploadVoiceSignFileData:fileData progress:^(float progress) {
        
    } completion:^(NSString *url) {
        [self requestUploadAccostVoiceWithVoiceUrl:url len:len];
    }];
}
// 更新语音搭讪语
-(void)requestUploadAccostVoiceWithVoiceUrl:(NSString *)voiceUrl len:(int32_t)len {
    WeakSelf(self);
    self.tempSubmitBtn.enabled = NO;
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [self.navigationController popViewControllerAnimated:YES];
            MWToast.priority(MWToastPriorityConcurrence).showMsg(@"自定义搭讪语已上传，等待审核中");
        }
        StrongSelf(self);
        self.tempSubmitBtn.enabled = YES;
    }]updateAccostWithOperateType:self.model.content.length ? GCOperateTypeUpdate : GCOperateTypeInsert accostType:GCAccostTypeVoice content:voiceUrl rid:self.model.rId duration:len * 1000];
}

@end
