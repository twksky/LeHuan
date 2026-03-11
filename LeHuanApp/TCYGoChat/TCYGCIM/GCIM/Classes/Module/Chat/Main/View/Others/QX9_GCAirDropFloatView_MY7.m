//
//  GCAirDropFloatView.m
//  GCIM
//
//  Created by alfie on 2022/3/25.
//

#import "QX9_GCAirDropFloatView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAirDropFloatView_MY7 ()

/** 状态图片 */
//@property (nonatomic, strong) UIImageView        *imageView;

///json动画
@property (nonatomic, strong) MWAnimationView *animationView;

/** 空投队列数量 */
@property (nonatomic, strong) UILabel            *countLb;

/** 倒计时文本 */
@property (nonatomic, strong) UILabel            *timeLb;

///可领取
@property (nonatomic, strong) UIButton           *recBtn;

/** 空投队列数据 */
@property (nonatomic, strong) NSMutableArray <GCAirDropMessageContent *> *airDrops;

@property (nonatomic, assign) int playanimationStatus;

@end


@implementation QX9_GCAirDropFloatView_MY7

#pragma mark - 构造
- (instancetype)init {
    if (self = [super init]) {
        
        // 添加点击事件
        [self addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)]];
        
        _playanimationStatus = 0;
        // 状态图片
//        _imageView = UIImageView.new;
//        [self addSubview:_imageView];
        [self animationView];
        
        
        // 空投队列数量
        _countLb = [[[[UILabel.new makeFont:GCFont_GilroyMedium(9)] makeTextColor:GCColor_Brown] makeAlignment:(NSTextAlignmentCenter)] makeBackgroundColor:GCColor_Yellow];
        _countLb.layer.cornerRadius = 6;
        _countLb.layer.masksToBounds = YES;
        [self addSubview:_countLb];
        
        // 倒计时
        _timeLb = [[[UILabel.new makeFont:GCFont_GilroyMedium(9)] makeTextColor:UIColor.whiteColor] makeAlignment:(NSTextAlignmentCenter)];
        _timeLb.layer.cornerRadius = 2;
        _timeLb.layer.masksToBounds = YES;
        _timeLb.backgroundColor = GCColor_Blue;
        [self addSubview:_timeLb];
        
        // 布局
//        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
//
//            make.center.offset(0);
//            make.width.offset(26);
//            make.height.offset(28);
//        }];
        
        _recBtn = [UIButton new];
        UIImage *img = [UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#763AF5"),GCColorFromString(@"#F53A67")] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(28, 10) cornerRadiusArray:@[@2,@2,@2,@2]];
        [_recBtn setBackgroundImage:img forState:UIControlStateNormal];
        [_recBtn setTitle:@"可领取" forState:UIControlStateNormal];
        [_recBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _recBtn.titleLabel.font = GCFont_Medium(8);
        _recBtn.userInteractionEnabled = NO;
        _recBtn.hidden = YES;
        [self addSubview:_recBtn];
        [_recBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.centerY.equalTo(self.animationView.mas_bottom).offset(2);
            make.width.offset(28);
            make.height.offset(10);
        }];
        
        
        [_timeLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
//            make.centerY.equalTo(self.imageView.mas_bottom).offset(2);
            make.centerY.equalTo(self.animationView.mas_bottom).offset(2);
            make.width.offset(28);
            make.height.offset(10);
        }];
    }
    return self;
}

- (MWAnimationView *)animationView {
    if (!_animationView) {
        _animationView = MWAnimationView.new;
        _animationView.userInteractionEnabled = NO;
        [_animationView roundCornerRadius:4 borderWidth:1.5 borderColor:GCColorFromStringA(@"#D4FFFC", .2)];
        _animationView.loopAnimationCount = -1;
        _animationView.contentMode = UIViewContentModeScaleAspectFit;
        _animationView.backgroundBehavior = MWLottieBackgroundBehaviorPauseAndRestore;
        [_animationView attachFileName:@"im_chat_airdrop_float_wait" bundle:GCIMModuleService.assetsBundle];
        [self addSubview:_animationView];
        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
            make.width.offset(26);
            make.height.offset(28);
        }];
    }
    return _animationView;
}

#pragma mark - 绑定数据
- (void)attachData:(id)data {
    self.airDrops = data;
    GCAirDropMessageContent *model = self.airDrops.firstObject;
    int64_t remainingTimeStart = model.remainingTimeStart;
    if (remainingTimeStart > 0) {
        // 倒计时中
        [self playAnimationCountDown:YES];
        int minute = (int)(remainingTimeStart/60000);
        int second = (int)((remainingTimeStart/1000)%60);
        self.timeLb.hidden = NO;
        self.timeLb.text = [NSString stringWithFormat:@"%02d:%02d", minute, second];
        self.recBtn.hidden = YES;
    } else {
        // 可领取
        [self playAnimationCountDown:NO];

        self.timeLb.hidden = YES;
        self.recBtn.hidden = NO;
    }
    // 更新队列数量
    self.countLb.text = [NSString stringWithFormat:@"%lu", self.airDrops.count];
    
    // 更新布局
    CGFloat text_W = [self.countLb.text boundingRectWithSize:CGSizeMake(MAXFLOAT, 12)
                                                     options:NSStringDrawingUsesLineFragmentOrigin
                                                  attributes:@{NSFontAttributeName : self.countLb.font}
                                                     context:nil].size.width;
    text_W = fmax(text_W, 12);
    [_countLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.centerX.equalTo(self.animationView.mas_right).offset(-1.5);
        make.centerY.equalTo(self.animationView.mas_top).offset(1.5);
        make.height.offset(12);
        make.width.offset(text_W);
    }];
}

/// 更新倒计时
- (void)updateRemainingTime:(int64_t)remainingTime {
    if (remainingTime > 0) {
        // 倒计时中
        [self playAnimationCountDown:YES];
        int minute = (int)(remainingTime/60000);
        int second = (int)((remainingTime/1000)%60);
        self.timeLb.hidden = NO;
        self.timeLb.text = [NSString stringWithFormat:@"%02d:%02d", minute, second];
        self.recBtn.hidden = YES;
    } else {
        // 可领取
        [self playAnimationCountDown:NO];
        self.timeLb.hidden = YES;
        self.recBtn.hidden = NO;
    }
}

- (void)playAnimationCountDown:(BOOL)countDown {
    
    WeakSelf(self);
    if (countDown) {
        if (self.playanimationStatus != 1) {
            self.playanimationStatus = 1;
            self.animationView.loopAnimationCount = -1;
            [self.animationView attachFileName:@"im_chat_airdrop_float_wait" bundle:GCIMModuleService.assetsBundle];
            [self.animationView playWithCompletion:^(BOOL complete) {
            }];
        }
        
    } else {
        if (self.playanimationStatus != 2) {
            self.playanimationStatus = 2;
            [self.animationView attachFileName:@"im_chat_airdrop_float" bundle:GCIMModuleService.assetsBundle];
            
            self.animationView.loopAnimationCount = 1;
            [self.animationView playWithCompletion:^(BOOL complete) {
                weakself.animationView.loopAnimationCount = -1;
                [weakself.animationView playFromFrame:10 toFrame:30 completion:^(BOOL complete) {
                }];
            }];
        }
    }
}

#pragma mark - 点击
- (void)tapAction {
    if ([self.delegate respondsToSelector:@selector(tapActionOnAirDropFloatView:)]) {
        [self.delegate tapActionOnAirDropFloatView:self];
    }
}


@end
