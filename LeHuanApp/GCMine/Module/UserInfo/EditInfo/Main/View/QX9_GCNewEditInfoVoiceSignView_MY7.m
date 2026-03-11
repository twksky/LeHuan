//
//  QX9_GCNewEditInfoVoiceSignView_MY7.m
//  GCMine
//
//  Created by Apple on 2024/4/12.
//

#import "QX9_GCNewEditInfoVoiceSignView_MY7.h"
#import "GCPublic.h"
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <AFModule/AFTimer.h>

@interface QX9_GCNewEditInfoVoiceSignView_MY7 ()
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

@end

@implementation QX9_GCNewEditInfoVoiceSignView_MY7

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
    [self addSubview:self.playBtn];
    [self addSubview:self.timeLabel];
    [self addSubview:self.progressView];
    
    CGFloat topOffsetY = 15;
    CGFloat bottomOffsetY = 15;
    CGFloat btnH = 26;
    CGFloat offsetX = 10;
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
        make.right.offset(-50);
    }];
    
    [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(self.progressView.mas_right).offset(5);
    }];
    
}


#pragma mark - getter

-(UIButton *)playBtn{
    if (!_playBtn) {
        _playBtn = [UIButton new];
        GCViewRadius(_playBtn, 9);
        [_playBtn addTarget:self action:@selector(playClicked:) forControlEvents:UIControlEventTouchUpInside];
        //        [_playBtn setBackgroundColor:GCColor_Main];
        [_playBtn setImage:[UIImage imageNamed:@"edit_voice_stop"] forState:UIControlStateNormal];
        [_playBtn setImage:[UIImage imageNamed:@"edit_voice_play"] forState:UIControlStateSelected];
        
    }
    return _playBtn;
}

- (UIProgressView *)progressView {
    if (!_progressView) {
        _progressView = [[UIProgressView alloc] init];
        UIColor *color = Color(@"#FF2C8F");
        _progressView.progressTintColor = color;
        _progressView.trackTintColor    = Color(@"#DFDFDF");
    }
    return _progressView;
}

- (UILabel *)timeLabel
{
    if (!_timeLabel) {
        _timeLabel = UILabel.new;
        _timeLabel.font = Fnt(12);
        _timeLabel.textColor = Color(@"#B6B6B6");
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
        LHLog(@"语音路径:%@",self.voiceUrl);
        if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
            [MWAudioPlayer playAudioItem:self.audioItem completion:^(NSError *error) {
                LHLog(@"error = %@",error);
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
-(void)updateVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen
{
    _voiceLen = voiceLen;
    _voiceUrl = voiceUrl;
    
    self.timeLabel.text = [NSString stringWithFormat:@"%ds",voiceLen];
    
    [self setAudioPlayer];
    
}

@end
