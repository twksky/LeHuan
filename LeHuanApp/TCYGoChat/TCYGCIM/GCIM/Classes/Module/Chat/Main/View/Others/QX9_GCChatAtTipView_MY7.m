//
//  GCChatAtTipView.m
//  GCIM
//
//  Created by xqh on 2022/3/28.
//

#import "QX9_GCChatAtTipView_MY7.h"

@interface QX9_GCChatAtTipView_MY7 ()

@property (nonatomic, copy) void(^didClickAtMe)(GCMessage *atMsg);


@end

@implementation QX9_GCChatAtTipView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.tag = GGChatViewLevel_AtTip;
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    UIButton *btnBg = [[UIButton alloc] initWithFrame:self.bounds];
    [btnBg setTitle:@"有人@我" forState:UIControlStateNormal];
    [btnBg setTitleColor:GCColor_Red forState:UIControlStateNormal];
    btnBg.titleLabel.font = GCFont_Regular(12);
    btnBg.backgroundColor = UIColor.whiteColor;
    [btnBg roundCornerRadius:@[@15,@15,@0,@0]];
    [btnBg setContentEdgeInsets:UIEdgeInsetsMake(4, 12, 4, 8)];
    [btnBg addTarget:self action:@selector(clickAtMe:) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:btnBg];
    
}

- (void)clickAtMe:(UIButton *)sender {
    [self hide];
    if (self.didClickAtMe) {
        self.didClickAtMe(self.nowAtMsg);
    }
}

#pragma mark -


- (void)hide {
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
//        self.containView.y = Screen_H;
    } completion:^(BOOL finished) {
        self.hidden = YES;
        [self removeFromSuperview];
    }];
}

- (void)showInView:(UIView *)view {
    if (self.isHidden) {
        self.hidden = NO;
    } else {
        NSInteger insertIdx = view.subviews.count -1;
        for (NSInteger i = view.subviews.count -1; i > 0 ; i --) {
            UIView *subV = view.subviews[i];
            if (subV.tag > GGChatViewLevel_AtTip) {
                insertIdx = MAX(0, i);
            }
        }
        [view insertSubview:self atIndex:insertIdx];
    }

    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
    } completion:^(BOOL finished) {
    }];
}


+ (instancetype)showWithAtMessage:(GCMessage *)msg inView:(UIView *)view complete:(void (^ _Nullable)(GCMessage * _Nonnull))complete {
    QX9_GCChatAtTipView_MY7 *sendView = [[QX9_GCChatAtTipView_MY7 alloc] initWithFrame:CGRectMake(Screen_W-80, Screen_H - 130 -SafeArea_H - 30, 80, 30)];
    sendView.nowAtMsg = msg;
    [sendView showInView:view];
    sendView.didClickAtMe = complete;
    return sendView;
}


@end
