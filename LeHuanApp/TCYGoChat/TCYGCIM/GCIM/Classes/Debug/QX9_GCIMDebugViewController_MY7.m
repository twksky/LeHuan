//
//  GCIMDebugViewController.m
//  GCIM
//
//  Created by xqh on 2022/2/8.
//

#import "QX9_GCIMDebugViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCIMDebugViewController_MY7 ()

@property (nonatomic, strong) UITextField *userIDTF;
@property (nonatomic, strong) UISwitch *switchBtn;

@end

@implementation QX9_GCIMDebugViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.whiteColor;
    // Do any additional setup after loading the view.
    

    
    
    self.userIDTF = [UITextField new];
    self.userIDTF.placeholder = @"user id";
    self.userIDTF.backgroundColor = UIColor.lightGrayColor;
    self.userIDTF.keyboardType = UIKeyboardTypeNumberPad;
    [self.view addSubview:self.userIDTF];
    
    UIButton *btn = [UIButton new];
    [btn setTitle:@"search" forState:UIControlStateNormal];
    btn.backgroundColor = UIColor.lightGrayColor;
    [btn addTarget:self action:@selector(searchUser:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    
    [self.userIDTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(100);
        make.left.offset(16);
        make.right.equalTo(btn.mas_left).offset(-10);
        make.height.mas_equalTo(40);
    }];
    
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.equalTo(self.userIDTF.mas_centerY);
        make.width.mas_equalTo(60);
        make.height.mas_equalTo(40);
    }];
    
    UITextField *refreshTimesTF = [UITextField new];
    refreshTimesTF.placeholder = @"自动发送消息间隔时间";
    [refreshTimesTF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    refreshTimesTF.keyboardType = UIKeyboardTypeNumberPad;
    refreshTimesTF.leftViewMode = UITextFieldViewModeAlways;
    NSString *strDura = [[NSUserDefaults standardUserDefaults] valueForKey:@"debug_IMTestSendMsgDura"];
    if (!strDura.length || strDura.integerValue == 0) {
        strDura = @"800";
        [[NSUserDefaults standardUserDefaults] setValue:strDura forKey:@"debug_IMTestSendMsgDura"];
    }
    refreshTimesTF.text = strDura;
    
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 150, 22)];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(0, 0, 150, 22)];
    lab.text = @"自动发送间隔(ms)： ";
    lab.font = [UIFont systemFontOfSize:14];
    [v addSubview:lab];
    refreshTimesTF.leftView = v;
    [self.view addSubview:refreshTimesTF];
    
    [refreshTimesTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.equalTo(self.userIDTF.mas_bottom).offset(10);
        make.right.offset(0);
        make.height.mas_equalTo(30);
    }];

}

#pragma mark -


- (void)textFieldDidChange:(UITextField *)textF {
    NSLog(@"textf = %@",textF.text);
    [[NSUserDefaults standardUserDefaults] setValue:textF.text.length ? textF.text : @"0" forKey:@"debug_IMTestSendMsgDura"];
}

- (void)searchUser:(UIButton *)sender {
    [self.userIDTF resignFirstResponder];
//    GCNavigationController *nav = [[GCNavigationController alloc] initWithRootViewController:[GCMineModuleService getUserInfoViewController:self.userIDTF.text.integerValue withFromType:GCUserDetailFromTypeNone]];
//   [self presentViewController:nav animated:YES completion:nil] ;
    [self.navigationController pushViewController:[GCMineModuleService getUserInfoViewController:self.userIDTF.text.integerValue withFromType:GCUserDetailFromTypeNone] animated:YES];

}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
