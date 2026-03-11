//
//  GCNameAuthFailViewController.m
//  GCMine
//
//  Created by Yufei on 2022/2/21.
//

#import "QX9_GCNameAuthFailViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCNameAuthFailViewController_MY7 ()

@property (nonatomic, copy) NSString * certifyId;
@property (nonatomic, copy) NSString * orderNo;

@end

@implementation QX9_GCNameAuthFailViewController_MY7

- (instancetype)initWithCertifyId:certifyId orderNo:orderNo {
    if (self = [super init]) {
        self.orderNo = orderNo;
        self.certifyId = certifyId;
    }
    return self;
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupView];
    
   
//    [[self.api makeCompletionHandler:^(MWResponseModel *responseResult) {
//        if (responseResult.isSuccess) {
//
//        } else {
//            MWToast.showMsg(responseResult.msg);
//        }
//    }] getIdAuthResultWithCertifyId:self.certifyId orderNo:self.orderNo];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        MWToast.showMsg(@"认证失败，请重试");
    });
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(18);
    [self.view addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.bottom.equalTo(self.view.mas_centerY);
    }];
    titleLab.text = @"验证不通过";
    
    UIImageView * iconV = [UIImageView new];
    iconV.image = [GCMineModuleService imageNamed:@"AuthNameFaceFail"];
    [self.view addSubview:iconV];
    [iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(90);
        make.centerX.offset(0);
        make.bottom.equalTo(titleLab.mas_top).offset(-11);
    }];
    
    UILabel * desLab = [UILabel new];
    desLab.textColor = GCColor_Text1;
    desLab.font = GCFont_Regular(16);
    [self.view addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.top.equalTo(titleLab.mas_bottom).offset(58);
    }];
    desLab.text = @"请保持面部在框内，并按提示做操作";
    
    UIButton * retryBtn = [UIButton new];
    [retryBtn addTarget:self action:@selector(retryAction)  forControlEvents:UIControlEventTouchUpInside];
    [retryBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [retryBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    retryBtn.titleLabel.font = GCFont_Regular(16);
    
    [retryBtn setTitle:@"再试一次" forState:UIControlStateNormal];
    
    retryBtn.layer.cornerRadius = 10;
    retryBtn.clipsToBounds = YES;
    
    [self.view addSubview:retryBtn];
    [retryBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(50);
        make.top.equalTo(desLab.mas_bottom).offset(60);
    }];
}

#pragma mark- Event

/// 重试
- (void)retryAction {
    !self.retryBlk?:self.retryBlk();
    [self dismissViewControllerAnimated:YES completion:nil];
}

#pragma mark- Getting

@end
