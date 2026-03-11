//
//  GCEditInfoVoiceSignView.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoVoiceSignView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <AFModule/AFTimer.h>


@interface QX9_GCEditInfoVoiceSignView_MY7 ()
/* 播放/暂停图片 */
@property(nonatomic,strong)UIImageView *playOrStopImg;
@property (nonatomic, strong) UIButton * playBtn;// 播放 暂停
@property (nonatomic, strong) UILabel *duraLab;///语音时间
/** 音频数据 */
@property (nonatomic, strong) MWAudioItem *audioItem;
/** timer */
@property (nonatomic, strong) AFTimer *timer;
/** 倒计时时长 */
@property (nonatomic, assign) int32_t timesLen;

/* 语音路径 */
@property(nonatomic,copy)NSString *voiceUrl;
/* 语音时长 */
@property(nonatomic,assign)int32_t voiceLen;
/* 是否播放中 */
@property(nonatomic,assign)BOOL isPlaying;
@end

@implementation QX9_GCEditInfoVoiceSignView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

///背景图片
+(UIImage *)btnBgImage {
    static UIImage *_btnBgImage;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#FFF6E9", 1.0),GCColorFromStringA(@"#FFDCE4", 1.0)];
        _btnBgImage = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(43, 18) cornerRadiusArray:@[@9,@9,@9,@9]];
    });

    return _btnBgImage;
}

#pragma mark -- data
/**
 *  更新语音数据
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen{
    self.voiceUrl = voiceUrl;
    self.voiceLen = voiceLen;
    if (!self.isPlaying) {
        self.duraLab.text = [NSString stringWithFormat:@"%d\"",voiceLen];
    }
    [self setAudioPlayer];
}
#pragma mark -- UI

-(void)configSubviews{
    [self playBtn];
    [self playOrStopImg];
    [self duraLab];
    [self timer];
}
-(UIImageView *)playOrStopImg{
    if (!_playOrStopImg) {
        _playOrStopImg = [UIImageView new];
//        _playOrStopImg.contentMode = UIViewContentModeScaleAspectFit;
        _playOrStopImg.image = [GCModuleService imageNamed:@"voice_sign_play"];
        [self.playBtn addSubview:_playOrStopImg];
        [_playOrStopImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(18, 18));
            make.centerY.equalTo(self.playBtn.mas_centerY);
            make.left.mas_equalTo(0);
//            make.top.mas_equalTo(1);
//            make.bottom.mas_equalTo(-1);
        }];
    }
    return _playOrStopImg;
}
/** playBtn */
-(UIButton *)playBtn{
    if (!_playBtn) {
        _playBtn = [UIButton new];
        GCViewRadius(_playBtn, 9);
        [_playBtn addTarget:self action:@selector(playClicked:) forControlEvents:UIControlEventTouchUpInside];
//        [_playBtn setBackgroundColor:GCColor_Main];
        [_playBtn setImage:[QX9_GCEditInfoVoiceSignView_MY7 btnBgImage] forState:0];
        [self addSubview:_playBtn];
        [_playBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _playBtn;
}
/** duraLab */
-(UILabel *)duraLab{
    if (!_duraLab) {
        _duraLab = [UILabel new];
        _duraLab.textColor = GCColorFromStringA(@"F53A67", 0.7);
        _duraLab.font = GCFont_GilroyBold(10);
        [self.playBtn addSubview:_duraLab];
        [_duraLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.playOrStopImg.mas_right).mas_offset(4);
            make.height.mas_equalTo(22);
            make.centerY.equalTo(self.playBtn.mas_centerY);
            make.right.mas_equalTo(0);
        }];
    }
    return _duraLab;
}
// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerClicked) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}
#pragma mark -- action
// 倒计时
-(void)timerClicked{
    if (self.timesLen == 0) {
        [self stopPlayWithUpdateUI];
    }
    else{
        self.timesLen --;
    }
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",self.timesLen];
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

// 点击播放/暂停
-(void)playClicked:(UIButton *)button{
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

/// 开始更新UI
- (void)startPlayWithUpdateUI {
    self.playOrStopImg.image = [GCModuleService imageNamed:@"voice_sign_stop"];
    // 时间文本
    self.timesLen = self.voiceLen;
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",self.timesLen];
    // 定时器
    [self.timer fire];
}

/// 停止播放更新UI
- (void)stopPlayWithUpdateUI {
    self.playOrStopImg.image = [GCModuleService imageNamed:@"voice_sign_play"];
    // 时间文本
    self.timesLen = self.voiceLen;
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",self.timesLen];
    // 定时器
    [self.timer invalidate];
    // 按钮状态
    self.playBtn.selected = NO;
}

// 停止播放
-(void)stopPlay{
    [MWAudioPlayer stop];
}
#pragma mark -- dealloc

-(void)dealloc{
    [self.audioItem removeObserverBlocks];
}
@end
