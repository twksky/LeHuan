//
//  GCHomeDebugViewController.m
//  AFBrowser
//
//  Created by pst on 2022/2/24.
//

#import "GCHomeDebugViewController.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
@interface GCHomeDebugViewController ()
@property (nonatomic, strong) UISwitch *switchBtn;
@end

@implementation GCHomeDebugViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    BOOL isOn = [[NSUserDefaults.standardUserDefaults valueForKey:@"h5debug_switch"] boolValue];
    
    _switchBtn = [[UISwitch alloc] init];
    [_switchBtn addTarget:self action:@selector(switchBtnAction:) forControlEvents:UIControlEventValueChanged];
    [self.view addSubview:_switchBtn];
    _switchBtn.on = isOn;
    [_switchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.view);
    }];
    
    UILabel *lab = [[UILabel alloc] init];
    lab.text = @"是否切换为：http://123.57.139.215:9092";
    lab.textAlignment = 1;
    lab.textColor = GCColor_Text1;
    lab.font = GCFont_Regular(16);
    [self.view addSubview:lab];
    [_switchBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.switchBtn.mas_bottom).mas_offset(10);
        make.left.right.equalTo(self.view);
        make.height.mas_equalTo(20);
    }];
}
#pragma mark - 开关
- (void)switchBtnAction:(UISwitch *)switchBtn {
    [NSUserDefaults.standardUserDefaults setValue:@(switchBtn.isOn) forKey:@"h5debug_switch"];
}


@end
