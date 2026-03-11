//
//  GCPushTipView.m
//  GCIM
//
//  Created by xqh on 2022/3/16.
//

#import "QX9_GCPushTipView_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCPushTipView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    self.containView = [UIView new];
    self.containView.backgroundColor = GCColorFromString(@"#F7F7F8");
    [self.containView roundCornerRadius:8 borderWidth:0 borderColor:nil];
    [self addSubview:self.containView];
    [self.containView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.offset(10);
        make.height.mas_equalTo(40);
    }];
    
    UIImageView *imgV = [[UIImageView alloc] initWithFrame:CGRectMake(12, 12, 16, 16)];
    imgV.image = [GCIMModuleService imageNamed:@"im_pushtip_icon"];
    [self.containView addSubview:imgV];
    
    self.labTip = [[UILabel alloc] initWithFrame:CGRectMake(32, 12, 160, 16)];
    self.labTip.font = GCFont_Semibold(12);
    self.labTip.textColor = GCColor_Text2;
    self.labTip.text = @"打开通知，及时接收消息";
    [self.containView addSubview:self.labTip];
    
    self.btn = [UIButton new];
    [self.btn addTarget:self action:@selector(changeAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.btn setBackgroundImage:[GCIMModuleService imageNamed:@"im_pushtip_switch1"] forState:UIControlStateNormal];
    [self.containView addSubview:self.btn];
    
//    UISwitch *swit = [UISwitch new];
//    [swit addTarget:self action:@selector(changeAction:) forControlEvents:UIControlEventTouchUpInside];
//    [swit roundCornerRadius:16 borderWidth:0 borderColor:nil];
//    swit.backgroundColor = GCColorFromString(@"#E3E3E5");
    
//    [self.containView addSubview:swit];
    
    [self.btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.labTip.mas_centerY);
        make.right.offset(-8);
        make.width.mas_equalTo(35);
        make.height.mas_equalTo(20);
    }];
}


- (void)changeAction:(UIButton *)sender {
//    swit.on = !swit.isOn;
    [GCModuleService openAppSetting];
}

@end
