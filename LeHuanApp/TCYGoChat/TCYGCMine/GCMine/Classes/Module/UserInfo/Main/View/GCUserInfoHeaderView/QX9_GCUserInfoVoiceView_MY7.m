//
//  GCUserInfoVoiceView.m
//  GCMine
//
//  Created by Yufei on 2022/1/19.
//

#import "QX9_GCUserInfoVoiceView_MY7.h"
#import <GCPublic/UIButton+Extension.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import <YYCategories/NSObject+YYAddForKVO.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <AFModule/AFTimer.h>

@interface QX9_GCUserInfoVoiceView_MY7 ()

/// 播放 录制 暂停
@property (nonatomic, strong) UIButton * playBtn;

/// 未录制文字
@property (nonatomic, strong) UILabel * unRecordLab;

/// 时长
@property (nonatomic, strong) UILabel * durationLab;


/// 点赞区域
@property (nonatomic, strong) UIButton * praiseAreaBtn;
/// 点赞
@property (nonatomic, strong) UIButton * praiseBtn;

/** 音频数据 */
@property (nonatomic, strong) MWAudioItem *audioItem;

//是否处于播放状态
@property (nonatomic, assign) BOOL isPlaying;

//正在播放动画
@property (nonatomic, strong) MOAnimationView *playingAnimationView;

@property (nonatomic, copy) NSString * audioUrl;
@property (nonatomic, assign) int duration;
@property (nonatomic, assign) int praiseNum;
@property (nonatomic, assign) BOOL isPraise;

/** timer */
@property (nonatomic, strong) AFTimer *timer;
@property (nonatomic, assign) int timesLen;


@end

@implementation QX9_GCUserInfoVoiceView_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
    [self.audioItem removeObserverBlocks];
}

- (void)setIsRecord:(BOOL)isRecord {
    _isRecord = isRecord;
    
    if (_isRecord) {
        [_playBtn setImage:[GCMineModuleService imageNamed:@"userInfoVoiceNone"] forState:UIControlStateNormal];
        
        [_playBtn removeTarget:self action:@selector(playAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_playBtn addTarget:self action:@selector(recordAcion)  forControlEvents:UIControlEventTouchUpInside];
        
        
        self.durationLab.hidden = YES;
        self.praiseBtn.hidden = YES;
        self.praiseAreaBtn.hidden = YES;
        self.unRecordLab.hidden = NO;
        
        self.playBtn.hidden = NO;
        
    } else {
        
        [_playBtn removeTarget:self action:@selector(recordAcion)  forControlEvents:UIControlEventTouchUpInside];
        [_playBtn addTarget:self action:@selector(playAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"userInfoVoicePlay"] forState:UIControlStateNormal];
        
        [_playBtn setImage:[GCMineModuleService imageNamed:@"nil"] forState:UIControlStateSelected];
        
        self.durationLab.hidden = NO;
        self.praiseBtn.hidden = NO;
        self.praiseAreaBtn.hidden = NO;
        self.unRecordLab.hidden = YES;
        
    }
    
   
}

/// 创建audioItem
/// @param audioUrl 音频地址
/// @param duration 时长
- (void)setupAudioItemWithUrl:(NSString *)audioUrl
                     duration:(int)duration
                    praiseNum:(int)praiseNum
                     isPraise:(BOOL)isPraise {
    
    self.praiseNum = praiseNum;
    self.isPraise = isPraise;
    
    [self.praiseBtn setTitle: [NSString stringWithFormat:@"%d",praiseNum] forState:UIControlStateNormal];
    self.praiseBtn.selected = isPraise;
    self.praiseAreaBtn.selected = isPraise;
    [self.praiseBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:1];
   
    if (!_audioItem.isPlaying) {
        
        self.audioUrl = audioUrl;
        self.duration = duration;
        
        
        self.durationLab.text =  [NSString stringWithFormat:@"%d”",duration];
       
        MWAudioItem *audioItem = [MWAudioItem itemWithUrl:audioUrl duration:duration];
        _audioItem = audioItem;
        [self removeObserverBlocks];
        @weakify(self);
        [self.audioItem addObserverBlockForKeyPath:GCKeyPath(self.audioItem, status) block:^(id  _Nonnull obj, NSNumber *  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
            @strongify(self);

            dispatch_async(dispatch_get_main_queue(), ^{
                switch (newVal.integerValue) {
                        // 播放中
                    case MWPlayerStatusPlaying: {
                        self.isPlaying = YES;
                        !self.audioStateChangeHandler ?: self.audioStateChangeHandler(YES);
                        [self playAudioAnimation];
                        
                    }
                        break;
                        
                        // 播放/下载失败
                    case MWPlayerStatusFailed:
                    case MWPlayerStatusNormal: {
                        self.isPlaying = NO;
                        !self.audioStateChangeHandler ?: self.audioStateChangeHandler(NO);
                        [self stopAudioAnimation];
                        self.playBtn.selected = NO;
                    }
                        break;
                    case MWPlayerStatusBlock: {
                        self.duration = 0;
                        self.praiseNum = 0;
                        self.isPlaying = NO;
                        !self.audioStateChangeHandler ?: self.audioStateChangeHandler(NO);
                        [self stopAudioAnimation];
                        self.playBtn.selected = NO;
                        [self.praiseBtn setTitle:@"0" forState:UIControlStateNormal];
                        self.praiseBtn.selected = NO;
                        self.praiseAreaBtn.selected = NO;

                    }
                        break;
                        // 默认状态
                    default:
                        break;
                }
            });
        }];
    }
   
}

/// 更新点赞状态 数量
/// @param praiseNum 点赞数
/// @param praised 是否点赞
- (void)updatePraiseNum:(int)praiseNum praised:(BOOL)praised {
    [self.praiseBtn setTitle: [NSString stringWithFormat:@"%d",praiseNum] forState:UIControlStateNormal];
    self.praiseBtn.selected = praised;
    self.praiseAreaBtn.selected = praised;
    [self.praiseBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:1];
    
    self.praiseNum = praiseNum;
    self.isPraise = praised;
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

#pragma mark- UI
//初始化视图
- (void)setupView {
    self.backgroundColor = [UIColor whiteColor];
    
    CGRect newFrame = self.frame;
    newFrame.size.width = 64;
    newFrame.size.height = 32;
    self.frame = newFrame;
    
   

    
    [self addSubview:self.playBtn];
    [self.playBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.equalTo(self);
        make.width.equalTo(self.playBtn.mas_height).multipliedBy(1);
        make.top.left.offset(0);
    }];
    
    [self.playBtn addSubview:self.playingAnimationView];
    [self.playingAnimationView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.playBtn);
    }];
    self.playingAnimationView.layer.cornerRadius = 32;
    self.playingAnimationView.clipsToBounds = YES;
    
    [self addSubview:self.praiseBtn];
    [self.praiseBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.playBtn.mas_right).offset(6);
        make.bottom.offset(-5);
    }];
    
    [self addSubview:self.durationLab];
    [self.durationLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.playBtn.mas_right).offset(6);
        make.bottom.equalTo(self.praiseBtn.mas_top).offset(2);
    }];
    
    [self addSubview:self.praiseAreaBtn];
    [self.praiseAreaBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.playBtn.mas_right).offset(0);
        make.right.top.bottom.offset(0);
    }];
    
    [self addSubview:self.unRecordLab];
    [self.unRecordLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.playBtn.mas_right).offset(0);
        make.centerY.equalTo(self.playBtn).offset(0);
    }];
    self.unRecordLab.hidden = YES;
    
    
    
    [self layoutIfNeeded];
    UIView * cornerRadioView = self;
    //背景特定圆角
    CGFloat cornerRadio = newFrame.size.height/2;
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerBottomLeft cornerRadii:CGSizeMake(cornerRadio, cornerRadio)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
    
    [self timer];
}

/// 开始播放动画
- (void)playAudioAnimation {
    
    self.playingAnimationView.hidden = NO;
    [self.playingAnimationView playWithPlayTimes:0 completeBlock:^(BOOL complete) {
        
    }];
    self.timesLen = self.duration;
    // 定时器
    [self.timer fire];
}

/// 停止播放动画
- (void)stopAudioAnimation {
    self.playingAnimationView.hidden = YES;
    [self.playingAnimationView stop];
    
    
    self.timesLen = self.duration;
    self.durationLab.text =  [NSString stringWithFormat:@"%d”",self.timesLen];
    // 定时器
    [self.timer invalidate];
}

#pragma mark- Event

/// 播放
/// @param sender 按钮
- (void)playAction:(UIButton *)sender {

    if (sender) {
        sender.selected = !sender.selected;
        !self.playBlk?:self.playBlk(sender.selected);
    } else {
        self.playBtn.selected = !self.playBtn.selected;
        sender = self.playBtn;
    }
   
    if (sender.selected) {
        [self setupAudioItemWithUrl:self.audioUrl duration:self.duration praiseNum:self.praiseNum isPraise:self.isPraise];
        
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            [MWAudioPlayer playAudioItem:self.audioItem completion:^(NSError *error) {
                GCLog(@"error = %@",error);
            }];
        });
    } else {
        [MWAudioPlayer stop];
    }
}
// 录制
- (void)recordAcion {
    !self.goRecordBlk?:self.goRecordBlk();
}
/// 点赞
- (void)praiseAction:(UIButton *)sender {

    if (self.audioItem.status == MWPlayerStatusBlock) {
        return;
    }
    
    if (!sender.selected) {
        sender.selected = YES;
        !self.praiseBlk?:self.praiseBlk();
    } else {
        NSLog(@"已经点赞了");
    }
}

/// 手动播放音频
- (void)autoPlayVoice {
    if (!self.audioItem.isPlaying) {
        [self playAction:nil];
    }
    
}
// 倒计时
-(void)timerClicked{
    if (self.timesLen == 0) {
        
    }
    else{
        self.timesLen --;
    }
    self.durationLab.text =  [NSString stringWithFormat:@"%d”",self.timesLen];
}

#pragma mark- Getting

- (UIButton *)playBtn {
    if (!_playBtn) {
        _playBtn = [UIButton new];
        [_playBtn addTarget:self action:@selector(playAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_playBtn setImage:[GCMineModuleService imageNamed:@"userInfoVoicePlay"] forState:UIControlStateNormal];
//        [_playBtn setImage:[GCMineModuleService imageNamed:@"userInfoVoicePlaying"] forState:UIControlStateSelected];
    }
    return _playBtn;
}


- (UILabel *)durationLab {
    if (!_durationLab) {
        _durationLab = [[UILabel alloc] init];
        _durationLab.textColor = GCColor_Text2;
        _durationLab.font = GCFont_GilroyBold(11);
    }
    return _durationLab;
}

- (UILabel *)unRecordLab {
    if (!_unRecordLab) {
        _unRecordLab = [[UILabel alloc] init];
        _unRecordLab.textColor = GCColor_Text4;
        _unRecordLab.font = GCFont_Semibold(10);
        _unRecordLab.text = @"未录制";
    }
    return _unRecordLab;
}




- (UIButton *)praiseBtn {
    if (!_praiseBtn) {
        _praiseBtn = [UIButton new];
        [_praiseBtn addTarget:self action:@selector(praiseAction:)  forControlEvents:UIControlEventTouchUpInside];
        [_praiseBtn setImage:[GCMineModuleService imageNamed:@"unPraise"] forState:UIControlStateNormal];
        [_praiseBtn setImage:[GCMineModuleService imageNamed:@"praise"] forState:UIControlStateSelected];
        
        [_praiseBtn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
        [_praiseBtn setTitleColor:GCColor_Red forState:UIControlStateSelected];
        _praiseBtn.titleLabel.font = GCFont_GilroyBold(8);
    }
    return _praiseBtn;
}

- (UIButton *)praiseAreaBtn {
    if (!_praiseAreaBtn) {
        _praiseAreaBtn = [UIButton new];
        [_praiseAreaBtn addTarget:self action:@selector(praiseAction:)  forControlEvents:UIControlEventTouchUpInside];
    }
    return _praiseAreaBtn;
}




- (MOAnimationView *)playingAnimationView {
    if (!_playingAnimationView) {
        _playingAnimationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        [_playingAnimationView makeAnimationWithName:@"audioWave" subdirectory:@"Json" bundle:[GCMineModuleService assetsBundle]];
        _playingAnimationView.backgroundColor = GCColor_Red;
        _playingAnimationView.hidden = YES;
        _playingAnimationView.userInteractionEnabled = NO;
    }
    return _playingAnimationView;
}

// 定时器
- (AFTimer *)timer{
    if (!_timer) {
        _timer = [AFTimer timerWithTimeInterval:1 target:self selector:@selector(timerClicked) userInfo:nil repeats:YES forMode:NSRunLoopCommonModes];
    }
    return _timer;
}

@end

