//
//  GCHotChatBallProgressView.m
//  GCIM
//
//  Created by HuanZheng on 2022/4/15.
//

#import "QX9_GCHotChatBallProgressView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCHotChatBallProgressView_MY7 ()
//球主体
@property (nonatomic, strong) MOAnimationView *contentView;
@property (nonatomic, strong) UIImageView *levelNoneView;
@end

@implementation QX9_GCHotChatBallProgressView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.levelNoneView];
        [self.levelNoneView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
        [self addSubview:self.contentView];
        [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return self;
}

/// 强制播放动画
- (void)forcePlay {
    if (self.level == GCHotChatBallProgressLevelNone) {
        return;
    }
    //水平动画无限播放，未处理
    NSArray *jsonNames = @[@"",
                           @"im_hotchat_ball_level_1",
                           @"im_hotchat_ball_level_2",
                           @"im_hotchat_ball_level_3",
                           @"im_hotchat_ball_level_4",
                           @"im_hotchat_ball_level_5",
                           @"im_hotchat_ball_level_6"];
    NSBundle *bundle = [NSBundle bundleForClass:[self class]];
    NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
    bundle = [NSBundle bundleWithURL:url];
    [_contentView makeAnimationWithName:jsonNames[_level] subdirectory:@"Json" bundle:bundle];
    CGFloat times = self.level == GCHotChatBallProgressLevelSix ? 1 : 0;
    [self.contentView playWithPlayTimes:times completeBlock:^(BOOL complete) {
            
    }];
    
}

- (void)setLevel:(GCHotChatBallProgressLevel)level {
    _level = level;
    if (level == GCHotChatBallProgressLevelNone) {
        self.contentView.hidden = YES;
        self.levelNoneView.hidden = NO;
    } else {
        self.contentView.hidden = NO;
        self.levelNoneView.hidden = YES;
        [self forcePlay];
    }
}

#pragma mark - Getter

- (MOAnimationView *)contentView {
    if (!_contentView) {
        _contentView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        NSBundle *bundle = [NSBundle bundleForClass:[self class]];
        NSURL *url = [bundle URLForResource:@"GCIM" withExtension:@"bundle"];
        bundle = [NSBundle bundleWithURL:url];
        [_contentView makeAnimationWithName:@"im_hotchat_ball_progress" subdirectory:@"Json" bundle:bundle];
    }
    return _contentView;
}

- (UIImageView *)levelNoneView {
    if (!_levelNoneView) {
        _levelNoneView = [[UIImageView alloc] init];
        _levelNoneView.image = [GCIMModuleService imageNamed:@"hotchat_ball_level_none"];
    }
    return _levelNoneView;
}

@end
