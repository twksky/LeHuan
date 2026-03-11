//
//  GCDebugChangeAddressViewController.m
//  GCPublic-GCPublic
//
//  Created by pst on 2022/2/25.
//

#import "QX9_GCDebugChangeAddressViewController_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCDebugChangeAddressViewController_MY7 ()
@property (nonatomic, strong) UISwitch *switchBtn;
@property (nonatomic, strong) UILabel *addressLab;
@end

@implementation QX9_GCDebugChangeAddressViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    
    [self configSubviews];
}

#pragma mark -- UI

-(void)configSubviews{
    [self initNavigationItemWithTitle:@"H5地址切换" backgroundColor:[UIColor clearColor] showLine:NO];
    // H5 地址设置
    BOOL isOn = [[NSUserDefaults.standardUserDefaults valueForKey:@"h5debug_switch"] boolValue];
    _switchBtn = [[UISwitch alloc] init];
    [_switchBtn addTarget:self action:@selector(switchBtnAction:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:_switchBtn];
    _switchBtn.on = isOn;
    [_switchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.centerY.equalTo(self.view);
    }];
    
    _addressLab = [[UILabel alloc] init];
    _addressLab.text = isOn ? @"当前地址：http://192.168.199.91:8082" : @"当前地址：http://123.57.139.215:9092" ;
    _addressLab.textAlignment = 1;
    _addressLab.textColor = GCColor_Text1;
    _addressLab.font = GCFont_Regular(16);
    [self.view addSubview:_addressLab];
    [_addressLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.switchBtn.mas_bottom).mas_offset(10);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(20);
    }];
    
    // 电视墙高度
    BOOL isTVOn = [[NSUserDefaults.standardUserDefaults valueForKey:@"tvwalldebug_switch"] boolValue];
    UISwitch *tvSwitch = [[UISwitch alloc] init];
    [tvSwitch addTarget:self action:@selector(tvSwitchBtnAction:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:tvSwitch];
    tvSwitch.on = isTVOn;
    [tvSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.view);
        make.bottom.mas_equalTo(self.switchBtn.mas_top).mas_offset(-(20 + 30));
    }];
    UILabel *tvLab = [[UILabel alloc] init];
    tvLab.textAlignment = 1;
    tvLab.text = @"是否开启电视墙整屏高";
    tvLab.textColor = GCColor_Text1;
    tvLab.font = GCFont_Regular(16);
    [self.view addSubview:tvLab];
    [tvLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(tvSwitch.mas_bottom).mas_offset(10);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(20);
    }];
    
}
#pragma mark - 开关
- (void)switchBtnAction:(UISwitch *)switchBtn {
    [NSUserDefaults.standardUserDefaults setValue:@(switchBtn.isOn) forKey:@"h5debug_switch"];
   
    self.addressLab.text = switchBtn.isOn ? @"当前地址：http://192.168.199.91:8082" : @"当前地址：http://123.57.139.215:9092" ;
}
- (void)tvSwitchBtnAction:(UISwitch *)switchBtn {
    [NSUserDefaults.standardUserDefaults setValue:@(switchBtn.isOn) forKey:@"tvwalldebug_switch"];
}
@end
