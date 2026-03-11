//
//  GCChatIntimacyTipView.m
//  GCIM
//
//  Created by pst on 2022/4/15.
//

#import "QX9_GCChatIntimacyTipView_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCChatIntimacyTipView_MY7()

/* tipImg */
@property(nonatomic,strong)UIImageView *tipImg;
// 点击解锁
@property (nonatomic, copy) void(^unlockActionHandler)(void);
/* 是否需要动画 */
@property(nonatomic,assign)BOOL isAnimation;
@end

@implementation QX9_GCChatIntimacyTipView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    // tip
    [self addSubview:self.tipImg];
    [self.tipImg mas_makeConstraints:^(MASConstraintMaker *make) {

        make.edges.equalTo(self);
    }];
    self.tipImg.userInteractionEnabled = YES;
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(unlockAction)];
    [self.tipImg addGestureRecognizer:singleTap];
}

#pragma mark - lazy

-(UIImageView *)tipImg{
    if (!_tipImg) {
        _tipImg = [UIImageView new];
        _tipImg.contentMode = UIViewContentModeScaleAspectFill;
        _tipImg.image = [GCIMModuleService imageNamed:@"hotchat_unlock_tip"];
    }
    return _tipImg;
}

#pragma mark - 动画

- (void)hide {
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
    } completion:^(BOOL finished) {
        self.hidden = YES;
        self.frame = CGRectMake((Screen_W - 141)/2.0, NaviBar_H - 5 - 24, 141, 32);
    }];
}

- (void)showInView:(UIView *)view {
    [view addSubview:self];
    self.frame = CGRectMake((Screen_W - 141)/2.0, NaviBar_H - 5, 141, 32);
    if (self.isHidden) {
        self.hidden = NO;
        [view bringSubviewToFront:self];
        self.frame = CGRectMake((Screen_W - 141)/2.0, NaviBar_H - 5 - 24, 141, 32);
        float h = 24;
        [UIView animateWithDuration:0.15
                              delay:0.0
                            options:UIViewAnimationOptionCurveEaseOut
                         animations:^{
            self.y += h;
        } completion:^(BOOL finished) {

        }];
    }
    else{
        if (self.isAnimation) {
            self.frame = CGRectMake((Screen_W - 141)/2.0, NaviBar_H - 5 - 24, 141, 32);
            float h = 24;
            [UIView animateWithDuration:0.15
                                  delay:0.0
                                options:UIViewAnimationOptionCurveEaseOut
                             animations:^{
                self.y += h;
            } completion:^(BOOL finished) {

            }];
        }
    }
    self.isAnimation = NO;
    GCLog(@"%f",self.frame.origin.y);
}

// 甜蜜热聊入口
-(void)unlockAction{
    !self.unlockActionHandler ?: self.unlockActionHandler();
    [self hide];
}

// 展示热聊任务解锁气泡
+(void)showIntimacyTipViewWithIsShow:(BOOL)isShow inView:(UIView *)view unlockTaskBlock:(void (^)(void))unlockTaskBlock{
    QX9_GCChatIntimacyTipView_MY7 *tipView = [QX9_GCChatIntimacyTipView_MY7 sharedInstance];
    if (isShow) {
        [tipView showInView:view];
    }
    else{
        [tipView hide];
    }
    tipView.unlockActionHandler = unlockTaskBlock;
}

+ (instancetype)sharedInstance
{
    static QX9_GCChatIntimacyTipView_MY7* _instance = nil;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        _instance = [[QX9_GCChatIntimacyTipView_MY7 alloc] init];
        _instance.isAnimation = YES;
    });
    
    return _instance;
}
@end
