//
//  GCWithdrawMethodViewController.m
//  GCMine
//
//  Created by Apple on 2025/3/13.
//

// GCWithdrawMethodViewController.h
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
// GCWithdrawMethodViewController.m
#import "TCYGCWithdrawMethodViewController.h"
#import <GCPublic/GCWallet.h>
// GCWithdrawMethodViewController.m
#import "TCYGCWithdrawMethodViewController.h"
#import "QX9_GCWithdrawListModel_MY7.h"
// GCWithdrawMethodViewController.h
#import <MWThirdShare/MWShareService.h>
#import <WebKit/WKWebView.h>

@interface GCBindModel : NSObject
//            bind = 0;
//            "id_card" = 431024198706182415;
//            merchant = UseYunZhangHu;
//            name = "\U5218\U6210\U98de";
//            "sign_status" = 0;
@property (nonatomic, assign) NSInteger bind;
//@property (nonatomic, assign) NSInteger id_card;
//@property (nonatomic, assign) NSInteger merchant;
@property (nonatomic, assign) NSInteger sign_status;
//@property (nonatomic, copy) NSString *name;
@property (nonatomic, copy) NSString *wx_name;
//@property (nonatomic, copy) NSString *wx_icon;
@property (nonatomic, strong) NSMutableArray<GCBindModel *> *info;

//arr数组的item
//AlipayAccount string `json:"alipay_account"`  支付宝下面才有
//CardNo        string `json:"card_no"` // 银行卡下面才有
//IdCard        string `json:"id_card"`     // 身份证
//RealName      string `json:"real_name"`   // 姓名
//Tips    string    `json:"tips"` // tips描述
//NeedTip       bool   `json:"need_tip"`    // 需要温馨提示
@property (nonatomic, copy) NSString *alipay_account;
@property (nonatomic, copy) NSString *card_no;
@property (nonatomic, copy) NSString *id_card;
@property (nonatomic, copy) NSString *real_name;
@property (nonatomic, copy) NSString *tips;
@property (nonatomic, assign) BOOL need_tip;

@end
@implementation GCBindModel
+ (NSDictionary *)modelContainerPropertyGenericClass {
    // value should be Class or Class name.
    return @{@"info" : [GCBindModel class],
    };
}
@end

// 支付方式按钮类
@interface GCPaymentButton : UIButton

@property (nonatomic, strong) UIImageView *iconImageView;
@property (nonatomic, strong) UILabel *tttlabel;
@property (nonatomic, strong) UIView *containerView;

@end

@implementation GCPaymentButton

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor whiteColor];
        self.layer.cornerRadius = 8;
        self.layer.masksToBounds = YES;
        self.layer.borderWidth = 0.5;
        self.layer.borderColor = [UIColor colorWithRed:0.9 green:0.9 blue:0.9 alpha:1.0].CGColor;

        // 容器视图
        self.containerView = [[UIView alloc] init];
        [self addSubview:self.containerView];

        // 图标
        self.iconImageView = [[UIImageView alloc] init];
        self.iconImageView.contentMode = UIViewContentModeScaleAspectFit;
        [self.containerView addSubview:self.iconImageView];

        // 标题
        self.tttlabel = [[UILabel alloc] init];
        self.tttlabel.font = [UIFont systemFontOfSize:14];
        self.tttlabel.textColor = [UIColor blackColor];
        [self.containerView addSubview:self.tttlabel];

        [self setupConstraints];
    }
    return self;
}

- (void)setupConstraints {
    [self.containerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self);
        make.width.lessThanOrEqualTo(self);
    }];

    [self.iconImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.containerView);
        make.centerY.equalTo(self.containerView);
        make.width.height.mas_equalTo(24);
    }];

    [self.tttlabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconImageView.mas_right).offset(8);
        make.centerY.equalTo(self.containerView);
        make.right.equalTo(self.containerView);
    }];
}

- (void)setSelected:(BOOL)selected {
    [super setSelected:selected];
    
    if (selected) {
        self.layer.borderWidth = 1;
        self.layer.borderColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0].CGColor;
        self.backgroundColor = [UIColor colorWithRed:1.0 green:0.95 blue:0.95 alpha:1.0];
    } else {
        self.layer.borderWidth = 0;
        self.backgroundColor = [UIColor whiteColor];
    }
}

@end

@interface GCWithdrawMethodViewController()

@end

// GCWithdrawMethodViewController.m
@interface GCWithdrawMethodViewController () <UITextFieldDelegate, UITableViewDelegate, UITableViewDataSource, UIGestureRecognizerDelegate>

@property (nonatomic, strong) UIImageView *headerView;        // 顶部红色卡片视图
@property (nonatomic, strong) UILabel *tttlabel;       // "普通收益提现"
@property (nonatomic, strong) UILabel *amountLabel;      // 金额数字
@property (nonatomic, strong) UILabel *unitLabel;        // "服一积分"

@property (nonatomic, strong) UIView *pointInfoView;     // 积分信息视图
@property (nonatomic, strong) UIImageView *pointIcon;    // 积分图标
@property (nonatomic, strong) UILabel *pointAmountLabel; // "1元（秒到账）"
@property (nonatomic, strong) UILabel *pointDescLabel;   // "花费积分：10积分"

@property (nonatomic, strong) UILabel *methodTitleLabel; // "提现方式："
@property (nonatomic, strong) UIView *methodsContainer;  // 支付方式容器视图
@property (nonatomic, strong) NSArray<GCPaymentButton *> *paymentButtons;
@property (nonatomic, assign) NSInteger selectedPaymentIndex;

@property (nonatomic, strong) UITextField *nameField;    // 名字
@property (nonatomic, strong) UITextField *idCardField;  // 身份证

//@property (nonatomic, strong) UIImageView *avatarImageView;  // 头像
@property (nonatomic, strong) UILabel *nameLabel;           // 姓名标签
@property (nonatomic, strong) UILabel *idCardLabel;         // 身份证号标签
@property (nonatomic, strong) UILabel *idCardTips;         // *默认填充实名账号信息，如需修改请填写，请账号本人保管自己的账号安全，不要共享账号密码，如果造成损失是本人承担

@property (nonatomic, strong) UIView *paymentMethodsView;    // 提现方式背景视图
@property (nonatomic, strong) UIView *countInfoView;         // 提现账号填写：
@property (nonatomic, strong) UIView *userInfoView;         // 用户信息背景视图

@property (nonatomic, strong) UILabel *acountLabelTip;    // 提现账号填写：
@property (nonatomic, strong) UILabel *acountLabel;    // xx账号
@property (nonatomic, strong) UITextField *acountField;  // 提现账号填写：
@property (nonatomic, strong) UILabel *acountLabelRemarks;    // 温馨提示：再次点触已授权微信/支付宝/银行卡账号，可编辑换绑

@property (nonatomic, assign) CGFloat originalContentHeight; // 记录原始内容高度
@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIView *contentView;

@property (nonatomic, strong) GCBindModel *vxmodel;
@property (nonatomic, strong) GCBindModel *zfbmodel;
@property (nonatomic, strong) GCBindModel *bankmodel;
@property (nonatomic, assign) BOOL wx;
@property (nonatomic, assign) BOOL ali;
@property (nonatomic, assign) BOOL card;

@property (nonatomic, assign) NSInteger selectTag; // 记录原始内容高度

@property (nonatomic, strong) UILabel *infoVerifiLabel;      // 手机号标签
//@property (nonatomic, strong) UITextField *phoneField;  // 手机号输入框

@property (nonatomic, strong) UIButton *withdrawButton;  // 提现按钮
@property (nonatomic, strong) UIButton *bindButton;  // 绑定按钮

// 下拉列表相关属性
@property (nonatomic, strong) UIButton *dropdownButton;  // 下拉按钮
@property (nonatomic, strong) UIView *dropdownContainer; // 下拉容器
@property (nonatomic, strong) UITableView *dropdownTableView; // 下拉列表
@property (nonatomic, strong) NSArray<GCBindModel *> *currentUserList; // 当前用户列表
@property (nonatomic, assign) BOOL isDropdownOpen; // 下拉列表是否打开
@property (nonatomic, copy) NSString *url2;

@end

@implementation GCWithdrawMethodViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.title = @"提现支付";
    [self initNavigationItemWithTitle:@"提现支付" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.view.backgroundColor = [UIColor colorWithRed:0.96 green:0.96 blue:0.96 alpha:1.0];
    
    // 只创建顶部固定的UI
    [self setupHeaderUI];
    
    // 获取支付方式数据后再创建其他UI
    [self getMethodData];
    
    // 添加键盘通知监听
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillShow:)
                                                 name:UIKeyboardWillShowNotification
                                               object:nil];
    
    [[NSNotificationCenter defaultCenter] addObserver:self
                                             selector:@selector(keyboardWillHide:)
                                                 name:UIKeyboardWillHideNotification
                                               object:nil];
    
    // 添加点击手势
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(handleTapGesture:)];
    tapGesture.delegate = self; // 设置代理
    [self.view addGestureRecognizer:tapGesture];
}

// 创建顶部固定UI
- (void)setupHeaderUI {
    // 创建 scrollView
    self.scrollView = [[UIScrollView alloc] init];
    [self.view addSubview:self.scrollView];
    
    // 创建内容视图
    self.contentView = [[UIView alloc] init];
    [self.scrollView addSubview:self.contentView];
    
    // 设置 scrollView 约束
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.bottom.equalTo(self.view);
    }];
    
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.scrollView);
        make.width.equalTo(self.scrollView);
    }];
    
    // 创建顶部红色卡片
    [self setupHeaderView];
    
    // 创建积分信息视图
    [self setupPointInfoView];
}

// 修改 getMethodData 方法
- (void)getMethodData {
    WeakSelf(self);
    NSDictionary * param = @{
        @"id" : @(self.model.productId),
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.wx = [response.data[@"wx"] boolValue];
            self.ali = [response.data[@"ali"] boolValue];
            self.card = [response.data[@"card"] boolValue];
            
            // 获取到数据后再创建支付方式相关UI
            [self setupPaymentUI];
            
            if (self.wx == 1) {
                self.selectTag = 0;
                [self setupData:5];
            }else{
                if (self.ali == 1) {
                    self.selectTag = 1;
                    [self setupData:4];
                }else{
                    self.selectTag = 2;
                    [self setupData:3];
                }
            }
            // 设置初始数据
//            [self setupData:5];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_productWay)] SOCKET];
}

// 创建支付方式相关UI
- (void)setupPaymentUI {
    // 创建提现方式背景视图
    self.paymentMethodsView = [[UIView alloc] init];
    self.paymentMethodsView.backgroundColor = [UIColor whiteColor];
    self.paymentMethodsView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.paymentMethodsView];
    
    // 创建提现方式标题
    self.methodTitleLabel = [[UILabel alloc] init];
    self.methodTitleLabel.text = @"提现方式：";
    self.methodTitleLabel.font = [UIFont systemFontOfSize:14];
    [self.paymentMethodsView addSubview:self.methodTitleLabel];
    
    // 创建支付方式容器
    self.methodsContainer = [[UIView alloc] init];
    [self.paymentMethodsView addSubview:self.methodsContainer];
    
    // 根据接口返回数据创建支付按钮
    NSMutableArray<GCPaymentButton *> *buttons = [NSMutableArray array];
    CGFloat buttonWidth = (Screen_W - 32 - 32 - 20) / 3.0; // 总宽度减去左右间距和按钮间距
    CGFloat spacing = 10;
    CGFloat currentX = 0;
    
    if (self.wx) {
        GCPaymentButton *wechatButton = [self createPaymentButtonWithTitle:@"微信" image:@"icon_wechat" tag:0];
        wechatButton.frame = CGRectMake(currentX, 0, buttonWidth, 44);
        [self.methodsContainer addSubview:wechatButton];
        [buttons addObject:wechatButton];
        currentX += buttonWidth + spacing;
    }
    
    if (self.ali) {
        GCPaymentButton *alipayButton = [self createPaymentButtonWithTitle:@"支付宝" image:@"icon_alipay" tag:1];
        alipayButton.frame = CGRectMake(currentX, 0, buttonWidth, 44);
        [self.methodsContainer addSubview:alipayButton];
        [buttons addObject:alipayButton];
        currentX += buttonWidth + spacing;
    }
    
    if (self.card) {
        GCPaymentButton *bankButton = [self createPaymentButtonWithTitle:@"银行卡" image:@"icon_bank" tag:2];
        bankButton.frame = CGRectMake(currentX, 0, buttonWidth, 44);
        [self.methodsContainer addSubview:bankButton];
        [buttons addObject:bankButton];
    }
    
    self.paymentButtons = buttons;
    
    // 创建用户信息视图和其他UI
    [self setupCountInfoView];
    [self setupUserInfoView];
    [self setupWithdrawButton];
    
    // 设置约束
    [self setupPaymentConstraints];
    
    // 默认选中第一个可用的支付方式
    if (buttons.count > 0) {
        [self selectPaymentMethodTag:buttons.firstObject.tag];
    }
}

- (void)makeData {
    if (self.selectTag == 0) {
        
        if (self.vxmodel.info.count > 0) {
            self.nameField.text = self.vxmodel.info[0].real_name;
            self.idCardField.text = self.vxmodel.info[0].id_card;
            
            self.acountField.enabled = NO;
            if (self.vxmodel.wx_name.length >0) {
                self.acountField.text = self.vxmodel.wx_name;
            }else{
                self.acountLabel.text = @"微信账号:";
                self.acountField.text = @"默认授权当前登录微信，不可进行填写";
            }
        
        }
    }
    if (self.selectTag == 1) {
        
        if (self.zfbmodel.info.count > 0) {
            self.nameField.text = self.zfbmodel.info[0].real_name;
            self.acountField.text = self.zfbmodel.info[0].alipay_account;
            self.idCardField.text = self.zfbmodel.info[0].id_card;
        }
        
        self.acountField.enabled = YES;
    }
    if (self.selectTag == 2) {
        
        if (self.bankmodel.info.count > 0) {
            self.nameField.text = self.bankmodel.info[0].real_name;
            self.acountField.text = self.bankmodel.info[0].card_no;
            self.idCardField.text = self.bankmodel.info[0].id_card;
        }
        
        
        self.acountField.enabled = YES;
    }
    
    // 更新下拉列表数据源
    [self updateCurrentUserList];
    
    // 如果下拉列表是打开状态，刷新数据
    if (self.isDropdownOpen) {
        [self.dropdownTableView reloadData];
    }
}

- (void)setupData:(int)way {
    WeakSelf(self);
    NSDictionary * param = @{
        @"id" : @(self.model.productId),
        @"way" : @(way),
        @"edit_mode" : @(YES)
    };
    [[[[[self.api makeDataClass:GCBindModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            
            if (way == 5) {
                self.vxmodel = (GCBindModel *)response.data;
            }else if (way == 4) {
                self.zfbmodel = (GCBindModel *)response.data;
            }else if (way == 3) {
                self.bankmodel = (GCBindModel *)response.data;
            }
            
            [self makeData];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_productWayInfo)] SOCKET];
}

- (void)setupHeaderView {
    self.headerView = [[UIImageView alloc] init];
    self.headerView.image = [GCMineModuleService imageNamed:@"incomeHeaderBg"];
    self.headerView.contentMode = UIViewContentModeScaleAspectFill;
    //    self.headerView.backgroundColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0];
    //
    [self.contentView addSubview:self.headerView];
    
    // 创建标题标签
    self.tttlabel = [[UILabel alloc] init];
    if (self.model.tixiantype == 0) {
        self.tttlabel.text = @"普通收益提现";
    }else{
        self.tttlabel.text = @"推广收益提现";
    }
    self.tttlabel.font = [UIFont systemFontOfSize:14];
    self.tttlabel.textColor = [UIColor whiteColor];
    [self.headerView addSubview:self.tttlabel];
    
    // 创建金额标签
    self.amountLabel = [[UILabel alloc] init];
    if (self.model.tixiantype == 0) {
        self.amountLabel.text = [NSString stringWithFormat:@"%@", self.model.model.point];
    }else{
        self.amountLabel.text = [NSString stringWithFormat:@"%@", self.model.model.share];
    }
    self.amountLabel.font = [UIFont boldSystemFontOfSize:24];
    self.amountLabel.textColor = [UIColor whiteColor];
    [self.headerView addSubview:self.amountLabel];
    
    // 创建单位标签
    self.unitLabel = [[UILabel alloc] init];
    self.unitLabel.text = [NSString stringWithFormat:@"%@积分", self.model.model.servName];
    self.unitLabel.font = [UIFont systemFontOfSize:12];
    self.unitLabel.textColor = [UIColor whiteColor];
    [self.headerView addSubview:self.unitLabel];
    
    // 设置约束
    [self setupHeaderConstraints];
}

- (void)setupPointInfoView {
    self.pointInfoView = [[UIView alloc] init];
    self.pointInfoView.backgroundColor = [UIColor whiteColor];
    //    self.pointInfoView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.pointInfoView];
    
    // 创建积分图标
    self.pointIcon = [[UIImageView alloc] init];
    //    self.pointIcon.image = [GCModuleService imageNamed:@"icon_point"];
    [self.pointIcon sd_setImageWithURL:[NSURL URLWithString:self.model.icon]];
    [self.pointInfoView addSubview:self.pointIcon];
    
    // 创建积分金额标签
    self.pointAmountLabel = [[UILabel alloc] init];
    self.pointAmountLabel.text = self.model.tip;
    self.pointAmountLabel.font = [UIFont systemFontOfSize:14];
    self.pointAmountLabel.textColor = [UIColor blackColor];
    [self.pointInfoView addSubview:self.pointAmountLabel];
    
    // 创建积分说明标签
    self.pointDescLabel = [[UILabel alloc] init];
    if (self.model.tixiantype == 0) {
        self.pointDescLabel.text = [NSString stringWithFormat:@"花费积分：%d积分", self.model.point];
    }else{
        self.pointDescLabel.text = [NSString stringWithFormat:@"花费积分：%d积分", self.model.point];
    }
    self.pointDescLabel.font = [UIFont systemFontOfSize:12];
    self.pointDescLabel.textColor = [UIColor lightGrayColor];
    [self.pointInfoView addSubview:self.pointDescLabel];
    
    // 设置约束
    [self setupPointInfoConstraints];
}

- (void)setupCountInfoView {
    self.countInfoView = [[UIView alloc] init];
    self.countInfoView.backgroundColor = [UIColor whiteColor];
    self.countInfoView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.countInfoView];
    
    // 创建所有输入框和标签
    [self setupCountInputFields];
}

- (void)setupCountInputFields {
    // 创建姓名标签和输入框
    self.acountLabelTip = [[UILabel alloc] init];
    self.acountLabelTip.text = @"提现账号填写：";
    self.acountLabelTip.font = [UIFont boldSystemFontOfSize:13];
    self.acountLabelTip.textColor = [UIColor blackColor];
    [self.countInfoView addSubview:self.acountLabelTip];
    
    self.acountLabelRemarks = [[UILabel alloc] init];
    self.acountLabelRemarks.text = @"温馨提示：点触已授权提现账号，可以编辑更换绑定";
    self.acountLabelRemarks.font = [UIFont boldSystemFontOfSize:12];
    self.acountLabelRemarks.textColor = GCColorFromString(@"#BFBFBF");
    [self.countInfoView addSubview:self.acountLabelRemarks];
    
    // 创建手机号标签和输入框
    self.acountLabel = [[UILabel alloc] init];
    self.acountLabel.text = @"XXX账户:";
    self.acountLabel.font = [UIFont systemFontOfSize:13];
    self.acountLabel.textColor = [UIColor blackColor];
    [self.countInfoView addSubview:self.acountLabel];
    
    self.acountField = [self createTextField:nil];
    [self.countInfoView addSubview:self.acountField];
}

- (void)setupUserInfoView {
    self.userInfoView = [[UIView alloc] init];
    self.userInfoView.backgroundColor = [UIColor whiteColor];
    self.userInfoView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.userInfoView];
    
    // 创建所有输入框和标签
    [self setupAllInputFields];
}

- (void)setupWithdrawButton {
    self.withdrawButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [self.withdrawButton setTitle:@"提现" forState:UIControlStateNormal];
    [self.withdrawButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.withdrawButton.titleLabel.font = [UIFont systemFontOfSize:16];
    self.withdrawButton.backgroundColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0];
    self.withdrawButton.layer.cornerRadius = 25;
    [self.withdrawButton addTarget:self action:@selector(withdrawButtonClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.contentView addSubview:self.withdrawButton];
}

- (void)setupAllInputFields {
    // 创建头像
//    self.avatarImageView = [[UIImageView alloc] init];
//    self.avatarImageView.layer.cornerRadius = 20;
//    self.avatarImageView.layer.masksToBounds = YES;
//    self.avatarImageView.image = PlaceholderImage_Failed;
//    [self.userInfoView addSubview:self.avatarImageView];
    
    // 创建姓名标签和输入框
    self.nameLabel = [[UILabel alloc] init];
    self.nameLabel.text = @"姓名：";
    self.nameLabel.font = [UIFont systemFontOfSize:13];
    self.nameLabel.textColor = [UIColor blackColor];
    [self.userInfoView addSubview:self.nameLabel];
    
    self.nameField = [self createTextField:nil];
    [self.userInfoView addSubview:self.nameField];
    
    // 创建下拉按钮
    [self setupDropdownButton];
    
    // 创建手机号标签和输入框
    self.infoVerifiLabel = [[UILabel alloc] init];
    self.infoVerifiLabel.text = @"提款人身份信息确认:";
    self.infoVerifiLabel.font = [UIFont boldSystemFontOfSize:13];
    self.infoVerifiLabel.textColor = [UIColor blackColor];
    [self.userInfoView addSubview:self.infoVerifiLabel];
    
//    self.phoneField = [self createTextField:nil];
//    self.phoneField.placeholder = @"请输入手机号";
//    [self.userInfoView addSubview:self.phoneField];
    
    // 创建身份证号标签和输入框
    self.idCardLabel = [[UILabel alloc] init];
    self.idCardLabel.text = @"身份证号：";
    self.idCardLabel.font = [UIFont systemFontOfSize:13];
    self.idCardLabel.textColor = [UIColor blackColor];
    [self.userInfoView addSubview:self.idCardLabel];
    
    self.idCardTips = [[UILabel alloc] init];
    self.idCardTips.text = @"*默认填充实名账号信息，如需修改请填写，请账号本人保管自己的账号安全，不要共享账号密码，如果造成损失是本人承担";
    self.idCardTips.font = [UIFont systemFontOfSize:11];
    self.idCardTips.numberOfLines = 0;
    self.idCardTips.textColor = GCColorFromString(@"#FF4766");
    [self.userInfoView addSubview:self.idCardTips];
    
    self.idCardField = [self createTextField:nil];
//    self.idCardField.enabled = NO;
    [self.userInfoView addSubview:self.idCardField];
    
    // 创建绑定按钮
    self.bindButton = [UIButton buttonWithType:UIButtonTypeSystem];
//    [self.bindButton setTitle:@"绑定" forState:UIControlStateNormal];
    [self.bindButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    self.bindButton.titleLabel.font = [UIFont systemFontOfSize:14];
    self.bindButton.backgroundColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0];
    self.bindButton.layer.cornerRadius = 4;
    self.bindButton.backgroundColor = [UIColor clearColor];
    [self.bindButton addTarget:self action:@selector(bindButtonClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.countInfoView addSubview:self.bindButton];
    
    // 默认隐藏绑定按钮
//    self.bindButton.hidden = YES;
}

- (UITextField *)createTextField:(NSString *)placeholder {
    UITextField *textField = [[UITextField alloc] init];
    textField.backgroundColor = [UIColor whiteColor];
    textField.layer.cornerRadius = 8;
    textField.font = [UIFont systemFontOfSize:13];
    textField.textColor = [UIColor blackColor];
    textField.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 8, 0)];
    textField.leftViewMode = UITextFieldViewModeAlways;
    textField.delegate = self;
    return textField;
}

// 创建下拉按钮和列表
- (void)setupDropdownButton {
    // 创建下拉按钮
    self.dropdownButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.dropdownButton setImage:[UIImage systemImageNamed:@"chevron.down"] forState:UIControlStateNormal];
    [self.dropdownButton setTintColor:[UIColor lightGrayColor]];
    [self.dropdownButton addTarget:self action:@selector(dropdownButtonClicked) forControlEvents:UIControlEventTouchUpInside];
    [self.userInfoView addSubview:self.dropdownButton];
    
    // 创建下拉容器
    self.dropdownContainer = [[UIView alloc] init];
    self.dropdownContainer.backgroundColor = [UIColor whiteColor];
    self.dropdownContainer.layer.cornerRadius = 8;
    self.dropdownContainer.layer.borderWidth = 1;
    self.dropdownContainer.layer.borderColor = [UIColor lightGrayColor].CGColor;
    self.dropdownContainer.layer.shadowColor = [UIColor blackColor].CGColor;
    self.dropdownContainer.layer.shadowOffset = CGSizeMake(0, 2);
    self.dropdownContainer.layer.shadowOpacity = 0.1;
    self.dropdownContainer.layer.shadowRadius = 4;
    self.dropdownContainer.hidden = YES;
    [self.view addSubview:self.dropdownContainer];
    
    // 确保下拉容器显示在最顶层
    [self.view bringSubviewToFront:self.dropdownContainer];
    
    // 创建下拉列表
    self.dropdownTableView = [[UITableView alloc] init];
    self.dropdownTableView.delegate = self;
    self.dropdownTableView.dataSource = self;
    self.dropdownTableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
    self.dropdownTableView.backgroundColor = [UIColor clearColor];
    self.dropdownTableView.userInteractionEnabled = YES; // 确保用户交互启用
    self.dropdownTableView.scrollEnabled = YES; // 确保滚动启用
    [self.dropdownContainer addSubview:self.dropdownTableView];
    
    // 注册cell
    [self.dropdownTableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"DropdownCell"];
    
    // 初始化状态
    self.isDropdownOpen = NO;
}

- (void)setupConstraints {
    // 设置 scrollView 约束
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view.mas_safeAreaLayoutGuideTop);
        make.left.right.bottom.equalTo(self.view);
    }];
    
    // 设置 contentView 约束
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.scrollView);
        make.width.equalTo(self.scrollView);
    }];
    
    // 设置其他视图约束
    [self setupHeaderConstraints];        // 设置顶部卡片约束
    [self setupPointInfoConstraints];     // 设置积分信息约束
    [self setupPaymentMethodConstraints]; // 设置支付方式约束
    [self setupUserInfoConstraints];      // 设置用户信息约束
}

// 拆分约束设置方法
- (void)setupPaymentMethodConstraints {
    [self.paymentMethodsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pointInfoView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
    }];
    
    [self.methodTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.paymentMethodsView).offset(16);
        make.left.equalTo(self.paymentMethodsView).offset(16);
    }];
    
    [self.methodsContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.methodTitleLabel.mas_bottom).offset(12);
        make.left.equalTo(self.paymentMethodsView).offset(16);
        make.right.equalTo(self.paymentMethodsView).offset(-16);
        make.height.mas_equalTo(44);
        make.bottom.equalTo(self.paymentMethodsView).offset(-16);
    }];
}

- (void)setupUserInfoConstraints {
    
    [self.countInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.paymentMethodsView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
    }];
    
    [self.userInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.countInfoView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
    }];
    
    // 添加提现按钮约束
    [self.withdrawButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.userInfoView.mas_bottom).offset(20);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        make.height.mas_equalTo(50);
        make.bottom.equalTo(self.contentView).offset(-20);
    }];
}

- (void)selectPaymentMethodTag:(NSInteger)index {
    [self.paymentButtons enumerateObjectsUsingBlock:^(GCPaymentButton *button, NSUInteger idx, BOOL *stop) {
        if (button.tag == index) {
            self.selectedPaymentIndex = idx;
            button.selected = YES;
        }else{
            button.selected = NO;
        }
    }];
    
    self.selectTag = index;
    if (index == 0+0){
        [self setupData:5];
    }
    if (index == 1+0){
        [self setupData:4];
    }
    if (index == 2+0){
        [self setupData:3];
    }

    // 更新用户信息视图的显示状态
    [self updateUserInfoViewWithPaymentIndex:index];
}

// 修改 updateUserInfoViewWithPaymentIndex 方法
- (void)updateUserInfoViewWithPaymentIndex:(NSInteger)index {
    BOOL isWechat = (index == 0);
    BOOL isAlipay = (index == 1);
    BOOL isBank = (index == 2);
    
    // 更新头像显示状态
//    self.avatarImageView.hidden = !isWechat;
//    self.bindButton.hidden = !isWechat;  // 同步更新绑定按钮显示状态
//    if (isWechat) {
//        self.bindButton.hidden = self.vxmodel.bind == 1 ? YES:NO;  // 同步更新绑定按钮显示状态
//    }
    if (isWechat) {
        self.bindButton.hidden = NO;
    }else{
        self.bindButton.hidden = YES;
    }
    
    // 更新额外输入框显示状态
    self.infoVerifiLabel.hidden = NO;//提款人身份信息确认:
    
    // 重新设置约束
    if (isWechat) {
        [self setupWechatConstraints];
        self.acountField.placeholder = @"";
    } else if (isAlipay) {
        [self setupAlipayConstraints];
        self.acountField.placeholder = @"请填写支付宝账号";
    } else {
        [self setupBankConstraints];
        self.acountField.placeholder = @"请填写银行卡卡号";
    }
    
    // 更新下拉列表数据源
    [self updateCurrentUserList];
    
    // 如果下拉列表是打开状态，刷新数据
    if (self.isDropdownOpen) {
        [self.dropdownTableView reloadData];
    }
    
    // 强制更新布局
    [self.contentView setNeedsLayout];
    [UIView animateWithDuration:0.25 animations:^{
        [self.contentView layoutIfNeeded];
    }];
}

// 修改 setupWechatConstraints 方法，添加绑定按钮约束
- (void)setupWechatConstraints {
    self.acountLabel.text = @"微信账号:";
    // 设置头像约束
//    [self.avatarImageView mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.userInfoView).offset(16);
//        make.left.equalTo(self.userInfoView).offset(16);
//        make.width.height.mas_equalTo(40);
//    }];
    
    [self.acountLabelTip mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.countInfoView.mas_top).offset(10);
        make.left.equalTo(self.countInfoView).offset(16);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(20);
    }];
    [self.acountLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.acountLabelTip.mas_bottom).offset(10);
        make.bottom.equalTo(self.countInfoView).offset(-28);
        make.left.equalTo(self.countInfoView).offset(16);
        make.width.mas_equalTo(64);
        make.height.mas_equalTo(30);
    }];
    [self.acountField mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.acountLabel);
        make.left.equalTo(self.acountLabel.mas_right).offset(2);
        make.right.equalTo(self.countInfoView).offset(-16);
        make.height.mas_equalTo(30);
    }];
    [self.acountLabelRemarks mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.acountLabel.mas_bottom).offset(5);
        make.left.equalTo(self.countInfoView).offset(16);
//        make.width.mas_equalTo(200);
        make.height.mas_equalTo(13);
    }];
    
    
    // 设置绑定按钮约束
    [self.bindButton mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.centerY.equalTo(self.avatarImageView);
        make.top.equalTo(self.acountField);
        make.right.equalTo(self.acountField);
        make.width.equalTo(self.acountField);
        make.height.equalTo(self.acountField);
    }];
    
    [self.infoVerifiLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.userInfoView).offset(16);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.mas_equalTo(290);
        make.height.mas_equalTo(20);
    }];
    
    // 设置姓名标签约束
    [self.nameLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.infoVerifiLabel.mas_bottom).offset(10);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.mas_equalTo(90);
        make.height.mas_equalTo(30);
    }];
    
    [self updateCommonConstraints];
}

- (void)setupAlipayConstraints {
    self.acountLabel.text = @"支付宝账号:";
    [self.acountLabelTip mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.countInfoView.mas_top).offset(10);
        make.left.equalTo(self.countInfoView).offset(16);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(20);
    }];
    [self.acountLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.acountLabelTip.mas_bottom).offset(10);
        make.bottom.equalTo(self.countInfoView).offset(-28);
        make.left.equalTo(self.countInfoView).offset(16);
        make.width.mas_equalTo(80);
        make.height.mas_equalTo(30);
    }];
    [self.acountField mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.acountLabel);
        make.left.equalTo(self.acountLabel.mas_right).offset(2);
        make.right.equalTo(self.countInfoView).offset(-16);
        make.height.mas_equalTo(30);
    }];
    [self.acountLabelRemarks mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.acountLabel.mas_bottom).offset(5);
        make.left.equalTo(self.countInfoView).offset(16);
//        make.width.mas_equalTo(200);
        make.height.mas_equalTo(13);
    }];
    
    [self.infoVerifiLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.userInfoView).offset(16);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.mas_equalTo(290);
        make.height.mas_equalTo(20);
    }];
    
    [self.nameLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.infoVerifiLabel.mas_bottom).offset(10);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.mas_equalTo(90);
        make.height.mas_equalTo(30);
    }];
    
    [self updateCommonConstraints];
}

- (void)setupBankConstraints {
    self.acountLabel.text = @"银行卡卡号:";
    [self.acountLabelTip mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.countInfoView.mas_top).offset(10);
        make.left.equalTo(self.countInfoView).offset(16);
        make.width.mas_equalTo(200);
        make.height.mas_equalTo(20);
    }];
    [self.acountLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.acountLabelTip.mas_bottom).offset(10);
        make.bottom.equalTo(self.countInfoView).offset(-28);
        make.left.equalTo(self.countInfoView).offset(16);
        make.width.mas_equalTo(80);
        make.height.mas_equalTo(30);
    }];
    [self.acountField mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.acountLabel);
        make.left.equalTo(self.acountLabel.mas_right).offset(2);
        make.right.equalTo(self.countInfoView).offset(-16);
        make.height.mas_equalTo(30);
    }];
    [self.acountLabelRemarks mas_remakeConstraints:^(MASConstraintMaker *make) {
//        make.top.equalTo(self.avatarImageView.mas_bottom).offset(20);
        make.top.equalTo(self.acountLabel.mas_bottom).offset(5);
        make.left.equalTo(self.countInfoView).offset(16);
//        make.width.mas_equalTo(200);
        make.height.mas_equalTo(13);
    }];
    
    [self.infoVerifiLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.userInfoView).offset(16);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.mas_equalTo(290);
        make.height.mas_equalTo(20);
    }];
    
    [self.nameLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.infoVerifiLabel.mas_bottom).offset(10);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.mas_equalTo(90);
        make.height.mas_equalTo(30);
    }];
    
    [self updateCommonConstraints];
}

// 添加共同的约束更新方法
- (void)updateCommonConstraints {
    // 姓名输入框约束
    [self.nameField mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.nameLabel);
        make.left.equalTo(self.nameLabel.mas_right).offset(2);
        make.right.equalTo(self.dropdownButton.mas_left).offset(-8);
        make.height.mas_equalTo(30);
    }];
    
    // 下拉按钮约束
    [self.dropdownButton mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.nameLabel);
        make.right.equalTo(self.userInfoView).offset(-16);
        make.width.height.mas_equalTo(30);
    }];
    
    // 身份证标签约束
    [self.idCardLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.nameLabel.mas_bottom).offset(20);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.equalTo(self.nameLabel);
        make.height.equalTo(self.nameLabel);
    }];
    [self.idCardTips mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.idCardLabel.mas_bottom).offset(6);
        make.left.equalTo(self.userInfoView).offset(16);
        make.width.equalTo(self.userInfoView.mas_width).offset(-32);
        make.height.equalTo(@34);
    }];
    
    // 身份证输入框约束
    [self.idCardField mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.idCardLabel);
        make.left.equalTo(self.idCardLabel.mas_right).offset(2);
        make.right.equalTo(self.userInfoView).offset(-16);
        make.height.equalTo(self.nameField);
        make.bottom.equalTo(self.userInfoView).offset(-16-32);
    }];
}

// 在 dealloc 中移除通知监听
- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
}

// 修改键盘处理方法
- (void)keyboardWillShow:(NSNotification *)notification {
    NSDictionary *info = [notification userInfo];
    CGSize kbSize = [[info objectForKey:UIKeyboardFrameEndUserInfoKey] CGRectValue].size;
    
    [UIView animateWithDuration:0.3 animations:^{
        self.scrollView.contentInset = UIEdgeInsetsMake(0, 0, kbSize.height, 0);
    }];
}

- (void)keyboardWillHide:(NSNotification *)notification {
    [UIView animateWithDuration:0.3 animations:^{
        self.scrollView.contentInset = UIEdgeInsetsZero;
    }];
}

// 添加点击手势处理方法
- (void)handleTapGesture:(UITapGestureRecognizer *)gesture {
    CGPoint location = [gesture locationInView:self.view];
    
    // 检查点击位置是否在下拉容器内
    if (!self.dropdownContainer.hidden && CGRectContainsPoint(self.dropdownContainer.frame, location)) {
        // 如果点击在下拉容器内，不处理，让tableView自己处理
        return;
    }
    
    [self.view endEditing:YES];
    
    // 关闭下拉列表
    if (self.isDropdownOpen) {
        [self hideDropdownList];
        self.isDropdownOpen = NO;
    }
}

// 实现 UITextFieldDelegate 方法
- (BOOL)textFieldShouldReturn:(UITextField *)textField {
    [textField resignFirstResponder];
    return YES;
}

// 添加缺失的约束设置方法
- (void)setupHeaderConstraints {
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView).offset(16);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
        make.height.mas_equalTo(98);
    }];
    
    [self.tttlabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView).offset(16);
        make.left.equalTo(self.headerView).offset(16);
    }];
    
    [self.amountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tttlabel.mas_bottom).offset(8);
        make.left.equalTo(self.headerView).offset(16);
    }];
    
    [self.unitLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.amountLabel.mas_right).offset(8);
        make.bottom.equalTo(self.amountLabel);
    }];
}

- (void)setupPointInfoConstraints {
    [self.pointInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
        make.height.mas_equalTo(60);
    }];
    
    [self.pointIcon mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.pointInfoView).offset(16);
        make.centerY.equalTo(self.pointInfoView);
        make.width.height.mas_equalTo(24);
    }];
    
    [self.pointAmountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.pointIcon.mas_right).offset(8);
        make.top.equalTo(self.pointInfoView).offset(12);
    }];
    
    [self.pointDescLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.pointAmountLabel);
        make.top.equalTo(self.pointAmountLabel.mas_bottom).offset(4);
    }];
}

// 添加按钮点击方法
- (void)withdrawButtonClicked {
    
    if (self.acountField.text.length<0) {
        //账号
        MWToast.showMsg(@"账号不能为空");
        return;
    }
    if (self.nameField.text.length<0) {
        //账号
        MWToast.showMsg(@"名字不能为空");
        return;
    }
    if (self.idCardField.text.length<0) {
        //账号
        MWToast.showMsg(@"身份证账号不能为空");
        return;
    }
    
    if (![self checkTaxWarningBeforeWithdraw]) {
        return;
    }
    
    if (self.selectTag == 0){
        if (_vxmodel.sign_status == 0) {
            [self HetongData:5];
        }else{
            [self vx_last];
        }
    }
    if (self.selectTag == 1){
        if (_zfbmodel.sign_status == 0) {
            [self HetongData:4];
        }else{
            [self zfb_last];
        }
    }
    if (self.selectTag == 2){
        if (_bankmodel.sign_status == 0) {
            [self HetongData:3];
        }else{
            [self bank_last];
        }
    }
}

- (void)acceptHetong {
    
    int way = 0;
    if (self.selectTag == 0) {
        way = 5;
    }
    if (self.selectTag == 1) {
        way = 4;
    }
    if (self.selectTag == 2) {
        way = 3;
    }
    //
    WeakSelf(self);
    NSDictionary * param = @{
        @"choice_asset" : @(self.model.model.server),
        @"way" : @(way),
        @"edit_mode" : @(YES),
        @"real_name" : self.nameField.text,
        @"id_card" : self.idCardField.text,
        
    };
    [[[[[self.api makeDataClass:GCBindModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            if (self.selectTag == 0) {
                self.vxmodel.sign_status = 1;
            }
            if (self.selectTag == 1) {
                self.zfbmodel.sign_status = 1;
            }
            if (self.selectTag == 2) {
                self.bankmodel.sign_status = 1;
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_productHetongok)] SOCKET];
}

- (void)HetongData:(int)way {
    WeakSelf(self);
    NSDictionary * param = @{
        @"choice_asset" : @(self.model.model.server),
        @"way" : @(way),
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            //用户协议
            [self UserAgreementTosatWithTitle:response.data[@"title"] url:response.data[@"url"] url2:response.data[@"url2"]];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_productHetong)] SOCKET];
}

// 修改用户协议弹窗方法
- (void)UserAgreementTosatWithTitle:(NSString *)title url:(NSString *)url url2:(NSString *)url2{
    if (url2.length>0) {
        self.url2 = url2;
    }
    // 创建背景遮罩
    UIView *maskView = [[UIView alloc] init];
    maskView.backgroundColor = [UIColor blackColor];
    maskView.alpha = 0.4;
    [self.view addSubview:maskView];
    
    [maskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    // 创建弹窗背景视图
    UIView *alertView = [[UIView alloc] init];
    alertView.backgroundColor = [UIColor whiteColor];
    alertView.layer.cornerRadius = 16;
    [self.view addSubview:alertView];
    
    // 设置弹窗大小和位置
    [alertView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.view);
        make.width.equalTo(@(Screen_W - 50));
        make.height.equalTo(@(Screen_H * 0.7));
    }];
    
    // 创建标题
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = title;
    titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [alertView addSubview:titleLabel];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(alertView).offset(20);
        make.left.equalTo(alertView).offset(20);
        make.right.equalTo(alertView).offset(-20);
        make.height.mas_equalTo(25);
    }];
    
    // 创建WebView
    WKWebView *webView = [[WKWebView alloc] init];
    webView.scrollView.bounces = NO;
    [webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:url]]];
    [alertView addSubview:webView];
    
    [webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(15);
        make.left.equalTo(alertView).offset(15);
        make.right.equalTo(alertView).offset(-15);
        make.bottom.equalTo(alertView).offset(-80);
    }];
    
    // 创建底部按钮容器
    UIView *buttonContainer = [[UIView alloc] init];
    [alertView addSubview:buttonContainer];
    
    [buttonContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(alertView);
        make.bottom.equalTo(alertView).offset(-20);
        make.height.mas_equalTo(44);
    }];
    
    // 创建取消按钮
    UIButton *cancelButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancelButton setTitle:@"取消" forState:UIControlStateNormal];
    [cancelButton setTitleColor:[UIColor darkGrayColor] forState:UIControlStateNormal];
    cancelButton.backgroundColor = [UIColor colorWithWhite:0.95 alpha:1.0];
    cancelButton.layer.cornerRadius = 22;
    [buttonContainer addSubview:cancelButton];
    
    // 创建接受协议按钮
    UIButton *acceptButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [acceptButton setTitle:@"接受协议" forState:UIControlStateNormal];
    [acceptButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    acceptButton.backgroundColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0];
    acceptButton.layer.cornerRadius = 22;
    [buttonContainer addSubview:acceptButton];
    
    // 设置按钮约束
    CGFloat buttonSpacing = 15;
    CGFloat buttonWidth = (Screen_W - 50 - 60 - buttonSpacing) / 2;
    
    [cancelButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(buttonContainer).offset(30);
        make.bottom.equalTo(buttonContainer);
        make.width.mas_equalTo(buttonWidth);
        make.height.mas_equalTo(44);
    }];
    
    [acceptButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(buttonContainer).offset(-30);
        make.bottom.equalTo(buttonContainer);
        make.width.mas_equalTo(buttonWidth);
        make.height.mas_equalTo(44);
    }];
    
    // 存储视图引用以便关闭时使用
    maskView.tag = 1002;
    alertView.tag = 1003;
    
    // 添加按钮点击事件
    [cancelButton addTarget:self action:@selector(cancelButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [acceptButton addTarget:self action:@selector(acceptButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
    
    // 添加动画效果
    alertView.transform = CGAffineTransformMakeScale(1.1, 1.1);
    [UIView animateWithDuration:0.3 animations:^{
        alertView.transform = CGAffineTransformIdentity;
    }];
}

- (void)UserAgreementUrl2:(NSString *)url{
    // 创建背景遮罩
    UIView *maskView = [[UIView alloc] init];
    maskView.backgroundColor = [UIColor blackColor];
    maskView.alpha = 0.4;
    [self.view addSubview:maskView];
    
    [maskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    // 创建弹窗背景视图
    UIView *alertView = [[UIView alloc] init];
    alertView.backgroundColor = [UIColor whiteColor];
    alertView.layer.cornerRadius = 16;
    [self.view addSubview:alertView];
    
    // 设置弹窗大小和位置
    [alertView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.view);
        make.width.equalTo(@(Screen_W - 50));
        make.height.equalTo(@(Screen_H * 0.7));
    }];
    
    // 创建标题
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"";
    titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    [alertView addSubview:titleLabel];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(alertView).offset(20);
        make.left.equalTo(alertView).offset(20);
        make.right.equalTo(alertView).offset(-20);
        make.height.mas_equalTo(25);
    }];
    
    // 创建WebView
    WKWebView *webView = [[WKWebView alloc] init];
    webView.scrollView.bounces = NO;
    [webView loadRequest:[NSURLRequest requestWithURL:[NSURL URLWithString:url]]];
    [alertView addSubview:webView];
    
    [webView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(15);
        make.left.equalTo(alertView).offset(15);
        make.right.equalTo(alertView).offset(-15);
        make.bottom.equalTo(alertView).offset(-80);
    }];
    
    // 创建底部按钮容器
    UIView *buttonContainer = [[UIView alloc] init];
    [alertView addSubview:buttonContainer];
    
    [buttonContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(alertView);
        make.bottom.equalTo(alertView).offset(-20);
        make.height.mas_equalTo(44);
    }];
    
    // 创建取消按钮
    UIButton *cancelButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [cancelButton setTitle:@"我已知晓" forState:UIControlStateNormal];
    [cancelButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    cancelButton.backgroundColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0];
    cancelButton.layer.cornerRadius = 22;
    [buttonContainer addSubview:cancelButton];
    
    // 设置按钮约束
    CGFloat buttonSpacing = 15;
    CGFloat buttonWidth = (Screen_W - 50 - 60 - buttonSpacing) / 2;
    
    [cancelButton mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.equalTo(buttonContainer).offset(30);
        make.bottom.equalTo(buttonContainer);
        make.width.mas_equalTo(buttonWidth);
        make.height.mas_equalTo(44);
        make.centerX.equalTo(buttonContainer);
    }];
    
    // 存储视图引用以便关闭时使用
    maskView.tag = 1004;
    alertView.tag = 1005;
    
    // 添加按钮点击事件
    [cancelButton addTarget:self action:@selector(cancelButtonClicked2:) forControlEvents:UIControlEventTouchUpInside];
    
    // 添加动画效果
    alertView.transform = CGAffineTransformMakeScale(1.1, 1.1);
    [UIView animateWithDuration:0.3 animations:^{
        alertView.transform = CGAffineTransformIdentity;
    }];
}
// 添加取消按钮点击事件
- (void)cancelButtonClicked2:(UIButton *)sender {
    // 获取相关视图
    UIView *alertView = [self.view viewWithTag:1004];
    UIView *maskView = [self.view viewWithTag:1005];
    
    // 关闭动画
    [UIView animateWithDuration:0.3 animations:^{
        alertView.transform = CGAffineTransformMakeScale(0.9, 0.9);
        alertView.alpha = 0;
        maskView.alpha = 0;
    } completion:^(BOOL finished) {
        [alertView removeFromSuperview];
        [maskView removeFromSuperview];
    }];
}

// 添加取消按钮点击事件
- (void)cancelButtonClicked:(UIButton *)sender {
    // 获取相关视图
    UIView *alertView = [self.view viewWithTag:1003];
    UIView *maskView = [self.view viewWithTag:1002];
    
    // 关闭动画
    [UIView animateWithDuration:0.3 animations:^{
        alertView.transform = CGAffineTransformMakeScale(0.9, 0.9);
        alertView.alpha = 0;
        maskView.alpha = 0;
    } completion:^(BOOL finished) {
        [alertView removeFromSuperview];
        [maskView removeFromSuperview];
    }];
}

// 修改接受协议按钮点击事件
- (void)acceptButtonClicked:(UIButton *)sender {
    // 获取相关视图
    UIView *alertView = [self.view viewWithTag:1003];
    UIView *maskView = [self.view viewWithTag:1002];
    
    // 关闭动画
    [UIView animateWithDuration:0.3 animations:^{
        alertView.transform = CGAffineTransformMakeScale(0.9, 0.9);
        alertView.alpha = 0;
        maskView.alpha = 0;
    } completion:^(BOOL finished) {
        [alertView removeFromSuperview];
        [maskView removeFromSuperview];
        
        // 调用提现成功方法
        [self acceptHetong];
        if (self.url2.length>0) {
            [self UserAgreementUrl2:self.url2];
        }
    }];
}

// 添加绑定按钮点击方法
- (void)bindButtonClicked {
    // 处理绑定按钮点击事件
    if ([MWShareService isWXAppInstalled]) {
        [MWShareService auth_wechat_login:^(id  _Nonnull response) {
            
            WeakSelf(self);
            NSDictionary * param = @{
                @"code" : response[@"code"]
            };
            [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
                StrongSelf(self);
                if (response.isSuccess) {
                    [self setupData:5];
                } else {
                    MWToast.showMsg(response.msg);
                }
            }] makeParameters:param] makeReqOp:(GCReqOp_productWayBind)] SOCKET];
            
        } failure:^(NSError * _Nonnull error) {
            
        }];
    }else{
        MWToast.showMsg(@"没安装微信");
    }
}

// 显示温馨提示弹窗
- (void)showTaxWarningAlertWithAmount:(NSString *)amount {
    // 创建背景遮罩
    UIView *maskView = [[UIView alloc] init];
    maskView.backgroundColor = [UIColor blackColor];
    maskView.alpha = 0.4;
    maskView.tag = 2001; // 用于后续移除
    [self.view addSubview:maskView];
    
    [maskView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    
    // 创建弹窗背景视图
    UIView *alertView = [[UIView alloc] init];
    alertView.backgroundColor = [UIColor whiteColor];
    alertView.layer.cornerRadius = 16;
    alertView.tag = 2002; // 用于后续移除
    [self.view addSubview:alertView];
    
    // 设置弹窗大小和位置
    [alertView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.view);
        make.width.equalTo(@(Screen_W - 98));
        make.height.equalTo(@280);
    }];
    
    // 创建标题
    UILabel *titleLabel = [[UILabel alloc] init];
    titleLabel.text = @"温馨提示";
    titleLabel.font = [UIFont systemFontOfSize:18 weight:UIFontWeightMedium];
    titleLabel.textAlignment = NSTextAlignmentCenter;
    titleLabel.textColor = [UIColor blackColor];
    [alertView addSubview:titleLabel];
    
    [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(alertView).offset(20);
        make.left.equalTo(alertView).offset(60);
        make.right.equalTo(alertView).offset(-60);
        make.height.mas_equalTo(25);
    }];
    
    // 创建内容文本
    UILabel *contentLabel = [[UILabel alloc] init];
    contentLabel.text = [NSString stringWithFormat:@"%@", amount];
    contentLabel.font = [UIFont systemFontOfSize:14];
    contentLabel.textColor = GCColorFromString(@"#999999");
    contentLabel.numberOfLines = 0;
    contentLabel.textAlignment = NSTextAlignmentLeft;
    [alertView addSubview:contentLabel];
    
    [contentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(titleLabel.mas_bottom).offset(15);
        make.left.equalTo(alertView).offset(20);
        make.right.equalTo(alertView).offset(-20);
//        make.height.mas_equalTo(60);
    }];
    
    // 创建底部按钮容器
    UIView *buttonContainer = [[UIView alloc] init];
    [alertView addSubview:buttonContainer];
    
    [buttonContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(alertView);
        make.bottom.equalTo(alertView).offset(-20);
        make.height.mas_equalTo(44);
    }];
    
    // 创建继续提现按钮
    UIButton *continueButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [continueButton setTitle:@"继续提现" forState:UIControlStateNormal];
    [continueButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    continueButton.backgroundColor = [UIColor whiteColor];
    continueButton.layer.cornerRadius = 22;
    continueButton.layer.borderWidth = 1;
    continueButton.layer.borderColor = [UIColor lightGrayColor].CGColor;
    continueButton.titleLabel.font = [UIFont systemFontOfSize:16];
    [buttonContainer addSubview:continueButton];
    
    // 创建返回页面按钮
    UIButton *backButton = [UIButton buttonWithType:UIButtonTypeSystem];
    [backButton setTitle:@"返回页面" forState:UIControlStateNormal];
    [backButton setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    backButton.backgroundColor = [UIColor colorWithRed:1.0 green:0.4 blue:0.5 alpha:1.0];
    backButton.layer.cornerRadius = 22;
    backButton.titleLabel.font = [UIFont systemFontOfSize:16];
    [buttonContainer addSubview:backButton];
    
    // 设置按钮约束
    CGFloat buttonSpacing = 15;
    CGFloat buttonWidth = (Screen_W - 98 - 40 - buttonSpacing) / 2;
    
    [continueButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(buttonContainer).offset(20);
        make.bottom.equalTo(buttonContainer);
        make.width.mas_equalTo(buttonWidth);
        make.height.mas_equalTo(44);
    }];
    
    [backButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(buttonContainer).offset(-20);
        make.bottom.equalTo(buttonContainer);
        make.width.mas_equalTo(buttonWidth);
        make.height.mas_equalTo(44);
    }];
    
    // 添加按钮点击事件
    [continueButton addTarget:self action:@selector(continueWithdrawButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
    [backButton addTarget:self action:@selector(backToPageButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
    
    // 添加动画效果
    alertView.transform = CGAffineTransformMakeScale(1.1, 1.1);
    [UIView animateWithDuration:0.3 animations:^{
        alertView.transform = CGAffineTransformIdentity;
    }];
}

// 继续提现按钮点击事件
- (void)continueWithdrawButtonClicked:(UIButton *)sender {
    // 关闭弹窗
    [self dismissTaxWarningAlert];
    
    
    if (self.selectTag == 0) {
        for (GCBindModel* model in self.vxmodel.info) {
            if ([model.id_card isEqual:self.idCardField.text]) {
                model.need_tip = NO;
            }
        }
    }
    else if (self.selectTag == 1) {
        for (GCBindModel* model in self.zfbmodel.info) {
            if ([model.id_card isEqual:self.idCardField.text]) {
                model.need_tip = NO;
            }
        }
    }
    else if (self.selectTag == 2) {
        for (GCBindModel* model in self.bankmodel.info) {
            if ([model.id_card isEqual:self.idCardField.text]) {
                model.need_tip = NO;
            }
        }
    }
    
    // 继续提现逻辑
    [self proceedWithWithdraw];
}

// 返回页面按钮点击事件
- (void)backToPageButtonClicked:(UIButton *)sender {
    // 关闭弹窗
    [self dismissTaxWarningAlert];
    
//     返回上一页
//    [self.navigationController popViewControllerAnimated:YES];
}

// 关闭温馨提示弹窗
- (void)dismissTaxWarningAlert {
    UIView *alertView = [self.view viewWithTag:2002];
    UIView *maskView = [self.view viewWithTag:2001];
    
    if (alertView && maskView) {
        // 关闭动画
        [UIView animateWithDuration:0.3 animations:^{
            alertView.transform = CGAffineTransformMakeScale(0.9, 0.9);
            alertView.alpha = 0;
            maskView.alpha = 0;
        } completion:^(BOOL finished) {
            [alertView removeFromSuperview];
            [maskView removeFromSuperview];
        }];
    }
}

// 继续提现逻辑
- (void)proceedWithWithdraw {
    // 这里添加继续提现的具体逻辑
    
    NSLog(@"继续提现");
    [self checkTaxWarningBeforeWithdraw];
}

// 示例：在提现前检查是否需要显示个税提示
- (BOOL)checkTaxWarningBeforeWithdraw {
    
    if (self.selectTag == 0) {
        
        GCBindModel *mm = nil;
        for (GCBindModel* model in self.vxmodel.info) {
            if ([model.id_card isEqual:self.idCardField.text]) {
                mm = model;
            }
        }
        if (mm.need_tip && (mm.tips.length>0) ) {
            
            // 显示个税提示弹窗
            [self showTaxWarningAlertWithAmount:mm.tips];
            return NO;
        }else{
            return YES;
        }
    }
    else if (self.selectTag == 1) {
        GCBindModel *mm = nil;
        for (GCBindModel* model in self.zfbmodel.info) {
            if ([model.id_card isEqual:self.idCardField.text]) {
                mm = model;
            }
        }
        if (mm.need_tip && (mm.tips.length>0) ) {
            
            // 显示个税提示弹窗
            [self showTaxWarningAlertWithAmount:mm.tips];
            return NO;
        }else{
            return YES;
        }
    }
    else if (self.selectTag == 2) {
        GCBindModel *mm = nil;
        for (GCBindModel* model in self.bankmodel.info) {
            if ([model.id_card isEqual:self.idCardField.text]) {
                mm = model;
            }
        }
        if (mm.need_tip && (mm.tips.length>0) ) {
            
            // 显示个税提示弹窗
            [self showTaxWarningAlertWithAmount:mm.tips];
            return NO;
        }else{
            return YES;
        }
    }
    else{
        return YES;
    }
}

-(void)vx_last{
//    ChoiceAsset int   `json:"choice_asset"` // 提现钱包
//        ProductId   int64 `json:"product_id"`   // 提现商品id
    if (self.vxmodel.bind == 0) {
        [self bindButtonClicked];
        return;
    }
    WeakSelf(self);
    NSDictionary * param = @{
        @"product_id" : @(self.model.productId),
        @"choice_asset" : @(self.model.model.server),
        @"real_name" : self.nameField.text,
        @"edit_mode" : @(YES),
        @"id_card" : self.idCardField.text
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            MWToast.showMsg(@"提现成功");
            [self ok_last];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_withdrawWXcard)] SOCKET];
}
-(void)zfb_last{
//    ChoiceAsset   int    `json:"choice_asset"` // 用户选择的提现服 钱包1 钱包2
//       ProductId     int64  `json:"product_id"`
//       AlipayAccount string `json:"alipay_account,omitempty"` // 支付宝账号
//       RealName      string `json:"real_name,omitempty"`      // 支付宝认证姓名
//       Phone         string `json:"phone,omitempty"` // 不必要
//       IdCard        string `json:"id_card"`  // 不必要
    if (self.nameField.text.length<0) {
        //账号
        MWToast.showMsg(@"账号为空");
        return;
    }
    WeakSelf(self);
    NSDictionary * param = @{
        @"product_id" : @(self.model.productId),
        @"alipay_account" : self.acountField.text,
        @"real_name" : self.nameField.text,
        @"choice_asset" : @(self.model.model.server),
        @"edit_mode" : @(YES),
        @"id_card" : self.idCardField.text
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            MWToast.showMsg(@"提现成功");
            [self ok_last];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_withdrawAlicard)] SOCKET];
}
-(void)bank_last{
    WeakSelf(self);
//    ChoiceAsset int    `json:"choice_asset"`
//        ProductId   int64  `json:"product_id"`
//        CardNo      string `json:"card_no"`
    if (self.nameField.text.length<0) {
        MWToast.showMsg(@"账号为空");
        return;
    }
    NSDictionary * param = @{
        @"product_id" : @(self.model.productId),
        @"card_no" : self.acountField.text,
        @"real_name" : self.nameField.text,
        @"choice_asset" : @(self.model.model.server),
        @"edit_mode" : @(YES),
        @"id_card" : self.idCardField.text
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            MWToast.showMsg(@"提现成功");
            [self ok_last];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_withdrawBankcard)] SOCKET];
}

-(void)ok_last{

    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            int i = 0;
            for (NSDictionary *dic in response.data[@"wallets"]) {
                GCWallethefu *m = [GCWallethefu yy_modelWithJSON:dic];
                if (m.server == self.model.model.server) {
                    self.model.model = m;
                    if (self.model.tixiantype == 0) {
                        self.amountLabel.text = [NSString stringWithFormat:@"%@", self.model.model.point];
                    }else{
                        self.amountLabel.text = [NSString stringWithFormat:@"%@", self.model.model.share];
                    }
                    break;
                }
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }]getWalletBalanceHefu];
    
}

// 添加创建支付按钮的方法
- (GCPaymentButton *)createPaymentButtonWithTitle:(NSString *)title image:(NSString *)imageName tag:(NSInteger)tag {
    GCPaymentButton *button = [[GCPaymentButton alloc] init];
    button.tag = 0+tag;
    button.tttlabel.text = title;
    button.iconImageView.image = [GCMineModuleService imageNamed:imageName];
    [button addTarget:self action:@selector(paymentMethodButtonClicked:) forControlEvents:UIControlEventTouchUpInside];
    return button;
}

// 添加支付方式按钮点击事件
- (void)paymentMethodButtonClicked:(GCPaymentButton *)sender {
    // 取消之前选中的按钮
    for (GCPaymentButton *button in self.paymentButtons) {
        button.selected = NO;
    }
    
    // 设置当前按钮为选中状态
    sender.selected = YES;
    [self selectPaymentMethodTag:sender.tag];
    // 更新用户信息视图
    [self updateUserInfoViewWithPaymentIndex:sender.tag];
}

// 下拉按钮点击事件
- (void)dropdownButtonClicked {
    self.isDropdownOpen = !self.isDropdownOpen;
    
    if (self.isDropdownOpen) {
        [self showDropdownList];
    } else {
        [self hideDropdownList];
    }
}

// 显示下拉列表
- (void)showDropdownList {
    self.dropdownContainer.hidden = NO;
    
    // 确保下拉容器显示在最顶层
    [self.view bringSubviewToFront:self.dropdownContainer];
    
    // 更新数据源
    [self updateCurrentUserList];
    
    // 设置下拉容器高度
    NSInteger rowCount = self.currentUserList.count;
    CGFloat maxHeight = 200; // 最大高度
    CGFloat rowHeight = 44; // 每行高度
    CGFloat containerHeight = MIN(rowCount * rowHeight, maxHeight);
    
    // 获取nameField在self.view中的位置
    CGRect nameFieldFrame = [self.nameField convertRect:self.nameField.bounds toView:self.view];
    
    [self.dropdownContainer mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.view).offset(nameFieldFrame.origin.y + nameFieldFrame.size.height + 2);
        make.left.equalTo(self.view).offset(nameFieldFrame.origin.x);
        make.width.mas_equalTo(nameFieldFrame.size.width);
        make.height.mas_equalTo(containerHeight);
    }];
    
    [self.dropdownTableView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.dropdownContainer);
    }];
    
    // 旋转箭头
    [UIView animateWithDuration:0.3 animations:^{
        self.dropdownButton.transform = CGAffineTransformMakeRotation(M_PI);
    }];
    
    [self.dropdownTableView reloadData];
}

// 隐藏下拉列表
- (void)hideDropdownList {
    self.dropdownContainer.hidden = YES;
    
    // 旋转箭头
    [UIView animateWithDuration:0.3 animations:^{
        self.dropdownButton.transform = CGAffineTransformIdentity;
    }];
}

// 更新当前用户列表
- (void)updateCurrentUserList {
    switch (self.selectTag) {
        case 0: // 微信
            self.currentUserList = self.vxmodel.info;
            break;
        case 1: // 支付宝
            self.currentUserList = self.zfbmodel.info;
            break;
        case 2: // 银行卡
            self.currentUserList = self.bankmodel.info;
            break;
        default:
            self.currentUserList = @[];
            break;
    }
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.currentUserList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"DropdownCell" forIndexPath:indexPath];
    
    GCBindModel *userInfo = self.currentUserList[indexPath.row];
    cell.textLabel.text = userInfo.real_name;
    cell.textLabel.font = [UIFont systemFontOfSize:14];
    cell.textLabel.textColor = [UIColor blackColor];
    cell.backgroundColor = [UIColor clearColor];
    
    return cell;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    switch (self.selectTag) {
        case 0: // 微信
        {
            self.currentUserList = self.vxmodel.info;
            GCBindModel *selectedUser = self.currentUserList[indexPath.row];
            self.acountField.text = selectedUser.wx_name;
            self.nameField.text = selectedUser.real_name;
            self.idCardField.text = selectedUser.id_card;
        }
            break;
        case 1: // 支付宝
        {
            self.currentUserList = self.zfbmodel.info;
            GCBindModel *selectedUser2 = self.currentUserList[indexPath.row];
            self.acountField.text = selectedUser2.alipay_account;
            self.nameField.text = selectedUser2.real_name;
            self.idCardField.text = selectedUser2.id_card;
        }
            break;
        case 2: // 银行卡
        {
            self.currentUserList = self.bankmodel.info;
            GCBindModel *selectedUser3 = self.currentUserList[indexPath.row];
            self.acountField.text = selectedUser3.card_no;
            self.nameField.text = selectedUser3.real_name;
            self.idCardField.text = selectedUser3.id_card;
        }
            break;
        default:
        {
            self.currentUserList = @[];
        }
            break;
    }
    
    
    
    // 隐藏下拉列表
    [self hideDropdownList];
    self.isDropdownOpen = NO;
}

#pragma mark - UIGestureRecognizerDelegate

- (BOOL)gestureRecognizer:(UIGestureRecognizer *)gestureRecognizer shouldReceiveTouch:(UITouch *)touch {
    // 如果点击的是下拉容器或其子视图，不处理点击手势
    CGPoint location = [touch locationInView:self.view];
    if (!self.dropdownContainer.hidden && CGRectContainsPoint(self.dropdownContainer.frame, location)) {
        return NO;
    }
    return YES;
}

// 设置支付方式相关视图的约束
- (void)setupPaymentConstraints {
    // 设置提现方式背景视图约束
    [self.paymentMethodsView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.pointInfoView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
    }];
    
    // 设置提现方式标题约束
    [self.methodTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.paymentMethodsView).offset(16);
        make.left.equalTo(self.paymentMethodsView).offset(16);
    }];
    
    // 设置支付方式容器约束
    [self.methodsContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.methodTitleLabel.mas_bottom).offset(12);
        make.left.equalTo(self.paymentMethodsView).offset(16);
        make.right.equalTo(self.paymentMethodsView).offset(-16);
        make.height.mas_equalTo(44);
        make.bottom.equalTo(self.paymentMethodsView).offset(-16);
    }];
    
    [self.countInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.paymentMethodsView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
    }];
    
    // 设置用户信息视图约束
    [self.userInfoView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.countInfoView.mas_bottom).offset(12);
        make.left.equalTo(self.contentView).offset(16);
        make.right.equalTo(self.contentView).offset(-16);
    }];
    
    // 设置提现按钮约束
    [self.withdrawButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.userInfoView.mas_bottom).offset(20);
        make.left.equalTo(self.contentView).offset(20);
        make.right.equalTo(self.contentView).offset(-20);
        make.height.mas_equalTo(50);
        make.bottom.equalTo(self.contentView).offset(-20);
    }];
}

@end
