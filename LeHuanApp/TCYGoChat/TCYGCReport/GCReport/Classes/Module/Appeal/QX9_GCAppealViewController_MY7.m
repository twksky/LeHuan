//
//  GCAppealViewController.m
//  GCReport
//
//  Created by xqh on 2022/3/7.
//

#import "QX9_GCAppealViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCAppealTableViewCell_MY7.h"
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import <GCPublic/GCApi+Report.h>
#import <GCPublic/GCApi+Public.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"


@interface QX9_GCAppealViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong) UITableView *tableView;
@property (nonatomic, strong) NSMutableArray *dataArray;

@property (nonatomic, strong) UIButton *btnCircle;
@property (nonatomic, strong) UIView *bgView;
@property (nonatomic, strong) UIButton *btn;
@end

@implementation QX9_GCAppealViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    self.title = @"申诉流程";
    self.view.backgroundColor = GCColor_Background;

    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionDisable;
    
    [self initNavigationItemWithTitle:@"申诉流程" backgroundColor:UIColor.whiteColor showLine:NO];
    
    
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    title.text = @"申诉流程";
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
        
    UIButton *backBtn = [UIButton new];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.left.offset(0);
        make.width.mas_equalTo(62);
        make.height.mas_equalTo(22);
    }];
    
    [self configSubviews];
    
    [self configData];

}

- (void)configSubviews {
    
    NSString *failReason = @"";
    NSString *name = [NSString stringWithFormat:@"%@号",kAppName];
    GCAppealStatus appealStatus = GCAppealStatus_None;
    if ([self.appealModel isKindOfClass:GCFamilyAppealModel.class]) {
        GCFamilyAppealModel *familyAppealModel = self.appealModel;
        appealStatus = familyAppealModel.appealStatus;
        failReason = familyAppealModel.appealInfo.failReason;
        name = @"家族号";
    } else if ([self.appealModel isKindOfClass:GCUserAppealModel.class]) {
        GCUserAppealModel *userAppealModel = self.appealModel;
        appealStatus = userAppealModel.appealStatus;
        failReason = userAppealModel.appealInfo.failReason;
        name = [NSString stringWithFormat:@"%@号",kAppName];
    }
    
    if (appealStatus == GCAppealStatus_None) {
        
        if (_bgView) {
            [_bgView removeFromSuperview];
        }
        if (_btn) {
            [self.btn removeFromSuperview];
        }
        [self configTableView];
        
    } else if (appealStatus == GCAppealStatus_Ing ||
               appealStatus == GCAppealStatus_Fail) {
        if (_tableView) {
            [self.tableView removeFromSuperview];
        }
        
        self.bgView = [[UIView alloc] initWithFrame:CGRectMake(0, NaviBar_H, Screen_W, 292)];
        self.bgView.backgroundColor = UIColor.whiteColor;
        [self.view addSubview:self.bgView];
        
        
        UIImageView *statusImgV = [UIImageView new];
        NSString *imgStr = appealStatus == GCAppealStatus_Ing ? @"icon_appeal_status_ing" : @"icon_appeal_status_fail";
        statusImgV.image = [GCReportModuleService imageNamed:imgStr];
        [self.bgView addSubview:statusImgV];
        
        [statusImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.top.offset(40);
            make.width.height.mas_equalTo(80);
            
        }];
        
        UILabel *titleLab = [UILabel new];
        titleLab.font = GCFont_Regular(16);
        titleLab.textColor = GCColor_Text1;
        titleLab.text = appealStatus == GCAppealStatus_Ing ? @"申诉已提交，审核中" : @"审核驳回";
        [self.bgView addSubview:titleLab];
        
        [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(statusImgV.mas_bottom).offset(10);
            make.centerX.offset(0);
        }];
        
        
        NSString *str = [NSString stringWithFormat:@"%@%@解封申诉已提交，工作人员将在3-5个工作日内审核，审核结果将以短信形式通知，届时请留意手机短信",name,self.targetAccount];
        if (appealStatus == GCAppealStatus_Fail) {
            str = [NSString stringWithFormat:@"%@%@解封申诉已被驳回，驳回原因为“%@”。你可补充理由再次发起。",name,self.targetAccount,failReason.length ? failReason : @""];
        }
        
        UILabel *desLab = [UILabel new];
        desLab.font = GCFont_Regular(14);
        desLab.textColor = GCColor_Text1;
        desLab.text = str;
        desLab.numberOfLines = 0;
        desLab.textAlignment = NSTextAlignmentCenter;
        [self.bgView addSubview:desLab];
        
        [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(titleLab.mas_bottom).offset(24);
            make.left.offset(29);
            make.right.offset(-29);
        }];

        NSString *btnTitile = appealStatus == GCAppealStatus_Ing ? @"我知道了" : @"重新提交";
        self.btn = [UIButton new];
        self.btn.backgroundColor = GCColor_Red;
        self.btn.titleLabel.font = GCFont_Regular(16);
        [self.btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [self.btn setTitle:btnTitile forState:UIControlStateNormal];
        [self.btn addTarget:self action:@selector(btnClick:) forControlEvents:UIControlEventTouchUpInside];
        [self.btn roundCornerRadius:8 borderWidth:0 borderColor:nil];
        [self.view addSubview:self.btn];
        
        [self.btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.bgView.mas_bottom).offset(16);
            make.left.offset(16);
            make.right.offset(-16);
            make.height.mas_equalTo(50);
        }];
    }
}


- (void)configTableView {
    [self.view addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.right.bottom.left.offset(0);
    }];
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.tableView registerClass:QX9_GCAppealTableViewCell_MY7.class forCellReuseIdentifier:@"GCAppealTableViewCell"];

    UIView *footerView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 120 + SafeArea_H)];
    UIButton *commitBtn = [UIButton new];
    [commitBtn setTitle:@"提交" forState:UIControlStateNormal];
    [commitBtn setBackgroundColor:GCColor_Red];
    [commitBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
    commitBtn.titleLabel.font = GCFont_Regular(16);
    [commitBtn addTarget:self action:@selector(commitAction:) forControlEvents:UIControlEventTouchUpInside];
    [footerView addSubview:commitBtn];
    [commitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(20);
        make.right.offset(-20);
        make.height.mas_equalTo(50);
        make.top.offset(16);
    }];
    
    
    
    QX9_GCLinkLabel_MY7 * desLab = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(12) linkFont:GCFont_Regular(12) textColor:GCColor_Text4 textLinkColor:GCColorFromString(@"#2C7AEF")];
    NSString * linkStr =  @"《解禁承诺书》";
    NSString * desStr =  [NSString stringWithFormat:@"我已阅读并同意%@",linkStr];
    [footerView addSubview:desLab];
    [desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(-12);
        make.top.equalTo(commitBtn.mas_bottom).offset(18);
    }];

    self.btnCircle = [UIButton new];
    [self.btnCircle setImage:[GCModuleService imageNamed:@"icon_unselect_gray_22"] forState:UIControlStateNormal];
    [self.btnCircle setImage:[GCModuleService imageNamed:@"icon_select_red_22"] forState:UIControlStateSelected];
    [self.btnCircle addTarget:self action:@selector(agreeAction:) forControlEvents:UIControlEventTouchUpInside];
    [footerView addSubview:self.btnCircle];
    
    [self.btnCircle mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(desLab.mas_left).offset(-3);
        make.width.height.mas_equalTo(22);
        make.centerY.equalTo(desLab.mas_centerY);
    }];
    
    WeakSelf(self);
    [desLab setText:desStr linkStr:linkStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
        //协议点击
        UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeBiden]];
        [weakself.navigationController pushViewController:vc animated:YES];
    }];

    
    self.tableView.tableFooterView = footerView;
    
}


- (void)configData {
    self.dataArray = [[NSMutableArray alloc]init];
    
    QX9_GCAppealCellModel_MY7 *qqModel = [QX9_GCAppealCellModel_MY7 modelWithTitle:@"*QQ号" desc:@"请输入QQ号" type:GCAppealCellType_InputNum];
    QX9_GCAppealCellModel_MY7 *realNameModel = [QX9_GCAppealCellModel_MY7 modelWithTitle:@"*真实姓名" desc:@"请输入真实姓名" type:GCAppealCellType_InputNoEmoji];
    QX9_GCAppealCellModel_MY7 *phoneModel = [QX9_GCAppealCellModel_MY7 modelWithTitle:@"*手机号码" desc:@"请输入您的手机号码" type:GCAppealCellType_InputNum];
    QX9_GCAppealCellModel_MY7 *idNumModel = [QX9_GCAppealCellModel_MY7 modelWithTitle:@"*身份证号" desc:@"请输入您的身份证号码" type:GCAppealCellType_InputNoEmoji];

    QX9_GCAppealCellModel_MY7 *idCardModel = [QX9_GCAppealCellModel_MY7 modelWithTitle:@"*身份证照" desc:@"1.请手持本人身份证，脸部清晰且不能被遮挡；\n2.确保身份证上的所有信息清晰可见、完整；\n3.照片内容真实有效，不得做任何修改。" type:GCAppealCellType_IdCard];

    QX9_GCAppealCellModel_MY7 *reasonModel = [QX9_GCAppealCellModel_MY7 modelWithTitle:@"*申诉理由" desc:@"（必填）请详细描述一下申诉的理由" type:GCAppealCellType_Reason];

    self.dataArray = @[qqModel,realNameModel,phoneModel,idNumModel,idCardModel,reasonModel].mutableCopy;
    
}

- (void)agreeAction:(UIButton *)sender {
    sender.selected = !sender.isSelected;

}


#pragma mark - action

- (void)popVC {
    if (self.navigationController.viewControllers.count > 1) {
        [self.navigationController popViewControllerAnimated:YES];
    } else {
        [self.navigationController dismissViewControllerAnimated:YES completion:nil];
    }

}

- (void)backAction:(UIButton *)sender {
    [self popVC];
    
    if ([self.appealModel isKindOfClass:GCUserAppealModel.class]) {
        [GCReportModuleService requestUserAccount:self.targetAccount appealStatusComplete:^(GCAccountStatus status ,id model, BOOL isCancel,NSString *account) {
            if (status == GCAccountStatusActiveAllBan) {
                if (isCancel) {
                    [GCModuleService logout];
                } else {
                    [GCReportModuleService showAppealViewControllerWithModel:model targetAccount:account];
                }
            } else {
                
            }
        }];
    }
}

- (void)btnClick:(UIButton *)sender {
    
    GCAppealStatus appealStatus = GCAppealStatus_None;
    if ([self.appealModel isKindOfClass:GCFamilyAppealModel.class]) {
        GCFamilyAppealModel *familyAppealModel = self.appealModel;
        appealStatus = familyAppealModel.appealStatus;
        if (appealStatus == GCAppealStatus_Ing) {
            [self popVC];
        } else {
            
            [self.appealModel setAppealStatus:GCAppealStatus_None];
            [self configSubviews];
        }
    } else if ([self.appealModel isKindOfClass:GCUserAppealModel.class]) {
        GCUserAppealModel *userAppealModel = self.appealModel;
        appealStatus = userAppealModel.appealStatus;
        if (appealStatus == GCAppealStatus_Ing) {
            if (userAppealModel.accountStatus == GCAccountStatusActiveAllBan) {
                [GCModuleService logout];
            }
            [self popVC];
            
        } else {
            
            [self.appealModel setAppealStatus:GCAppealStatus_None];
            [self configSubviews];
        }

    }

    
}

- (void)commitAction:(UIButton *)sender {

    if (!self.btnCircle.isSelected) {
        MWToast.showMsg(@"请阅读下方承诺书并勾选");
        return;
    }
    
    for (QX9_GCAppealCellModel_MY7 *cellModel in self.dataArray) {
        if (cellModel.type == GCAppealCellType_IdCard) {
            for (id sub in cellModel.images) {
                if (![sub isKindOfClass:UIImage.class]) {
                    MWToast.showMsg(@"请填写上方各项申诉材料");
                    return;
                }
            }
        } else {
            if (!cellModel.inputStr.length) {
                MWToast.showMsg(@"请填写上方各项申诉材料");
                return;
            }
        }
    }
    
    NSString *qqStr = [self.dataArray[0] inputStr];
    NSString *realStr = [self.dataArray[1] inputStr];
    NSString *phoneStr = [self.dataArray[2] inputStr];
    NSString *idNumStr = [self.dataArray[3] inputStr];
    NSString *resonStr = [self.dataArray[5] inputStr];

    NSMutableArray *imgDatas = [NSMutableArray new];
    for (UIImage *img in [self.dataArray[4] images]) {
        [imgDatas addObject:UIImageJPEGRepresentation(img, 1)];
    }
    
    GCAppealType appealType = GCAppealType_User;
    if ([self.appealModel isKindOfClass:GCFamilyAppealModel.class]) {
        appealType = GCAppealType_Famil;
    }
    
    MWToast *toast = MWToast.showHud();
    __weak typeof(self) weakSelf = self;
    [GCApi uploadFilesWithDataArray:imgDatas filePathArray:nil fileType:GCFileTypeImage bucketType:GCOssBucketType_Common progress:^(float progress) {
        
    } completion:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            NSMutableArray *imgStrArr = [NSMutableArray new];
            for (MWResponseModel *imgStrRsp in response.data) {
                [imgStrArr addObject:imgStrRsp.data];
            }
            [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
                [toast hide];
                if (response.isSuccess) {
                    [weakSelf.appealModel setAppealStatus:GCAppealStatus_Ing];
                    [weakSelf configSubviews];
                } else {
                    MWToast.showMsg(response.msg);
                }
            }] appealWithType:appealType qqAccount:qqStr realName:realStr phone:phoneStr idNumber:idNumStr idCardImages:imgStrArr reason:resonStr];
        } else {
            [toast hide];
            MWToast.showMsg(@"上传图片失败");
        }
    }];
    
}

#pragma mark - tableview

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArray.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCAppealTableViewCell_MY7 *cell = [self.tableView dequeueReusableCellWithIdentifier:@"GCAppealTableViewCell"];
    if (!cell) {
        cell = [[QX9_GCAppealTableViewCell_MY7 alloc] initWithStyle:(UITableViewCellStyleSubtitle) reuseIdentifier:@"GCAppealTableViewCell"];
    }
    
    cell.model = self.dataArray[indexPath.row];
    
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCAppealCellModel_MY7 *model = self.dataArray[indexPath.row];
    if (model.type == GCAppealCellType_IdCard) return 289.0;
    if (model.type == GCAppealCellType_Reason) return 187.0;

    return 54.0;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *head = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 28)];
    head.backgroundColor = GCColorFromString(@"#F7F7F8");
    
    NSString *tipAccount = @"";
    if ([self.appealModel isKindOfClass:GCFamilyAppealModel.class]) {
        tipAccount = @"家族号";
    } else if ([self.appealModel isKindOfClass:GCUserAppealModel.class]) {
        tipAccount = @"账号";
    }

    UILabel *lab = [UILabel new];
    lab.text = [NSString stringWithFormat:@"%@：%@",tipAccount,self.targetAccount];
    lab.textColor = GCColor_Text2;
    lab.font = GCFont_Regular(12);
    [head addSubview:lab];
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(26);
        make.top.offset(4);
    }];
    [lab setContentCompressionResistancePriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    [lab setContentHuggingPriority:UILayoutPriorityRequired forAxis:UILayoutConstraintAxisHorizontal];
    
    NSString *banReason = @"";
    if ([self.appealModel isKindOfClass:GCFamilyAppealModel.class]) {
        GCFamilyAppealModel *familyAppealModel = self.appealModel;
        banReason = familyAppealModel.freezeInfo.freezeReason;
    } else if ([self.appealModel isKindOfClass:GCUserAppealModel.class]) {
        GCUserAppealModel *userAppealModel = self.appealModel;
        banReason = userAppealModel.banInfo.banReason;
    }

    
    UILabel *lab1 = [UILabel new];
    lab1.text = [NSString stringWithFormat:@"封禁原因：%@",banReason];
    lab1.textColor = GCColor_Text2;
    lab1.textAlignment = NSTextAlignmentRight;
    lab1.font = GCFont_Regular(12);
    [head addSubview:lab1];
    [lab1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-26);
        make.top.offset(4);
        make.left.equalTo(lab.mas_right);
    }];

    
    return head;
    
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 28;
}


#pragma mark -

- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorColor = GCColor_Line;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [UIView new];

        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
    }
    return _tableView;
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
