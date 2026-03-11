//
//  LHRomGiftView.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHRomGiftView.h"
#import "LeHuanApp-Swift.h"

@implementation LHRomGiftView

-(instancetype)initWithCoder:(NSCoder *)aDecoder{
    self = [super initWithCoder:aDecoder];
    if (self) {
        [self setup];
    }
    return self;
}

- (id)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self setup];
    }
    return self;
}

- (instancetype)init {
    self = [super init];
    if (self) {
        [self setup];
        
    }
    return self;
}

-(void)setup{
    
    UIView *nibView = [[[NSBundle mainBundle] loadNibNamed:@"LHRomGiftView" owner:self options:nil] objectAtIndex:0];
    
    CGRect newFrame = CGRectMake(0, 0, self.frame.size.width, self.frame.size.height);
    nibView.frame = newFrame;
    [self addSubview:nibView];
    [self.btn lhRoomAct];
}

- (void)Click:(int)type{
    if (type == 1) {
        self.icon.img(@"guozhi1");
        self.btn.str(@"+5%");
        [self shakeAnimation];
    }
    if (type == 2) {
        self.icon.img(@"guozhi2");
        self.btn.str(@"+20%");
        [self shakeAnimation];
    }
}

-(void)noClick:(int)type{
    if (type == 3) {
        self.icon.img(@"guozhi3");
        [self.btn lhRoomHuiseAct];
        self.btn.str(@"Ice Cool");
    }
    if (type == 4) {
        self.icon.img(@"guozhi4");
        [self.btn lhRoomHuiseAct];
        self.btn.str(@"Ice Cool");
    }
}

#define anchorNum 20

- (void)shakeAnimation {
    
    CGFloat ramTT = arc4random_uniform(5);
    
    CABasicAnimation *shakeAn = [LHAnimationTool lh_AnimationKeyP:@"transform.rotation.z" withBeginTime:CACurrentMediaTime()+ramTT withFromValue:[NSNumber numberWithFloat:-M_PI/anchorNum] withToValue:[NSNumber numberWithFloat:M_PI/anchorNum] withDuration:0.15 withRemovedOnCompletion:YES withFillMode:nil withTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut] withDelegate:nil];
    shakeAn.autoreverses = YES;
    shakeAn.repeatCount = 2;
    
    CABasicAnimation *shakeAn2 = [LHAnimationTool lh_AnimationKeyP:@"transform.rotation.z" withBeginTime:CACurrentMediaTime()+4*0.35+ramTT withFromValue:[NSNumber numberWithFloat:-M_PI/anchorNum]withToValue:[NSNumber numberWithFloat:M_PI/anchorNum] withDuration:0.15 withRemovedOnCompletion:YES withFillMode:nil withTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut] withDelegate:nil];
    shakeAn2.autoreverses = YES;
    shakeAn2.repeatCount = 2;
    
    CABasicAnimation *shakeAn3 = [LHAnimationTool lh_AnimationKeyP:@"transform.rotation.z" withBeginTime:CACurrentMediaTime()+4*0.7+ramTT withFromValue:[NSNumber numberWithFloat:-M_PI/anchorNum]withToValue:[NSNumber numberWithFloat:M_PI/anchorNum] withDuration:0.15 withRemovedOnCompletion:YES withFillMode:nil withTimingFunction:[CAMediaTimingFunction functionWithName:kCAMediaTimingFunctionEaseInEaseOut] withDelegate:nil];
    shakeAn3.autoreverses = YES;
    shakeAn3.repeatCount = 2;
    
    [self.icon.layer addAnimation:shakeAn forKey:nil];
    [self.icon.layer addAnimation:shakeAn2 forKey:nil];
    [self.icon.layer addAnimation:shakeAn3 forKey:nil];
}

@end

@implementation LHAnimationTool

+(CABasicAnimation *)lh_AnimationKeyP:(NSString *)keyPath withBeginTime:(CFTimeInterval)beginTime withFromValue:(id)fromValue withToValue:(id)toValue withDuration:(CFTimeInterval)duration withRemovedOnCompletion:(BOOL)removedOnCompletion withFillMode:(NSString *)fillMode withTimingFunction:(CAMediaTimingFunction *)timingFunction withDelegate:(id<CAAnimationDelegate>)delegate{
    
    CABasicAnimation    *lh_caanimation = [CABasicAnimation animationWithKeyPath:keyPath];
    if (beginTime) {
        lh_caanimation.beginTime = beginTime;
    }
    lh_caanimation.fromValue = fromValue;
    lh_caanimation.toValue = toValue;
    lh_caanimation.duration = duration;
    if (removedOnCompletion == NO) {
        //默认是YES;j
        lh_caanimation.removedOnCompletion = removedOnCompletion;
    }
    if (fillMode) {
        lh_caanimation.fillMode = fillMode;
    }
    if (timingFunction) {
        lh_caanimation.timingFunction = timingFunction;
    }
    if (delegate) {
        lh_caanimation.delegate = delegate;
    }
    return lh_caanimation;
}

@end
