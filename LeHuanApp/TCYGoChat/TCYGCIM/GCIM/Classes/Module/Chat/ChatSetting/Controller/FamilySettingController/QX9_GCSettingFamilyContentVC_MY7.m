//
//  GCSettingFamilyContentVC.m
//  GCIM
//
//  Created by xqh on 2022/2/21.
//

#import "QX9_GCSettingFamilyContentVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <YYCategories/UIGestureRecognizer+YYAdd.h>

#import <AFModule/AFTextModule.h>

@interface QX9_GCSettingFamilyContentVC_MY7 ()<UITextViewDelegate>
@property (nonatomic, assign) GCFamilyUpdateType updateType;

@property (nonatomic, strong) UITextView *textV;
/// 0/20
@property (nonatomic, strong) UILabel *rightBottomLab;
@property (nonatomic, strong) UILabel *placeholderLb;

@end

@implementation QX9_GCSettingFamilyContentVC_MY7

- (instancetype)initWithViewType:(GCFamilyUpdateType)updateType {
    if (self = [super init]) {
        self.updateType = updateType;
    }
    return self;
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    self.view.backgroundColor = GCColor_Background;
    
    [self initNavigationItemWithTitle:@"" backgroundColor:UIColor.whiteColor showLine:NO];
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    switch (self.updateType) {
        case GCFamilyUpdateType_name:
            title.text = @"家族名称";
            break;
        case GCFamilyUpdateType_manifesto:
            title.text = @"家族宣言";
            break;
        case GCFamilyUpdateType_ann:
            title.text = @"家族公告";
            break;
        default:
            break;
    }
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
        
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setTitle:@"保存" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    rightBtn.titleLabel.font = GCFont_Regular(16);
    [rightBtn addTarget:self action:@selector(saveAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:rightBtn];
    [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.right.offset(-20);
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

    [self configSubview];
    
    WeakSelf(self);
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc]initWithActionBlock:^(id  _Nonnull sender) {
        [weakself.textV resignFirstResponder];
    }];
    [self.view addGestureRecognizer:tap];
}

- (void)configSubview {
    
    UIView *bgView = [[UIView alloc] initWithFrame:CGRectMake(0, NaviBar_H + 10, Screen_W, 160)];
    bgView.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:bgView];
    
    self.textV = [[UITextView alloc] initWithFrame:CGRectMake(26, 10, bgView.width - 26*2, bgView.height - 14*2)];
    self.textV.font = GCFont_Regular(16);
    self.textV.delegate = self;
    
    self.textV.module.maxLenght = self.updateType == GCFamilyUpdateType_name ?  MAXFLOAT : 200;
    [bgView addSubview:self.textV];


    [self.textV addSubview:self.placeholderLb];
    [self.placeholderLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(5);
        make.top.offset(8);
    }];
    
    self.rightBottomLab = UILabel.new;
    self.rightBottomLab.font = GCFont_Regular(14);
    self.rightBottomLab.textColor = GCColor_Text3;
    self.rightBottomLab.text = self.updateType == GCFamilyUpdateType_name ? @"" : @"0/200";
    [self.view addSubview:self.rightBottomLab];
    [self.rightBottomLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.equalTo(bgView.mas_bottom).offset(8);
    }];
    
    if (self.updateType == GCFamilyUpdateType_ann && self.familyDetail.info.announcement.length) {
        self.textV.text = self.familyDetail.info.announcement;
    }
    if (self.updateType == GCFamilyUpdateType_name && self.familyDetail.info.name.length) {
        self.textV.text = self.familyDetail.info.name;
    }
    if (self.updateType == GCFamilyUpdateType_manifesto && self.familyDetail.info.manifesto.length) {
        self.textV.text = self.familyDetail.info.manifesto;
    }

}

- (UILabel *)placeholderLb {
    if (!_placeholderLb) {
        _placeholderLb = [UILabel new];
        _placeholderLb.textColor = GCColor_Text4;
        _placeholderLb.font = GCFont_Regular(16);
        _placeholderLb.text = @"请输入内容";

    }
    return _placeholderLb;
}

#pragma mark - text view delegate

- (void)textViewDidChange:(UITextView *)textView {
    self.placeholderLb.hidden = textView.text.length;
    if (self.updateType == GCFamilyUpdateType_name) {
        self.rightBottomLab.text = @"";
        return;
    }
    self.rightBottomLab.text = [NSString stringWithFormat:@"%ld/%d",(long)textView.text.length,self.updateType == GCFamilyUpdateType_name ?  10 : 200];
}

- (BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text {
    
    if (self.updateType == GCFamilyUpdateType_name) {
        self.rightBottomLab.text = @"";
        return YES;
    }
    
    self.rightBottomLab.text = [NSString stringWithFormat:@"%ld/%d",(long)textView.text.length,self.updateType == GCFamilyUpdateType_name ?  10 : 200];
    return YES;
}

#pragma mark - action

- (void)saveAction:(UIButton *)sender {

    BOOL infoChange = YES;
    if (self.updateType == GCFamilyUpdateType_name) {
        if (self.textV.text.length <= 0 || self.textV.text.length > 10) {
            MWToast.showMsg(@"家族名只可1~10字哦");
            return;
        }
        if ([self.familyDetail.info.name isEqualToString: self.textV.text]) {
            infoChange = NO;
        }
    }
    
    if (self.updateType == GCFamilyUpdateType_ann) {
        if ([self.familyDetail.info.announcement isEqualToString: self.textV.text]) {
            infoChange = NO;
        }
    }
    
    if (self.updateType == GCFamilyUpdateType_manifesto) {
        if ([self.familyDetail.info.manifesto isEqualToString: self.textV.text]) {
            infoChange = NO;
        }
    }
        
    if (infoChange == NO) {
        if (!GCModuleService.isSocketLoggedIn) {
            MWToast.showMsg(@"当前网络异常，请检查网络后重试");
        } else {
            [self backAction:nil];
            MWToast.showMsg(@"操作成功");
        }
        return;
    }
    
    
    __weak typeof(self) weakSelf = self;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            if (weakSelf.updateType == GCFamilyUpdateType_ann) {
                weakSelf.familyDetail.info.announcement = weakSelf.textV.text;
            }
            if (weakSelf.updateType == GCFamilyUpdateType_name) {
                weakSelf.familyDetail.info.name = weakSelf.textV.text;
            }
            if (weakSelf.updateType == GCFamilyUpdateType_manifesto) {
                weakSelf.familyDetail.info.manifesto = weakSelf.textV.text;
            }
            [weakSelf backAction:nil];
            MWToast.showMsg(@"操作成功");
        } else {
            if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                if (weakSelf.familyDetail.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:weakSelf.familyDetail.info.account familyId:weakSelf.familyDetail.info.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }
        }
    }] updateFamilyWithType:self.updateType famiyId:self.familyDetail.info.familyId value:self.textV.text];
    
}

- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}



@end
