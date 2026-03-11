//
//  GCFriendInfoAudioView.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/14.
//

#import "QX9_GCFriendInfoAudioView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/UIColor+Extension.h>
#import <GCPublic/GCIMModuleService.h>
#import "AFTimer.h"

@interface QX9_GCFriendInfoAudioView_MY7 ()
//播放按钮icon
@property (nonatomic, strong) UIImageView *iconView;
//时长
@property (nonatomic, strong) UILabel *durationLabel;
//正在播放动画
@property (nonatomic, strong) MOAnimationView *playingAnimationView;
//定时器
@property (nonatomic, strong) AFTimer *timer;
//总时长
@property (nonatomic, assign) int duration;
@end

@implementation QX9_GCFriendInfoAudioView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = GCColorFromStringA(@"#7B3AF6", 0.5);
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 4.f;
        [self addSubview:self.iconView];
        [self addSubview:self.durationLabel];
        [self addSubview:self.playingAnimationView];
        
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(6);
            make.size.mas_equalTo(CGSizeMake(8, 8));
            make.centerY.mas_equalTo(0);
        }];
        [self.playingAnimationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(2);
            make.size.mas_equalTo(CGSizeMake(14, 14));
            make.centerY.mas_equalTo(0);
        }];
        [self.durationLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.iconView.mas_right).offset(2);
            make.right.mas_equalTo(-4);
            make.centerY.mas_equalTo(0);
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 点击事件
- (void)tapAction {
    !self.tapActionHandler ?: self.tapActionHandler();
}

/// 设置显示状态
/// @param isPlaying 是否处于播放状态
/// @param duration 音频时长
- (void)setPlayState:(BOOL)isPlaying duration:(NSString *)duration {
    self.iconView.hidden = isPlaying;
    self.playingAnimationView.hidden = !isPlaying;

    if (isPlaying) {
        [self.playingAnimationView playWithPlayTimes:0 completeBlock:nil];
        [self.timer fire];
    } else {
        [self.playingAnimationView stop];
        [self.timer invalidate];
    }
    if (!self.timer.isValid) {
        self.durationLabel.text = [NSString stringWithFormat:@"%@\"", duration];
        self.duration = duration.intValue;
    }
}

/// 播放倒计时
- (void)countDownAction {
    self.durationLabel.text = [NSString stringWithFormat:@"%d\"", self.duration];
    if (self.duration > 0) {
        self.duration -= 1;
    }
}

#pragma mark -Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCIMModuleService imageNamed:@"friend_icon_audio_play"];
    }
    return _iconView;
}

- (UILabel *)durationLabel {
    if (!_durationLabel) {
        _durationLabel = [[UILabel alloc] init];
        _durationLabel.font = GCFont_Semibold(8);
        _durationLabel.textColor = UIColor.whiteColor;
        _durationLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _durationLabel;
}

- (MOAnimationView *)playingAnimationView {
    if (!_playingAnimationView) {
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
        bundle = [NSBundle bundleWithURL:url];
        _playingAnimationView = [[[MOAnimationView alloc] initWithFrame:CGRectZero] makeAnimationWithName:@"audio_playing" subdirectory:@"Json" bundle:bundle];
        _playingAnimationView.hidden = YES;
    }
    return _playingAnimationView;
}

- (AFTimer *)timer {
    if (!_timer) {
        _timer = [AFTimer GCDTimerWithInterval:1.1 target:self selector:@selector(countDownAction) userInfo:nil repeats:YES queue:nil];
    }
    return _timer;
}
@end
