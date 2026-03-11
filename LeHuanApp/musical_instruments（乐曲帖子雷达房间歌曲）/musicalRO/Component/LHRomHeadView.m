//
//  LHRomHeadView.m
//  LeHuanApp
//
//  Created by twksky on 2024/12/21.
//

#import "LHRomHeadView.h"
#import "LeHuanApp-Swift.h"

@interface LHRomHeadView ()

@property (nonatomic, assign) BOOL lh_play;

@end

@implementation LHRomHeadView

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
    UIView *nibView = [[[NSBundle mainBundle] loadNibNamed:@"LHRomHeadView" owner:self options:nil] objectAtIndex:0];
    
    CGRect newFrame = CGRectMake(0, 0, self.frame.size.width, self.frame.size.height);
    nibView.frame = newFrame;
    [self addSubview:nibView];
    self.zantingIMG.onClick(^(){
        [self zantingFunc];
    });
    self.lh_play = YES;
}

-(void)zantingFunc{
    if (!self.lh_play) {
        self.zantingIMG.img(@"ic_zanting");
        [self lh_rom_play_cd_act];
    }else{
        self.zantingIMG.img(@"ic_bofang");
        [self CDpaud];
    }
    self.lh_play = !self.lh_play;
}

-(void)CDpaud{
    [self.CDView.layer removeAllAnimations];
    [[LHMP3VoiceManager instance] playMP3Pause];
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
}

-(void)lh_rom_play_cd_act{
    CABasicAnimation *animation = [CABasicAnimation animationWithKeyPath:@"transform.rotation.z"];
    //默认是顺时针效果，若将fromValue和toValue的值互换，则为逆时针效果
    animation.fromValue = [NSNumber numberWithFloat:0.f];
    animation.toValue = [NSNumber numberWithFloat: M_PI *2];
    animation.duration = 3;
    animation.autoreverses = NO;
    animation.fillMode = kCAFillModeForwards;
    animation.repeatCount = MAXFLOAT; //如果这里想设置成一直自旋转，可以设置为MAXFLOAT，否则设置具体的数值则代表执行多少次
    [self.CDView.layer addAnimation:animation forKey:nil];
    
    [[LHMP3VoiceManager instance] playMP3Index:self.lh_musicID];
    
    [LHHttp POSTLOGWithClassString:NSStringFromClass([self class]) methodString:[NSString stringWithUTF8String:__FUNCTION__] success:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    } failure:^(NSInteger code, NSString * _Nonnull msg) {
        NSLog(@"++%@",msg);
    }];
}

@end
