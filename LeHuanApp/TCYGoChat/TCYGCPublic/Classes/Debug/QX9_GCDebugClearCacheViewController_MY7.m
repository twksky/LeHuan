//
//  GCDebugClearCacheViewController.m
//  GCPublic
//
//  Created by Yufei on 2022/3/11.
//

#import "QX9_GCDebugClearCacheViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "MWCache+Disk.h"

@interface QX9_GCDebugClearCacheViewController_MY7 ()

@end

@implementation QX9_GCDebugClearCacheViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    //按钮
    UIButton * btn = [UIButton new];
    btn.backgroundColor = [UIColor lightGrayColor];
    btn.titleLabel.font = GCFont_Regular(14);
    [btn setTitle:@"清除签到缓存" forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [btn addTarget:self action:@selector(clickAction) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btn];
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(100);
        make.height.mas_equalTo(40);
        make.centerX.equalTo(self.view);
        make.top.offset(NaviBar_H + 30);
    }];
    
  
}

#pragma mark- Event
- (void)clickAction {
    MWCache.lastSignInTime = nil;
    MWCache.lastAutoSignInTime = nil;
    MWCache.lastShitiTime = nil;
    MWToast.showMsg(@"清除签到缓存成功");
}

#pragma mark- Getting



@end
