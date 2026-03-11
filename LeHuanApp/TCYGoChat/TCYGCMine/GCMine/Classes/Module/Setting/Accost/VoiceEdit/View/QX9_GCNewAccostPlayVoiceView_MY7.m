//
//  QX9_GCNewAccostPlayVoiceView_MY7.m
//  GCMine
//
//  Created by Apple on 2024/5/13.
//

#import "QX9_GCNewAccostPlayVoiceView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <AFModule/AFTimer.h>
#import "TCYGCAccostListModel.h"
#import "QX9_GCAccostVoiceEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCNewAccostPlayVoiceView_MY7 ()

@property (nonatomic, strong) GCAccostItemModel *model;

@property (nonatomic, strong) UIButton * playBtn;// 播放 暂停
///进度条
@property (nonatomic, strong) UIProgressView *progressView;

@property (nonatomic, strong) UILabel *timeLabel;

/* 语音路径 */
@property(nonatomic,copy)NSString *voiceUrl;
/* 语音时长 */
@property(nonatomic,assign)int32_t voiceLen;

/** 音频数据 */
@property (nonatomic, strong) MWAudioItem *audioItem;

/* 是否播放中 */
@property(nonatomic,assign)BOOL isPlaying;

/** timer */
@property (nonatomic, strong) AFTimer *timer;

/** 倒计时时长 */
@property (nonatomic, assign) int32_t timesLen;

@property (nonatomic, strong)UILabel *statusLb;

@property (nonatomic, strong)UIImageView *selectIcon;

@end

@implementation QX9_GCNewAccostPlayVoiceView_MY7

#pragma mark -- dealloc

-(void)dealloc{
    [self.audioItem removeObserverBlocks];
}

- (instancetype)init
{
    self = [super init];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews
{
    
    [self addSubview:self.selectIcon];
    [self.selectIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self).offset(-26);
        make.centerY.equalTo(self.mas_centerY);
        make.width.height.equalTo(@(20));
    }];
    
    [self addSubview:self.statusLb];
    [self.statusLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self).offset(-62);
        make.centerY.equalTo(self.mas_centerY);
    }];
    
    [self addSubview:self.playBtn];
    [self addSubview:self.timeLabel];
    [self addSubview:self.progressView];
    
    CGFloat topOffsetY = 0;
    CGFloat bottomOffsetY = 15;
    CGFloat btnH = 26;
    CGFloat offsetX = 16;
    CGFloat viewH = topOffsetY + btnH + bottomOffsetY;
    self.frame = CGRectMake(0, 0, Screen_W-offsetX*2 , viewH);
    
    [self.playBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(10);
        make.width.height.equalTo(@(btnH));
    }];
    
    [self.progressView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(self.playBtn.mas_right).offset(8);
        make.right.offset(-50-100);
    }];
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(self.progressView.mas_right).offset(5);
    }];
    
    // boxView添加长按手势
    UILongPressGestureRecognizer *longPress = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
    [longPress setMinimumPressDuration:0.3f];
    [self addGestureRecognizer:longPress];
    
    UITapGestureRecognizer *tapPress = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapPressAction:)];
    [self addGestureRecognizer:tapPress];
}

- (void)tapPressAction:(UITapGestureRecognizer *)sender {
    if (_model.status == GCAccostStatuTypeSuccess) {
        [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
            
            [[NSNotificationCenter defaultCenter] postNotificationName:@"GCAccostViewController_requestAccostList" object:nil];
            
        }]choiceUserPickupAccostType:GCAccostTypeVoice rid:self.model.rId];
    }
}

/// 长按事件
- (void)longPressAction:(UILongPressGestureRecognizer *)sender {
    if (self.model.rId <= 0) {
        return;
    }
    if (self.model.status != GCAccostStatuTypeSuccess){
        return;
    }
    if (sender.state == UIGestureRecognizerStateBegan) {
        [MWAlerter alertSheetTitle:@"" items:@[@"修改", @"删除"] itemAction:^(MWAlerter *alerter, NSInteger index) {
            if (index == 0) {
                QX9_GCAccostVoiceEditViewController_MY7 *vc = QX9_GCAccostVoiceEditViewController_MY7.new;
                vc.model = self.model;
                [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
            } else if (index == 1) {
                [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
                    if (response.isSuccess) {
                        // 请求列表数据，刷新
//                        [self requestAccostList];
                        [[NSNotificationCenter defaultCenter] postNotificationName:@"GCAccostViewController_requestAccostList" object:nil];
                    }
                }]updateAccostWithOperateType:GCOperateTypeDelete accostType:self.model.type content:self.model.content rid:self.model.rId duration:self.model.duration];
            } else {
                
            }
        }];
    }
}


#pragma mark - getter

-(UIButton *)playBtn{
    if (!_playBtn) {
        _playBtn = [UIButton new];
        GCViewRadius(_playBtn, 9);
        [_playBtn addTarget:self action:@selector(playClicked:) forControlEvents:UIControlEventTouchUpInside];
        //        [_playBtn setBackgroundColor:GCColor_Main];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"edit_voice_stop"] forState:UIControlStateNormal];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"edit_voice_play"] forState:UIControlStateSelected];
        
    }
    return _playBtn;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] init];
        UIColor *color = [UIColor colorWithHexString:@"#FF2C8F"];
        _progressView.progressTintColor = color;
        _progressView.trackTintColor    = [UIColor colorWithHexString:@"#DFDFDF"];
    }
    return _progressView;
}

- (UILabel *)timeLabel
{
    if (!_timeLabel) {
        _timeLabel = UILabel.new;
        _timeLabel.font = GCFont(12);
        _timeLabel.textColor = [UIColor colorWithHexString:@"#B6B6B6"];
    }
    return _timeLabel;
}

// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerClicked) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

#pragma mark - 语音播放相关

// 倒计时
-(void)timerClicked{
    if (self.timesLen == 0) {
        [self stopPlayWithUpdateUI];
       
    }
    else{
        self.timesLen --;
        if (self.voiceLen <= 0) {
            self.progressView.progress = 0;
        }else{
            CGFloat progress = (self.voiceLen - self.timesLen)/(float)self.voiceLen;
            self.progressView.progress = progress >= 0.0 ? progress : 0.0;
        }
    }
}

// 设置语音播放
-(void)setAudioPlayer{
    WeakSelf(self);
    MWAudioItem *audioItem = [MWAudioItem itemWithUrl:self.voiceUrl duration:self.voiceLen];
    _audioItem = audioItem;
    [MWAudioPlayer preloadingItem:audioItem];// 预加载
//    [self.audioItem removeObserverBlocks];
    [self.audioItem addObserverBlockForKeyPath:GCKeyPath(self.audioItem, status) block:^(id  _Nonnull obj, NSNumber *  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        StrongSelf(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            switch (newVal.integerValue) {
                    // 播放中
                case MWPlayerStatusPlaying: {
                    self.isPlaying = YES;
                    [self startPlayWithUpdateUI];
                }
                    break;
                    
                    // 播放/下载失败
                case MWPlayerStatusFailed:
                case MWPlayerStatusNormal: {
                    self.isPlaying = NO;
                    [self stopPlayWithUpdateUI];
                }
                    break;
                    
                    // 默认状态
                default:{
                    self.isPlaying = NO;
                }
                    break;
            }
        });
    }];
}


/// 开始更新UI
- (void)startPlayWithUpdateUI {
   
    // 时间文本
    self.timesLen = self.voiceLen;
   
    
    
    // 定时器
    [self.timer fire];
}

/// 停止播放更新UI
- (void)stopPlayWithUpdateUI {
    
    // 时间文本
    self.timesLen = self.voiceLen;
    self.progressView.progress = 0;
    // 定时器
    [self.timer invalidate];
    // 按钮状态
    self.playBtn.selected = NO;
}


// 停止播放
-(void)stopPlay{
    [MWAudioPlayer stop];
    
}

#pragma mark - actions

-(void)playClicked:(UIButton *)button
{
    button.selected = !button.selected;
    
    if (button.selected) {
        GCLog(@"语音路径:%@",self.voiceUrl);
        if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
            [MWAudioPlayer playAudioItem:self.audioItem completion:^(NSError *error) {
                GCLog(@"error = %@",error);
            }];
        }
        
    } else {
        [MWAudioPlayer stop];
    }
    
}

/**
 *  更新语音数据
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceModel:(GCAccostItemModel *)model;
{
    _model = model;

    _voiceLen = model.duration/1000.0;
    _voiceUrl = model.content;
    
    self.timeLabel.text = [NSString stringWithFormat:@"%ds",_voiceLen];
    
    [self setAudioPlayer];
    [self updateStatus];
    
    if (model.choiceStatus) {
        _selectIcon.image = [GCModuleService imageNamed:@"icon_select_red_22"];
    }else{
        _selectIcon.image = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
    }
}

- (void)updateStatus
{
    [self.selectIcon setHidden:YES];
    switch (_model.status) {
        case GCAccostStatuTypeNone:
        {
            
            self.statusLb.hidden = YES;
            [self.selectIcon setHidden:YES];
            
        }
            break;
            
        case GCAccostStatuTypeIng:
        {
            self.statusLb.text = @"审核中";
            self.statusLb.textColor = [UIColor colorWithHexString:@"#333333"] ;
            self.statusLb.hidden = NO;
            [self.selectIcon setHidden:YES];
        }
            break;
        case GCAccostStatuTypeSuccess:
        {
            self.statusLb.text = @"审核通过";
            self.statusLb.textColor = [UIColor colorWithHexString:@"#00ff00"] ;
            self.statusLb.hidden = NO;
            [self.selectIcon setHidden:NO];
        }
            break;
        case GCAccostStatuTypeFail:
        {
           // [self.statusBtn setTitle:@"不通过" forState:UIControlStateNormal];
            self.statusLb.text = @"审核失败";
            self.statusLb.textColor = [UIColor colorWithHexString:@"#FF4747"] ;
            self.statusLb.hidden = NO;
            [self.selectIcon setHidden:YES];
        }
            break;
        default:
        {
            self.statusLb.hidden = YES;
            [self.selectIcon setHidden:YES];
        }
            break;
    }
    
   
}

- (UILabel *)statusLb
{
    if (!_statusLb) {
        _statusLb = UILabel.new;
        _statusLb.font = GCFont(14);
        _statusLb.textAlignment = NSTextAlignmentRight;
        
    }
    return _statusLb;
}
-(UIImageView *)selectIcon{
    if (!_selectIcon) {
        _selectIcon = [[UIImageView alloc] init];
        _selectIcon.contentMode = UIViewContentModeScaleToFill;
        _selectIcon.image = [GCModuleService imageNamed:@"icon_unselect_gray_22"];
    }
    return _selectIcon;
}


@end
