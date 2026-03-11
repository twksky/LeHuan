//
//  GCAccostPlayVoiceView.m
//  AFBrowser
//
//  Created by pst on 2022/5/13.
//

#import "GCAccostPlayVoiceView.h"
#import "GCPublic.h"
#import <YYCategories/NSObject+YYAddForKVO.h>
#import <MWPlayer/MWAudioPlayer.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <AFModule/AFTimer.h>

@interface GCAccostPlayVoiceView()
/* 页面类型 */
@property(nonatomic,assign)GCAccostPlayVoiceViewType viewType;

@property(nonatomic,strong)UIImageView *tipBgImg;/// 气泡
@property (nonatomic, strong) UILabel *duraLab;///语音时间
@property (nonatomic, strong) UIImageView *wavImgV;///
@property (nonatomic, strong) MOAnimationView *animationView;///

/** 音频数据 */
@property (nonatomic, strong) MWAudioItem *audioItem;
/** timer */
@property (nonatomic, strong) AFTimer *timer;
/** 语音时长 */
@property (nonatomic, assign) int32_t voiceLen;
/** 倒计时时长 */
@property (nonatomic, assign) int32_t timesLen;
/* 是否点击播放，默认NO */
@property(nonatomic,assign)BOOL isClickedPlaying;
@end

@implementation GCAccostPlayVoiceView

- (instancetype)initWithFrame:(CGRect)frame viewType:(GCAccostPlayVoiceViewType)viewType{
    self = [super initWithFrame:frame];
    if (self) {
        self.viewType = viewType;
        [self configSubview];
    }
    return self;
}

#pragma mark - data
/**
 *  更新语音数据
 *  voiceUrl：语音签名地址
 *  voiceLen：语音时长
 */
-(void)updateVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen{
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",voiceLen];
    [self setAudioPlayerWithVoiceUrl:voiceUrl voiceLen:voiceLen];
}

/**
 *  更新语音时长(GCAccostPlayVoiceViewTypeEdit 使用)
 *  showTime：显示的当前时长
 *  isPlayAnimation：是否播放json动画
 */
-(void)updateShowTime:(int32_t)showTime isPlayAnimation:(BOOL)isPlayAnimation{
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",showTime];
    if (isPlayAnimation) {
     self.wavImgV.hidden = YES;
        self.animationView.hidden = NO;
//        [self.animationView stop];
        [self.animationView playWithPlayTimes:0 completeBlock:nil];
    }
    else{
        self.wavImgV.hidden = NO;
        self.animationView.hidden = YES;
        [self.animationView stop];
    }
}

#pragma mark - UI

-(void)configSubview{
    // 气泡背景
    [self addSubview:self.tipBgImg];
    [self.tipBgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    // 时间
    [self.tipBgImg addSubview:self.duraLab];
    [self.duraLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(14);
        make.top.mas_equalTo(7);
        make.height.mas_equalTo(22);
        make.bottom.mas_equalTo(-7);
    }];
    // 波纹
    [self.tipBgImg addSubview:self.wavImgV];
    [self.wavImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.duraLab.mas_right).offset(10);
        make.width.mas_equalTo(22);
        make.height.mas_equalTo(12);
        make.centerY.offset(0);
        make.right.offset(-14);
    }];
    // json
    [self.tipBgImg addSubview:self.animationView];
    [self.animationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.wavImgV);
    }];
    
    // 气泡背景
    switch (self.viewType) {
            // 搭讪语列表
        case GCAccostPlayVoiceViewTypeList:
        {
           // self.tipBgImg.image = [UIImage imageNamed:@"accost_bg_tip"];
            
            //self.tipBgImg.image = [UIImage imageWithColor:Color(@"#FE53E0"]];
            _duraLab.textColor = [UIColor whiteColor];
        }
            break;
            // 搭讪语编辑
        case GCAccostPlayVoiceViewTypeEdit:
        {
            self.tipBgImg.image = [UIImage imageNamed:@"accost_bg_tip_white"];
            _duraLab.textColor = GCColor_Text1;
        }
            break;
            
        default:
        {
            self.tipBgImg.image = [UIImage imageNamed:@"accost_bg_tip"];
            _duraLab.textColor = GCColor_Text1;
        }
            break;
    }
    // timer
    [self timer];
}

#pragma mark - lazy

-(UIImageView *)tipBgImg{
    if (!_tipBgImg) {
        _tipBgImg = [UIImageView new];
        _tipBgImg.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addTipPlayAction)];
        [_tipBgImg addGestureRecognizer:singleTap];
    }
    return _tipBgImg;
}

-(UILabel *)duraLab{
    if (!_duraLab) {
        _duraLab = [UILabel new];
        _duraLab.textColor = GCColor_Text1;
        _duraLab.font = Fnt(14);
    }
    return _duraLab;
}
    
-(UIImageView *)wavImgV{
    if (!_wavImgV) {
        _wavImgV = [UIImageView new];
        _wavImgV.image = [UIImage imageNamed:@"accost_wave_black"];
    }
    return _wavImgV;
}

- (MOAnimationView *)animationView {
    if (!_animationView) {
        _animationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        [_animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_animationView makeContentModel:UIViewContentModeScaleAspectFit];
        [_animationView makeAnimationWithName:@"mine_accost_voice_black" subdirectory:@"Json" bundle:nil];
//        [_animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
        _animationView.backgroundColor = [UIColor clearColor];
        _animationView.userInteractionEnabled = NO;
        _animationView.hidden = YES;
    }
    return _animationView;
}
// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerClicked) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

#pragma mark - event

// 点击tip 播放/暂停
-(void)addTipPlayAction{
    if (self.viewType != GCAccostPlayVoiceViewTypeList) {
        return;
    }
    if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
        self.isClickedPlaying = !self.isClickedPlaying;
        if (self.isClickedPlaying) {
            [MWAudioPlayer playAudioItem:self.audioItem completion:^(NSError *error) {
                LHLog(@"error = %@",error);
            }];
        } else {
            [MWAudioPlayer stop];
        }
    }
}

// 设置语音播放
-(void)setAudioPlayerWithVoiceUrl:(NSString *)voiceUrl voiceLen:(int32_t)voiceLen{
    self.voiceLen = voiceLen;
    self.timesLen = voiceLen;
    WeakSelf(self);
    MWAudioItem *audioItem = [MWAudioItem itemWithUrl:voiceUrl duration:voiceLen];
    _audioItem = audioItem;
    [MWAudioPlayer preloadingItem:audioItem];// 预加载
    [self.audioItem removeObserverBlocks];
    [self.audioItem addObserverBlockForKeyPath:GCKeyPath(self.audioItem, status) block:^(id  _Nonnull obj, NSNumber *  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        StrongSelf(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            switch (newVal.integerValue) {
                    // 播放中
                case MWPlayerStatusPlaying: {
                    [self startPlayWithUpdateUI];
                }
                    break;
                    
                    // 播放/下载失败
                case MWPlayerStatusFailed:
                case MWPlayerStatusNormal: {
                    [self stopPlayWithUpdateUI];
                }
                    break;
                    
                    // 默认状态
                default:
                    break;
            }
        });
    }];
}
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
// 开始播放
-(void)startPlayWithUpdateUI{
    // json
    self.wavImgV.hidden = YES;
    self.animationView.hidden = NO;
    [self.animationView playWithPlayTimes:0 completeBlock:^(BOOL complete) {
        
    }];
    // 时间文本
    self.timesLen = self.voiceLen;
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",self.timesLen];
    // 定时器
    [self.timer fire];
    // 播放状态
    self.isClickedPlaying = YES;
}
// 停止播放
-(void)stopPlayWithUpdateUI{
    // json
    self.wavImgV.hidden = NO;
    self.animationView.hidden = YES;
    [self.animationView stop];
    // 时间文本
    self.timesLen = self.voiceLen;
    self.duraLab.text = [NSString stringWithFormat:@"%d\"",self.timesLen];
    // 定时器
    [self.timer invalidate];
    // 播放状态
    self.isClickedPlaying = NO;
}
#pragma mark -- dealloc

- (void)dealloc {
    [self.audioItem removeObserverBlocks];
}

@end
