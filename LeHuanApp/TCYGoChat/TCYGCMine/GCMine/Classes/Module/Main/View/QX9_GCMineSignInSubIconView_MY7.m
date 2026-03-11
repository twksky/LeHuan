//
//  GCMineSignInSubIconView.m
//  GCMine
//
//  Created by mac on 2022/8/29.
//

#import "QX9_GCMineSignInSubIconView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import "QX9_GCSignInTaskListModel_MY7.h"
@interface QX9_GCMineSignInSubIconView_MY7()
///数量
@property (strong, nonatomic) QX9_GCStrokeLabel_MY7  *numLb;
///icon
@property (strong, nonatomic) UIImageView    *iconImgView;


@end

@implementation QX9_GCMineSignInSubIconView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setupSubViews];
    }
    return self;
}

#pragma mark - 配置UI
- (void)setupSubViews {
    [self addSubview:self.iconImgView];
    [self addSubview:self.numLb];
    [self setupLayout];
}

#pragma mark - UI布局
- (void)setupLayout {
    [self.iconImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self).insets(UIEdgeInsetsMake(0, 3, 6, 3));
    }];
    
    [self.numLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconImgView.mas_centerX).offset(2);
        make.bottom.offset(0);
    }];
}

// 加载数据
- (void)attachData:(GCSignInTaskItem *)data isSigned:(BOOL)isSigned isAnimation:(BOOL)isAnim {
    [self.iconImgView sd_setImageWithURL:[NSURL URLWithString:data.pic] placeholderImage:PlaceholderImage_Default];
//    self.numLb.text = [[NSString alloc]initWithFormat:@"X%d",data.rewardType == 1?data.num/100:data.num]; //只有金币奖励数量需要除100
    self.numLb.text = [[NSString alloc]initWithFormat:@"X%d",data.num/100];
    self.numLb.textColor = isSigned ? [UIColor colorWithHexString:@"B6B7BA"] : [UIColor colorWithHexString:@"F53A67"];
    self.iconImgView.alpha = isSigned ? 0.3 : 1.0;
    
    if (isAnim) {
        [self iconBreathingAnimation];
//        [self iconShakeAnimation];
    }
}

///添加呼吸动画效果
- (void)iconBreathingAnimation {
    [self.iconImgView.layer removeAnimationForKey:@"kBreathAnimationKey"];
    CAKeyframeAnimation *animation = [CAKeyframeAnimation animationWithKeyPath:@"transform.scale"];
    animation.values = @[@1.f, @1.3f, @1.f];
    animation.keyTimes = @[@0.f, @0.5f, @1.f];
    animation.duration = 1; //1000ms
    animation.repeatCount = FLT_MAX;
    animation.timingFunction = [CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut];
//    [animation setValue:@"kBreathAnimationName" forKey:@"kBreathAnimationKey"];
    // removedOnCompletion和fillMode一般是配合起来用的
    // 添加layer层的核心动画都会加上
    animation.removedOnCompletion = NO;
    animation.fillMode = kCAFillModeForwards; //离屏也不会停止
    [self.iconImgView.layer addAnimation:animation forKey:@"kBreathAnimationKey"];
}

///添加抖动动画效果
#define Angle2Radian(angle) ((angle) / 180.0 * M_PI)
- (void)iconShakeAnimation {
    [self.iconImgView.layer removeAnimationForKey:@"SHAKE"];
    CAKeyframeAnimation *anim = [CAKeyframeAnimation animationWithKeyPath:@"transform.rotation"];

    anim.values = @[@(Angle2Radian(-6)), @(Angle2Radian(6)), @(Angle2Radian(-6))];
    anim.duration = .4;
    anim.repeatCount = MAXFLOAT;
    
    // removedOnCompletion和fillMode一般是配合起来用的
    // 添加layer层的核心动画都会加上
    anim.removedOnCompletion = NO;
    anim.fillMode = kCAFillModeForwards;

    [self.iconImgView.layer addAnimation:anim forKey:@"SHAKE"];
}

#pragma mark - lazy
- (QX9_GCStrokeLabel_MY7 *)numLb {
    if (!_numLb) {
        _numLb = [[[QX9_GCStrokeLabel_MY7 alloc]init] makeFont:GCFont_Bold(10)];
        _numLb.strokeWidth = 1.0;
        _numLb.strokeColor = [UIColor colorWithHexString:@"FFFFFF"];
        _numLb.textAlignment = NSTextAlignmentRight;
    }
    return _numLb;
}

- (UIImageView *)iconImgView {
    if (!_iconImgView) {
        _iconImgView = [[UIImageView alloc]init];
        _iconImgView.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _iconImgView;
}


- (void)dealloc {
    NSLog(@"♻️♻️ %@",NSStringFromClass([self class]));
}


@end
