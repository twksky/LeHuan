//
//  GCSettingFamilyRedPackVC.m
//  GCIM
//
//  Created by HuanZheng on 2022/5/10.
//

#import "QX9_GCSettingFamilyRedPackVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import "TCYGCApi+IM.h"
#import "QX9_GCFamilyJoinRedPackModel_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "GCFamilyDetailModel.h"
#import <YYCategories/NSObject+YYAddForKVO.h>
#import "QX9_GCFamilySettingAddCoinView_MY7.h"
#import "QX9_GCFamilySettingRedPackView_MY7.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCSettingFamilyRedPackVC_MY7 ()
//内容容器
@property (nonatomic, strong) UIScrollView *contentView;
//说明部分
@property (nonatomic, strong) UIImageView *explainView;
//说明文本描述
@property (nonatomic, strong) UITextView *explainTextView;
//设置部分
@property (nonatomic, strong) UIView *settingView;
//开关
@property (nonatomic, strong) UISwitch *cSwitch;
//添加金币部分
@property (nonatomic, strong) UIView *addCoinView;
//金币池数
@property (nonatomic, strong) UILabel *totalCoinLabel;
//加入获取多少红包显示容器
@property (nonatomic, strong) UIView *perRedPackView;
//每个红包数
@property (nonatomic, strong) UILabel *perRedPackCountLabel;
//附言显示容器
@property (nonatomic, strong) UIView *attachView;
//附言内容
@property (nonatomic, strong) UILabel *attachLabel;
//开启失败
@property (nonatomic, strong) UILabel *openFailLabel;
//分割线
@property (nonatomic, strong) UIView *lineView;
//数据
@property (nonatomic, strong) GCFamilyJoinReward *model;
//开启开关失败
@property (nonatomic, assign) BOOL openFail;
//更新红包设置请求model
@property (nonatomic, strong) GCReqUpdateFamilyJoinRedPackModel *reqUpdateModel;
//红包设置view
@property (nonatomic, weak) QX9_GCFamilySettingRedPackView_MY7 *redPackView;
@end

@implementation QX9_GCSettingFamilyRedPackVC_MY7

- (void)dealloc {
    [self removeObserverBlocks];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

- (void)setupViews {
    self.title = @"家族红包池";
    self.view.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    [self.view addSubview:self.contentView];
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.mas_equalTo(16);
        make.width.mas_equalTo(Screen_W-32);
        make.height.mas_equalTo(Screen_H-NaviBar_H-SafeArea_H);
    }];
    [self.contentView addSubview:self.explainView];
    [self.explainView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(10);
        make.left.mas_equalTo(0);
        make.width.mas_equalTo(Screen_W-32);
        make.height.mas_greaterThanOrEqualTo(170);
    }];
    [self.contentView addSubview:self.settingView];
    [self.settingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.explainView.mas_bottom).offset(16);
        make.left.mas_equalTo(0);
        make.width.mas_equalTo(Screen_W-32);
        make.height.mas_greaterThanOrEqualTo(199);
    }];
    [self.contentView addSubview:self.addCoinView];
    [self.addCoinView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.settingView.mas_bottom).offset(16);
        make.left.mas_equalTo(0);
        make.width.mas_equalTo(Screen_W-32);
        make.height.mas_greaterThanOrEqualTo(98);
    }];
}

- (void)bindData {
    [self getNetData];
    @weakify(self);
    [self addObserverBlockForKeyPath:GCKeyPath(self, openFail) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        NSNumber *on = (NSNumber *)newVal;
        CGFloat height = 57;
        if (on.boolValue) {
            self.openFailLabel.hidden = NO;
            height = 75;
        } else {
            self.openFailLabel.hidden = YES;
        }
        [self.perRedPackView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(height);
        }];
        CGFloat sHeight = [self getSettingViewHeight];
        [self.settingView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(sHeight);
        }];
    }];
}

/// 获取网络数据
- (void)getNetData {
    @weakify(self);
    [[[[[self.api makeDataClass:QX9_GCFamilyJoinRedPackModel_MY7.class] makeHudOption:MWProgressHudOptionOnlyHud] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCFamilyJoinRedPackModel_MY7 *model = (QX9_GCFamilyJoinRedPackModel_MY7 *)response.data;
        self.model = model.info;
        [self refreshData];
        [self.view setPageStateWithResponseCode:response.code hasData:YES userInfo:nil];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.view setPageStateWithResponseCode:response.code hasData:NO userInfo:nil];
    }] getFamilyJoinRedPackInfo:self.familyDetail.info.familyId];
}

/// 更新红包设置
- (void)updateRedPackSetting:(void(^)(BOOL isSuccess))completion {
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCFamilyJoinRedPackModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCFamilyJoinRedPackModel_MY7 *model = (QX9_GCFamilyJoinRedPackModel_MY7 *)response.data;
        self.model = model.info;
        [self refreshData];
        !completion ?: completion(YES);
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
            if (MWCache.user.family.familyId == self.familyDetail.info.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                }];
                [self.redPackView hide];
            } else {
                MWToast.show(response.msg);
            }
        } else {
            MWToast.show(response.msg);
        }
        !completion ?: completion(NO);
    }] updateFamilyJoinRedPackInfoWithParam:[self.reqUpdateModel yy_modelToJSONObject]];
}

/// 刷新页面
- (void)refreshData {
    self.cSwitch.on = self.model.status == GCFamilyJoinRewardStatusOpen;
    self.totalCoinLabel.text = @(self.model.totalCoinNum/100).stringValue;
    if (self.model.onceCoinNum > 0) {
        if (self.model.status == GCFamilyJoinRewardStatusOpen) {
            self.perRedPackView.alpha = 1;
            self.attachView.alpha = 1;
        } else {
            self.perRedPackView.alpha = 0.3;
            self.attachView.alpha = 0.3;
        }
        self.perRedPackCountLabel.text = @(self.model.onceCoinNum / 100).stringValue;
        self.attachView.hidden = self.model.attach.length == 0;
        self.attachLabel.text = [NSString stringWithFormat:@"附言：%@", self.model.attach];
        [self.lineView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.perRedPackView.mas_bottom).offset(self.model.attach.length ? 54 : 18);
        }];
    }
    CGFloat height = [self getSettingViewHeight];
    [self.settingView mas_updateConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(height);
    }];
}

/// 获取setting区域高度
- (CGFloat)getSettingViewHeight {
    CGFloat height = 51;
    if (self.model.onceCoinNum > 0) {
        if (self.model.attach.length) {
            height = self.openFail ? 199 : 181;
        } else {
            height = self.openFail ? 163 : 145;
        }
    }
    return height;
}

/// 添加总金币
- (void)addCoinAction {
    QX9_GCFamilySettingAddCoinView_MY7 *addCoinView = [QX9_GCFamilySettingAddCoinView_MY7 showWithNum:0];
    __weak typeof(addCoinView) weakAddCoinView = addCoinView;
    addCoinView.inputTextHandler = ^(NSString * _Nonnull text) {
        @weakify(self);
        [[[[self.api makeDataClass:GCFamilyJoinAddRedPackModel.class] makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            GCFamilyJoinAddRedPackModel *model = (GCFamilyJoinAddRedPackModel *)response.data;
            self.totalCoinLabel.text = @(model.totalCoinNum / 100).stringValue;
            self.model.totalCoinNum = model.totalCoinNum;
            [weakAddCoinView hide];
            MWToast.show(@"添加家族红包成功");
        }] makeFailureHandler:^(MWResponseModel *response) {
            @strongify(self);
            switch (response.code) {
                case GCResponseCodeFailedLackCoin :
                case GCResponseCodeFailedLackCoinTotal:
                {
                    [MWAlerter alertBalanceNotEnoughWithFrontPage:@"家族红包池" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
                }
                    break;
                case GCResponseCodeFailedSendMsg_FamilyFreed: {
                    if (MWCache.user.family.familyId == self.familyDetail.info.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                        [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                        }];
                        [weakAddCoinView hide];
                    } else {
                        MWToast.showMsg(response.msg);
                    }
                }
                    break;

                default:
                    MWToast.showMsg(response.msg);
                    break;
            }
          
        }] addFamilyJoinRedPack:self.familyDetail.info.familyId coinNum:text.integerValue*100];
    };
}

//开关状态改变事件
- (void)stateChange:(UISwitch *)sender {
    if (self.model.onceCoinNum > 0) {
        if (sender.on) {
            self.reqUpdateModel.status = GCFamilyJoinRewardStatusOpen;
        } else {
            self.reqUpdateModel.status = GCFamilyJoinRewardStatusClose;
        }
        self.reqUpdateModel.attach = self.model.attach;
        self.reqUpdateModel.onceCoinNum = self.model.onceCoinNum;
        BOOL needShowFail = self.model.status == GCFamilyJoinRewardStatusClose;
        [self updateRedPackSetting:^(BOOL isSuccess) {
            if (!isSuccess) {
                dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                    sender.on = !sender.on;
                });
            } else {
                if (needShowFail) {
                    self.openFail = self.model.onceCoinNum > self.model.totalCoinNum;
                } else {
                    self.openFail = NO;
                }
            }
        }];
    } else {
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            sender.on = NO;
        });
        if (self.redPackView) {
            return;
        }
        //直接弹窗
        QX9_GCFamilySettingRedPackView_MY7 *settingView = [QX9_GCFamilySettingRedPackView_MY7 showWithNum:self.model.onceCoinNum/100 attach:self.model.attach totalNum:self.model.totalCoinNum / 100];
        @weakify(settingView);
        @weakify(self);
        settingView.didEditHandler = ^(NSString * _Nonnull numberStr, NSString * _Nonnull attach) {
            @strongify(self);
            @strongify(settingView);
            self.reqUpdateModel.onceCoinNum = numberStr.integerValue * 100;
            self.reqUpdateModel.attach = attach;
            self.reqUpdateModel.status = GCFamilyJoinRewardStatusOpen;
            [self updateRedPackSetting:^(BOOL isSuccess) {
                if (isSuccess) {
                    [settingView hide];
                    MWToast.show(@"保存设置成功");
                    self.openFail = self.model.onceCoinNum > self.model.totalCoinNum;
                }
            }];
        };
        self.redPackView = settingView;
    }
}

- (void)settingAction {
    QX9_GCFamilySettingRedPackView_MY7 *settingView = [QX9_GCFamilySettingRedPackView_MY7 showWithNum:self.model.onceCoinNum/100 attach:self.model.attach totalNum:self.model.totalCoinNum/100];
    @weakify(self);
    @weakify(settingView);
    settingView.didEditHandler = ^(NSString * _Nonnull numberStr, NSString * _Nonnull attach) {
        @strongify(self);
        @strongify(settingView);
        self.reqUpdateModel.onceCoinNum = numberStr.integerValue * 100;
        self.reqUpdateModel.attach = attach;
        self.reqUpdateModel.status = self.model.status;
        if (self.model.status == GCFamilyJoinRewardStatusOpen && numberStr.integerValue * 100 > self.model.totalCoinNum) {
            [MWAlerter alertTitle:@"提示" msg:@"保存后，当前可领红包人数会小于1人，因此红包将会被置为不启用，是否确定？" leftTitle:@"取消" leftAction:nil rightTitle:@"确认保存" rightAction:^(MWAlerter *alerter) {
                [self updateRedPackSetting:^(BOOL isSuccess) {
                    if (isSuccess) {
                        [settingView hide];
                        MWToast.show(@"保存设置成功");
                        self.openFail = NO;
                    }
                }];
            } hideWhenTouchOutside:NO];
            return;
        }
        @weakify(self);
        [self updateRedPackSetting:^(BOOL isSuccess) {
            @strongify(self);
            if (isSuccess) {
                [settingView hide];
                MWToast.show(@"保存设置成功");
                self.openFail = NO;
            }
        }];
    };
    self.redPackView = settingView;
}

#pragma mark - MWPageStateDelegate
- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self getNetData];
            break;
            
        default:
            break;
    }
}

#pragma mark - Getter

- (UIScrollView *)contentView {
    if (!_contentView) {
        _contentView = [[UIScrollView alloc] init];
        _contentView.showsVerticalScrollIndicator = NO;
        _contentView.showsHorizontalScrollIndicator = NO;
        _contentView.contentSize = CGSizeMake(Screen_W-32, Screen_H-NaviBar_H-SafeArea_H);
        _contentView.backgroundColor = UIColor.clearColor;
    }
    return _contentView;
}

- (UIImageView *)explainView {
    if (!_explainView) {
        _explainView = [[UIImageView alloc] init];
        _explainView.image = [GCIMModuleService imageNamed:@"im_family_join_redpack_header"];
        _explainView.contentMode = UIViewContentModeScaleToFill;
        _explainView.userInteractionEnabled = YES;
        UILabel *label = [[UILabel alloc] init];
        label.textColor = [UIColor colorWithHexString:@"#BE39A1"];
        label.text = @"如何玩转家族红包？";
        label.font = GCFont_Semibold(16);
        [_explainView addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(10);
            make.height.mas_equalTo(22);
        }];
        UIImageView *icon = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"im_family_join_redpack_red"]];
        [_explainView addSubview:icon];
        [icon mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.centerY.equalTo(label.mas_centerY);
            make.left.equalTo(label.mas_right);
        }];
        [_explainView addSubview:self.explainTextView];
        [self.explainTextView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(12);
            make.top.mas_equalTo(40);
            make.right.mas_equalTo(-14);
            make.bottom.mas_equalTo(-20);
        }];
    }
    return _explainView;
}

- (UIView *)settingView {
    if (!_settingView) {
        _settingView = [[UIView alloc] init];
        _settingView.backgroundColor = UIColor.whiteColor;
        _settingView.layer.masksToBounds = YES;
        _settingView.layer.cornerRadius = 8.f;
        UILabel *label = [[UILabel alloc] init];
        label.textColor = GCColor_Text1;
        label.text = @"启用加入家族红包";
        label.font = GCFont_Regular(14);
        [_settingView addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(14.5);
            make.height.mas_equalTo(22);
        }];
        [_settingView addSubview:self.cSwitch];
        [self.cSwitch mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(51, 31));
            make.top.mas_equalTo(10);
            make.right.mas_equalTo(-16);
        }];
        [_settingView addSubview:self.openFailLabel];
        [self.openFailLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(18);
            make.top.mas_equalTo(41);
            make.left.mas_equalTo(16);
        }];
        [_settingView addSubview:self.perRedPackView];
        [self.perRedPackView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(57);
            make.height.mas_equalTo(26);
            make.width.mas_greaterThanOrEqualTo(131);
        }];
        [_settingView addSubview:self.attachView];
        [self.attachView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.equalTo(self.perRedPackView.mas_bottom).offset(10);
            make.height.mas_equalTo(26);
            make.width.mas_greaterThanOrEqualTo(51);
            make.right.mas_lessThanOrEqualTo(-15);
        }];
        UIView *line = [[UIView alloc] init];
        line.backgroundColor = GCColor_Line;
        self.lineView = line;
        [_settingView addSubview:line];
        [line mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.perRedPackView.mas_bottom).offset(54);
            make.left.right.mas_equalTo(0);
            make.height.mas_equalTo(0.5);
        }];
        UIView *bottomView = [[UIView alloc] init];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(settingAction)];
        [bottomView addGestureRecognizer:tapGesture];
        [_settingView addSubview:bottomView];
        [bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(line.mas_bottom);
            make.left.right.mas_equalTo(0);
            make.height.mas_equalTo(44);
        }];
        UILabel *label2 = [[UILabel alloc] init];
        label2.textColor = GCColor_Text1;
        label2.text = @"设置家族红包";
        label2.font = GCFont_Regular(14);
        [bottomView addSubview:label2];
        [label2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
        }];
        UIImageView *indicator = [[UIImageView alloc] initWithImage:[GCIMModuleService imageNamed:@"setting_icon_next_gray"]];
        [bottomView addSubview:indicator];
        [indicator mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.right.mas_equalTo(-16);
            make.centerY.mas_equalTo(0);
        }];

    }
    return _settingView;
}

- (UIView *)addCoinView {
    if (!_addCoinView) {
        _addCoinView = [[UIView alloc] init];
        _addCoinView.backgroundColor = UIColor.whiteColor;
        _addCoinView.layer.masksToBounds = YES;
        _addCoinView.layer.cornerRadius = 8.f;
        UILabel *label = [[UILabel alloc] init];
        label.textColor = GCColor_Text1;
        label.text = @"当前红包池（金币）";
        label.font = GCFont_Regular(14);
        [_addCoinView addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(10);
            make.height.mas_equalTo(22);
        }];
        UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
        [btn setTitle:@"塞钱进红包" forState:UIControlStateNormal];
        btn.backgroundColor = GCColor_Red;
        [btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        btn.layer.masksToBounds = YES;
        btn.layer.cornerRadius = 8.f;
        btn.titleLabel.font = GCFont_Regular(14);
        [btn addTarget:self action:@selector(addCoinAction) forControlEvents:UIControlEventTouchUpInside];
        [_addCoinView addSubview:btn];
        [btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(99, 34));
            make.bottom.mas_equalTo(-13);
            make.right.mas_equalTo(-16);
        }];
        [_addCoinView addSubview:self.totalCoinLabel];
        [self.totalCoinLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.bottom.mas_equalTo(-10);
            make.height.mas_equalTo(40);
            make.right.mas_lessThanOrEqualTo(-120);
        }];
        
    }
    return _addCoinView;
}

- (UILabel *)totalCoinLabel {
    if (!_totalCoinLabel) {
        _totalCoinLabel = [[UILabel alloc] init];
        _totalCoinLabel.font = GCFont_GilroyBold(40);
        _totalCoinLabel.textColor = GCColor_Red;
        _totalCoinLabel.textAlignment = NSTextAlignmentLeft;
        _totalCoinLabel.text = @"0";
    }
    return _totalCoinLabel;
}

- (UITextView *)explainTextView {
    if (!_explainTextView) {
        _explainTextView = [[UITextView alloc] init];
        _explainTextView.showsVerticalScrollIndicator = YES;
        _explainTextView.font = GCFont_Regular(13);
        _explainTextView.textColor = [UIColor colorWithHexString:@"#BE39A1"];
        _explainTextView.textContainerInset = UIEdgeInsetsMake(0, 0, 0, 0);
        _explainTextView.backgroundColor = UIColor.clearColor;
        _explainTextView.editable = NO;
        _explainTextView.text = @"家族红包是吸引游客加入家族的全新玩法，带有“加入领红包”标识的家族会在家族列表页突出显示，同时系统也会以弹窗的形式给游客发送红包，引导对方加入您的家族，比其它家族抢先一步吸引新成员！\n启用“加入家族红包”功能，需要自行往红包池内注入金币（红包池内金币一旦注入不支持退还），并设置单个家族红包奖励金额，当用户领取红包奖励即自动提交加入申请，家族管理员有权接受或拒绝，若拒绝则不扣除红包池金币。";
    }
    return _explainTextView;
}

- (UISwitch *)cSwitch {
    if (!_cSwitch) {
        _cSwitch = [[UISwitch alloc] initWithFrame:CGRectZero];
        _cSwitch.tintColor = [UIColor colorWithHexString:@"#787880" alpha:0.16];
        _cSwitch.onTintColor = [UIColor colorWithHexString:@"#F53A67"];
        [_cSwitch addTarget:self action:@selector(stateChange:) forControlEvents:UIControlEventValueChanged];
        [self.contentView addSubview:_cSwitch];
    }
    return _cSwitch;
}

- (UIView *)perRedPackView {
    if (!_perRedPackView) {
        _perRedPackView = [[UIView alloc] init];
        _perRedPackView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _perRedPackView.layer.masksToBounds = YES;
        _perRedPackView.layer.cornerRadius = 13.f;
        UILabel *label = [[UILabel alloc] init];
        label.textColor = GCColor_Text3;
        label.text = @"成功加入后单个红包金币";
        label.font = GCFont_Regular(11);
        [_perRedPackView addSubview:label];
        [label mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(10);
            make.centerY.mas_equalTo(0);
        }];
        [_perRedPackView addSubview:self.perRedPackCountLabel];
        [self.perRedPackCountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-10);
            make.left.equalTo(label.mas_right).offset(2);
            make.centerY.mas_equalTo(0);
        }];
    }
    return _perRedPackView;
}

- (UILabel *)perRedPackCountLabel {
    if (!_perRedPackCountLabel) {
        _perRedPackCountLabel = [[UILabel alloc] init];
        _perRedPackCountLabel.font = GCFont_GilroyBold(14);
        _perRedPackCountLabel.textColor = GCColor_Red;
        _perRedPackCountLabel.textAlignment = NSTextAlignmentRight;
    }
    return _perRedPackCountLabel;
}

- (UIView *)attachView {
    if (!_attachView) {
        _attachView = [[UIView alloc] init];
        _attachView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _attachView.layer.masksToBounds = YES;
        _attachView.layer.cornerRadius = 13.f;
        [_attachView addSubview:self.attachLabel];
        [self.attachLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(10);
            make.right.mas_equalTo(-10);
            make.centerY.mas_equalTo(0);
        }];
    }
    return _attachView;
}

- (UILabel *)attachLabel {
    if (!_attachLabel) {
        _attachLabel = [[UILabel alloc] init];
        _attachLabel.font = GCFont_Regular(11);
        _attachLabel.textColor = GCColor_Text3;
        _attachLabel.textAlignment = NSTextAlignmentLeft;
        _attachLabel.text = @"附言：进群每天都发红包啊";
    }
    return _attachLabel;
}

- (UILabel *)openFailLabel {
    if (!_openFailLabel) {
        _openFailLabel = [[UILabel alloc] init];
        _openFailLabel.font = GCFont_Regular(11);
        _openFailLabel.textColor = GCColor_Red;
        _openFailLabel.textAlignment = NSTextAlignmentLeft;
        _openFailLabel.text = @"开启失败：红包池内不足1人领取";
        _openFailLabel.hidden = YES;
    }
    return _openFailLabel;
}

- (GCReqUpdateFamilyJoinRedPackModel *)reqUpdateModel {
    if (!_reqUpdateModel) {
        _reqUpdateModel = [[GCReqUpdateFamilyJoinRedPackModel alloc] init];
        _reqUpdateModel.familyId = self.familyDetail.info.familyId;
    }
    return _reqUpdateModel;
}

@end
