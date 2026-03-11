//
//  GCChatIntimacyView.m
//  GCIM
//
//  Created by xqh on 2022/3/3.
//

#import "QX9_GCChatIntimacyView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>


@interface QX9_GCChatIntimacyView_MY7 ()

///主体背景
@property (nonatomic, strong) UIView *containView;

@property (nonatomic, strong) UILabel * titleLab;
///进度
@property (nonatomic, strong) UIImageView *progressImgV;
/* 亲密度解锁 */
@property(nonatomic,strong)UIImageView *unlockTaskImg;

// 点击解锁
@property (nonatomic, copy) void(^unlockActionHandler)(void);
@end

@implementation QX9_GCChatIntimacyView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    // 背景
    self.backgroundColor = GCColorFromStringA(@"#000000", 0.1);
    self.userInteractionEnabled = YES;
    UITapGestureRecognizer *bgTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addBgTapAction)];
    [self addGestureRecognizer:bgTap];
    
    self.containView = [UIView new];
    self.containView.backgroundColor = [UIColor whiteColor];
    [self.containView roundCornerRadius:16 borderWidth:0 borderColor:nil];
    [self addSubview:self.containView];
    
    [self.containView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.width.mas_equalTo(260);
//        make.height.mas_equalTo(241);
        make.height.mas_equalTo(293);
    }];
    
    for (int i = 20000; i < 20000+2; i ++) {
        UIImageView *avatarImgV = [UIImageView new];
        avatarImgV.tag = i;
        [avatarImgV roundCornerRadius:16 borderWidth:1.1 borderColor:UIColor.whiteColor];
        [self addSubview:avatarImgV];
        
        [avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.containView.mas_top);
            make.left.equalTo(self.containView.mas_left).offset(87+(i-20000)*38);
            make.height.width.mas_equalTo(48);
        }];
        
        if (i == 20000) {
            UIImageView *heartImgVL = [UIImageView new];
            [heartImgVL setImage:[GCIMModuleService imageNamed:@"im_chat_inticamy_hear_l"]];
            [self addSubview:heartImgVL];
            
            [heartImgVL mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(avatarImgV.mas_top).offset(-4.6);
                make.left.equalTo(avatarImgV.mas_left).offset(-13);
                make.height.mas_equalTo(18);
                make.width.mas_equalTo(17);
            }];
        } else {
            UIImageView *heartImgVL = [UIImageView new];
            [heartImgVL setImage:[GCIMModuleService imageNamed:@"im_chat_inticamy_hear_right"]];
            [self addSubview:heartImgVL];
            
            [heartImgVL mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(avatarImgV.mas_top).offset(-8);
                make.right.equalTo(avatarImgV.mas_right).offset(3);
                make.height.mas_equalTo(13);
                make.width.mas_equalTo(12);
            }];
        }
        
    }
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
    [self.containView addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(20);
    }];
    WeakSelf(self);
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        [weakself hide];
    }];
    
    self.titleLab = [UILabel new];
    self.titleLab.textColor = GCColor_Text1;
    self.titleLab.font = GCFont_Semibold(22);
    self.titleLab.textAlignment = NSTextAlignmentCenter;
    self.titleLab.text = @"";
    self.titleLab.userInteractionEnabled = YES;
    [self.containView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(40);
        make.height.mas_equalTo(25);
        make.left.offset(26);
        make.right.offset(-26);
    }];

    UITapGestureRecognizer *tap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showToast)];
    [self.titleLab addGestureRecognizer:tap1];
    
    
    self.progressImgV = [UIImageView new];
    [self.progressImgV roundCornerRadius:4 borderWidth:0 borderColor:nil];
    self.progressImgV.backgroundColor = GCColorFromStringA(@"#532A2A", .1);
    self.progressImgV.contentMode = UIViewContentModeLeft;
    [self.containView addSubview:self.progressImgV];
    self.progressImgV.userInteractionEnabled = YES;
    UITapGestureRecognizer *tap2 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(showToast)];
    [self.progressImgV addGestureRecognizer:tap2];

    [self.progressImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(16);
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(8);
    }];
    
        
    UILabel *lockTitle = [UILabel new];
    lockTitle.text = @"—— 解锁权限 ——";
    lockTitle.textColor = GCColor_Text4;
    lockTitle.font = GCFont_Regular(14);
    lockTitle.textAlignment = NSTextAlignmentCenter;
    [self.containView addSubview:lockTitle];
    
    [lockTitle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(25);
        make.top.equalTo(self.progressImgV.mas_bottom).offset(24);
    }];
    
    
    
    NSArray *arrayTitle = @[@"解锁语音和视频通话",@"互相关注，发消息免费",@"互相守护，语音、视频通话免费"];
    for (int i = 1000; i < 1000+ arrayTitle.count; i ++) {
        UIButton *btn = [UIButton new];
        btn.tag = i;
        [btn setTitle:arrayTitle[i - 1000] forState:UIControlStateNormal];
        [btn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        btn.titleLabel.font = GCFont_Regular(12);
        [btn setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
        [btn setImage:[GCIMModuleService imageNamed:@"im_chat_rtc_lock"] forState:UIControlStateNormal];
        [btn setTitleEdgeInsets:UIEdgeInsetsMake(0, 5, 0, 0)];
        [btn setImageEdgeInsets:UIEdgeInsetsMake(3, 0, 3, 0)];
        btn.imageView.contentMode = UIViewContentModeScaleAspectFit;
        btn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [self.containView addSubview:btn];
        
        //8  36  64
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(46);
            make.top.equalTo(lockTitle.mas_bottom).offset(8 + (i-1000)*(28));
            make.right.offset(-2);
        }];
        
    }
    
    // 热聊任务解锁
    self.unlockTaskImg = [UIImageView new];
    self.unlockTaskImg.image = [GCIMModuleService imageNamed:@"hotchat_unlock_btn"];
    [self.containView addSubview:self.unlockTaskImg];
    [self.unlockTaskImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(208);
        make.height.mas_equalTo(34);
        make.centerX.equalTo(self.containView);
        make.bottom.mas_equalTo(-26);
    }];
    self.unlockTaskImg.userInteractionEnabled = YES;
    UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(unlockAction)];
    [self.unlockTaskImg addGestureRecognizer:singleTap];

}

- (void)showToast {
    MWToast.showMsg(@"发消息、语音视频通话、送礼物都可提升亲密度哦~");
}

- (void)attachWithUser:(GCUserModel *)user callIntimacy:(int64_t)inti protectEach:(BOOL)each {
    UIImageView *avatarMyImgV = [self viewWithTag:20000];
    [avatarMyImgV sd_setImageWithURL:[NSURL URLWithString:MWCache.user.avatar]];
    UIImageView *avatarImgV = [self viewWithTag:20001];
    [avatarImgV sd_setImageWithURL:[NSURL URLWithString:user.avatar]];

    self.titleLab.text = [NSString stringWithFormat:@"亲密度%.f",floorf(user.intiLevel.exp/100.0)];
    
    UIColor *lColor = GCColorFromString(@"#FFDEE9");
    UIColor *rColor = GCColorFromString(@"#FF70D3");
    float w = ((float)user.intiLevel.exp / (float)user.intiLevel.nextLevelExp) * (self.progressImgV.width > 0 ? self.progressImgV.width : 208);
    CGSize size = CGSizeMake(w, 8);
    UIImage *img = [UIImage mwui_imageWithGradientColors:@[lColor,rColor] type:MWUIImageGradientTypeHorizontal locations:nil size:size cornerRadiusArray:nil];
    self.progressImgV.image = img;
    
    UIButton *btnLock = [self.containView viewWithTag:1000];
    btnLock.userInteractionEnabled = NO;
    [btnLock setTitle:[NSString stringWithFormat:@"%.f解锁语音和视频通话",floorf(inti/100.0)] forState:UIControlStateNormal];
    if (user.intiLevel.exp > inti) {
        [btnLock setSelected:YES];
    }
    UIButton *btnLock1 = [self.containView viewWithTag:1001];
    btnLock1.userInteractionEnabled = NO;
    [btnLock1 setSelected:user.isFriend];
    
    UIButton *btnLock2 = [self.containView viewWithTag:1002];
    btnLock2.userInteractionEnabled = NO;
    [btnLock2 setSelected:each];
    
}


#pragma mark - action

// 点击背景关闭
-(void)addBgTapAction{
    [self hide];
}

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
    [[UIApplication sharedApplication].keyWindow endEditing:YES];
    if (self.isHidden) {
        self.hidden = NO;
        [view bringSubviewToFront:self];
    } else {
        [view addSubview:self];
        [view bringSubviewToFront:self];
    }
    float h = self.containView.height;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.y -= h;
    } completion:^(BOOL finished) {

    }];
}

// 甜蜜热聊入口
-(void)unlockAction{
    !self.unlockActionHandler ?: self.unlockActionHandler();
    [self hide];
}

+ (void)showIntimacyView:(GCUserModel *)user callIntimacy:(int64_t)inti protectEach:(BOOL)each inView:(UIView *)view unlockTaskBlock:(void (^)(void))unlockTaskBlock {
    
    QX9_GCChatIntimacyView_MY7 *v = [[QX9_GCChatIntimacyView_MY7 alloc] initWithFrame:view.bounds];
    [v showInView:view];
    [v attachWithUser:user callIntimacy:inti protectEach:each];
    v.unlockActionHandler = unlockTaskBlock;
    
}


@end
