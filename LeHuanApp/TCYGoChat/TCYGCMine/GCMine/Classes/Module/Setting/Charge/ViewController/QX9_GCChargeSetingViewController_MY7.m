//
//  GCChargeSetingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCChargeSetingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCSettingCellItemModel_MY7.h"
//#import "QX9_GCSettingCell_MY7.h"
//#import "QX9_GCSettingSwitchCell_MY7.h"
#import "QX9_GCChargeSettingCell_MY7.h"

#import <GCPublic/QX9_GCPickerView_MY7.h>
#import <GCPublic/QX9_GCLinkLabel_MY7.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCSettingModel.h>
#import "QX9_GCChargeRuleModel_MY7.h"

#import "QX9_GCCharmViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import "QX9_GCLevelInfoItem_MY7.h"
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "QX9_GCTitleSettingCell_MY7.h"


@interface QX9_GCChargeSetingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

/// 收费规则
@property (nonatomic, strong) QX9_GCChargeRuleModel_MY7 * chargeRulesModel;

@property (nonatomic, strong)QX9_GCLevelInfoItem_MY7 *levelInfoItem;

//智能
@property (nonatomic, strong) UIView *zhinengView;

@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIView *currentPlanView;
@property (nonatomic, strong) UILabel *currentPlanLabel;

@property (nonatomic, strong) UIView *switchButtonView;
@property (nonatomic, strong) UILabel *switchButtonLabel;
@property (nonatomic, strong) UIImageView *arrowImageView;

@property (nonatomic, strong) UIView *yyButtonView;
@property (nonatomic, strong) UILabel *yyButtonLabel;
@property (nonatomic, strong) UIImageView *yyarrowImageView;
/// 开关按钮
@property (nonatomic, strong) UISwitch * yyswitchV;

@property (nonatomic, strong) UIView *spButtonView;
@property (nonatomic, strong) UILabel *spButtonLabel;
@property (nonatomic, strong) UIImageView *sparrowImageView;
/// 开关按钮
@property (nonatomic, strong) UISwitch * spswitchV;

@property (nonatomic, strong) UIView *infoSectionView;
@property (nonatomic, strong) UILabel *infoTitleLabel;
@property (nonatomic, strong) UILabel *infoContentLabel;
@property (nonatomic, strong) UIView *priceSectionView;
@property (nonatomic, strong) UILabel *priceTitleLabel;
@property (nonatomic, strong) UITableView *priceTableView;

@property (nonatomic, strong) NSArray *rangeValues;
@property (nonatomic, strong) NSArray *textPrices;
@property (nonatomic, strong) NSArray *audioPrices;
@property (nonatomic, strong) NSArray *videoPrices;


@end

@implementation QX9_GCChargeSetingViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupUI];
    [self setupData];
    [self getLevelPriceInfo];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcCallStart) name:GCNotification_RtcCallStart object:nil];
    
    
    [self zhinengUI];
    [self.zhinengView setHidden:YES];
    
    [self loadData];
}

- (void)loadData{
    
    __weak typeof(self) weakSelf = self;
    
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeDataClass:[QX9_GCChargeRuleModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            QX9_GCChargeRuleModel_MY7 * rules = response.data;
            weakSelf.chargeRulesModel = rules;
            [self rulesUI];
        } else {

        }
    }] getChargeSettingList];
}

- (void)rulesUI{
    
    if (self.chargeRulesModel.kind == 1) {
        [self.zhinengView setHidden:YES];
        [self.tableView setHidden:NO];
    }
    if (self.chargeRulesModel.kind == 2) {
        [self.zhinengView setHidden:NO];
        [self.tableView setHidden:YES];
    }
    
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"当前使用智能收费 (本周剩余切换次数: %d)",self.chargeRulesModel.lave]];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0]
                             range:NSMakeRange(0, 8)];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:255/255.0 green:102/255.0 blue:153/255.0 alpha:1.0]
                             range:NSMakeRange(8, attributedString.length - 8)];
    self.currentPlanLabel.attributedText = attributedString;
    
    QX9_GCSettingCellItemModel_MY7 *  tt = self.dataArr.firstObject.firstObject;
    if (tt) {
        NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"当前使用常规收费 (本周剩余切换次数: %d)",self.chargeRulesModel.lave]];
        [attributedString addAttribute:NSForegroundColorAttributeName
                                 value:[UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0]
                                 range:NSMakeRange(0, 8)];
        [attributedString addAttribute:NSForegroundColorAttributeName
                                 value:[UIColor colorWithRed:255/255.0 green:102/255.0 blue:153/255.0 alpha:1.0]
                                 range:NSMakeRange(8, attributedString.length - 8)];
        tt.attr = attributedString;
    }
    [self.tableView reloadData];
    
    
    NSMutableArray *rangeValues = [NSMutableArray array];
    NSMutableArray *textPrices = [NSMutableArray array];
    NSMutableArray *audioPrices = [NSMutableArray array];
    NSMutableArray *videoPrices = [NSMutableArray array];
    for (ChargeIntimRule *model in self.chargeRulesModel.intim) {
        NSString *str1 = [NSString stringWithFormat:@"%d≤X<%d",model.minScope,model.maxScope];
        NSString *str2 = [NSString stringWithFormat:@"%d",model.chatCoin];
        NSString *str3 = [NSString stringWithFormat:@"%d",model.voiceCoin];
        NSString *str4 = [NSString stringWithFormat:@"%d",model.videoCoin];
        [rangeValues addObject:str1];
        [textPrices addObject:str2];
        [audioPrices addObject:str3];
        [videoPrices addObject:str4];
    }
    self.rangeValues = rangeValues;
    self.textPrices = textPrices;
    self.audioPrices = audioPrices;
    self.videoPrices = videoPrices;
//    self.rangeValues = @[@"0≤X<10", @"10≤X<100", @"100≤X<1000", @"1000≤X<10000", @"10000≤X<9999999"];
//    self.textPrices = @[@"3", @"5", @"7", @"9", @"10"];
//    self.audioPrices = @[@"20", @"40", @"60", @"80", @"100"];
//    self.videoPrices = @[@"30", @"60", @"90", @"120", @"150"];
    [self.priceTableView reloadData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

- (void)zhinengUI{
    [self setupDataSource];
    [self setupScrollView];
    [self setupCurrentPlanView];
    [self setupSwitchButtonView];
    [self setupInfoSectionView];
    [self setupPriceSectionView];
}

///智能
- (void)viewDidLayoutSubviews {
    [super viewDidLayoutSubviews];
    
    // 更新内容大小以确保滚动正常工作
    [self updateScrollViewContentSize];
}

- (void)updateScrollViewContentSize {
    // 确保 ScrollView 有正确的内容大小，以支持完整滚动
    CGFloat contentHeight = CGRectGetMaxY(self.priceSectionView.frame) + 20;
    self.scrollView.contentSize = CGSizeMake(self.view.bounds.size.width, contentHeight);
}

- (void)setupDataSource {
    self.rangeValues = @[@"0≤X<10", @"10≤X<100", @"100≤X<1000", @"1000≤X<10000", @"10000≤X<9999999"];
    self.textPrices = @[@"3", @"5", @"7", @"9", @"10"];
    self.audioPrices = @[@"20", @"40", @"60", @"80", @"100"];
    self.videoPrices = @[@"30", @"60", @"90", @"120", @"150"];
}

- (void)setupScrollView {
    // 添加 ScrollView 作为主容器
    
    self.zhinengView = [[UIView alloc] initWithFrame:CGRectMake(0, NaviBar_H, Screen_W, Screen_H-NaviBar_H)];
    [self.view addSubview:self.zhinengView];
    [self.zhinengView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.view);
        make.top.equalTo(@(NaviBar_H));
    }];
    
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.showsVerticalScrollIndicator = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.alwaysBounceVertical = YES;
    [self.zhinengView addSubview:self.scrollView];
    
    // 添加内容视图作为所有元素的容器
    self.contentView = [[UIView alloc] init];
    [self.scrollView addSubview:self.contentView];
    
    // 设置 ScrollView 约束
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.zhinengView);
    }];
    
    // 设置内容视图约束
    [self.contentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.scrollView);
        make.width.equalTo(self.scrollView); // 宽度与 ScrollView 相同
    }];
}

- (void)setupCurrentPlanView {
    // 当前使用智能收费视图
    self.currentPlanView = [[UIView alloc] init];
    self.currentPlanView.backgroundColor = [UIColor colorWithRed:240/255.0 green:240/255.0 blue:240/255.0 alpha:1.0];
    [self.contentView addSubview:self.currentPlanView];
    
    self.currentPlanLabel = [[UILabel alloc] init];
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"当前使用智能收费 (本周剩余切换次数: %d)",self.chargeRulesModel.lave]];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0]
                             range:NSMakeRange(0, 8)];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:255/255.0 green:102/255.0 blue:153/255.0 alpha:1.0]
                             range:NSMakeRange(8, attributedString.length - 8)];
    self.currentPlanLabel.attributedText = attributedString;
    self.currentPlanLabel.font = GCFont_Regular(14);
    [self.currentPlanView addSubview:self.currentPlanLabel];
    
    [self.currentPlanView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView);
        make.left.right.equalTo(self.contentView);
        make.height.mas_equalTo(44);
    }];
    
    [self.currentPlanLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.currentPlanView);
        make.left.equalTo(self.currentPlanView).offset(25);
        make.right.equalTo(self.currentPlanView).offset(-25);
    }];
}

- (void)setupSwitchButtonView {
    // 切换按钮视图
    self.switchButtonView = [[UIView alloc] init];
    self.switchButtonView.backgroundColor = [UIColor whiteColor];
    self.switchButtonView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.switchButtonView];
    
    self.switchButtonLabel = [[UILabel alloc] init];
    self.switchButtonLabel.text = @"点击切换至常规收费";
    self.switchButtonLabel.font = [UIFont boldSystemFontOfSize:14];
    [self.switchButtonView addSubview:self.switchButtonLabel];
    
    self.arrowImageView = [[UIImageView alloc] init];
    self.arrowImageView.contentMode = UIViewContentModeCenter;
    self.arrowImageView.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
    [self.switchButtonView addSubview:self.arrowImageView];
    [self.switchButtonView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.currentPlanView.mas_bottom).offset(14);
        make.left.equalTo(self.contentView).offset(15);
        make.right.equalTo(self.contentView).offset(-15);
        make.height.mas_equalTo(44);
    }];
    
    [self.switchButtonLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.switchButtonView);
        make.left.equalTo(self.switchButtonView).offset(15);
    }];
    
    [self.arrowImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.switchButtonView);
        make.right.equalTo(self.switchButtonView).offset(-15);
        make.size.mas_equalTo(CGSizeMake(20, 20));
    }];
    
    // 添加点击手势
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(switchButtonTapped)];
    [self.switchButtonView addGestureRecognizer:tapGesture];
    
    // 切换按钮视图
    self.yyButtonView = [[UIView alloc] init];
    self.yyButtonView.backgroundColor = [UIColor whiteColor];
    self.yyButtonView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.yyButtonView];
    
    self.yyButtonLabel = [[UILabel alloc] init];
    self.yyButtonLabel.text = @"语音接听";
    self.yyButtonLabel.font = [UIFont boldSystemFontOfSize:14];
    [self.yyButtonView addSubview:self.yyButtonLabel];
    
    self.yyarrowImageView = [[UIImageView alloc] init];
    self.yyarrowImageView.contentMode = UIViewContentModeCenter;
    self.yyarrowImageView.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
    [self.yyButtonView addSubview:self.yyarrowImageView];
    [self.yyButtonView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.switchButtonView.mas_bottom).offset(14);
        make.left.equalTo(self.contentView).offset(15);
        make.right.equalTo(self.contentView).offset(-15);
        make.height.mas_equalTo(44);
    }];
    
    [self.yyButtonLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.yyButtonView);
        make.left.equalTo(self.yyButtonView).offset(15);
    }];
    
    [self.yyarrowImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.yyButtonView);
        make.right.equalTo(self.yyButtonView).offset(-15);
        make.size.mas_equalTo(CGSizeMake(20, 20));
    }];
    
    [self.yyButtonView addSubview:self.yyswitchV];
    [self.yyswitchV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.yyarrowImageView.mas_left).offset(-10);
        make.centerY.offset(0);
    }];
    
    // 切换按钮视图
    self.spButtonView = [[UIView alloc] init];
    self.spButtonView.backgroundColor = [UIColor whiteColor];
    self.spButtonView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.spButtonView];
    
    self.spButtonLabel = [[UILabel alloc] init];
    self.spButtonLabel.text = @"视频接听";
    self.spButtonLabel.font = [UIFont boldSystemFontOfSize:14];
    [self.spButtonView addSubview:self.spButtonLabel];
    
    self.sparrowImageView = [[UIImageView alloc] init];
    self.sparrowImageView.contentMode = UIViewContentModeCenter;
    self.sparrowImageView.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
    [self.spButtonView addSubview:self.sparrowImageView];
    [self.spButtonView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.yyButtonView.mas_bottom).offset(14);
        make.left.equalTo(self.contentView).offset(15);
        make.right.equalTo(self.contentView).offset(-15);
        make.height.mas_equalTo(44);
    }];
    
    [self.spButtonLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.spButtonView);
        make.left.equalTo(self.spButtonView).offset(15);
    }];
    
    [self.sparrowImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.spButtonView);
        make.right.equalTo(self.spButtonView).offset(-15);
        make.size.mas_equalTo(CGSizeMake(20, 20));
    }];
    
    [self.spButtonView addSubview:self.spswitchV];
    [self.spswitchV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.sparrowImageView.mas_left).offset(-10);
        make.centerY.offset(0);
    }];
    
}
- (UISwitch *)yyswitchV {
    if (!_yyswitchV) {
        _yyswitchV = [[UISwitch alloc] init];
//        _switchV.tintColor = GCColor_Background;
        _yyswitchV.onTintColor = GCColor_Main;
        [_yyswitchV addTarget:self action:@selector(yyswitchChange:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _yyswitchV;
}
-(void)yyswitchChange:(UISwitch *)switchV{
    UISwitch *openView = (UISwitch *)switchV;
    __weak typeof(self) weakSelf = self;
    [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [self setupData];
        }
    }] setChargeWithType:GCSettingChargeTypeRecVoice value:switchV.isOn];
}

- (UISwitch *)spswitchV {
    if (!_spswitchV) {
        _spswitchV = [[UISwitch alloc] init];
//        _switchV.tintColor = GCColor_Background;
        _spswitchV.onTintColor = GCColor_Main;
        [_spswitchV addTarget:self action:@selector(spswitchChange:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _spswitchV;
}

-(void)spswitchChange:(UISwitch *)switchV{
    UISwitch *openView = (UISwitch *)switchV;
    __weak typeof(self) weakSelf = self;
    [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [self setupData];
        }
    }] setChargeWithType:GCSettingChargeTypeRecVideo value:switchV.isOn];
}

- (void)setupInfoSectionView {
    // 智能收费说明视图
    self.infoSectionView = [[UIView alloc] init];
    self.infoSectionView.backgroundColor = [UIColor whiteColor];
    self.infoSectionView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.infoSectionView];
    
    self.infoTitleLabel = [[UILabel alloc] init];
    self.infoTitleLabel.text = @"智能收费说明";
    self.infoTitleLabel.font = [UIFont boldSystemFontOfSize:14];
    [self.infoSectionView addSubview:self.infoTitleLabel];
    
    self.infoContentLabel = [[UILabel alloc] init];
    self.infoContentLabel.text = @"1、亲密度收费体系，由用户之间亲密度数值定义收费价格，用户间的收费价格相互独立，互不影响；\n\n2、可主动选择开启切换亲密度收费&常规收费，每周切换收费体系1次，通话过程中不允许切换收费体系";
    self.infoContentLabel.textColor = [UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0];
    self.infoContentLabel.font = [UIFont systemFontOfSize:13];
    self.infoContentLabel.numberOfLines = 0;
    self.infoContentLabel.lineBreakMode = NSLineBreakByWordWrapping;
    [self.infoSectionView addSubview:self.infoContentLabel];
    
    [self.infoSectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.spButtonView.mas_bottom).offset(10);
        make.left.equalTo(self.contentView).offset(15);
        make.right.equalTo(self.contentView).offset(-15);
    }];
    
    [self.infoTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.infoSectionView).offset(15);
        make.left.equalTo(self.infoSectionView).offset(15);
        make.right.equalTo(self.infoSectionView).offset(-15);
    }];
    
    [self.infoContentLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.infoTitleLabel.mas_bottom).offset(15);
        make.left.equalTo(self.infoSectionView).offset(15);
        make.right.equalTo(self.infoSectionView).offset(-15);
        make.bottom.equalTo(self.infoSectionView).offset(-15);
    }];
}

- (void)setupPriceSectionView {
    // 价格计算规则视图
    self.priceSectionView = [[UIView alloc] init];
    self.priceSectionView.backgroundColor = [UIColor whiteColor];
    self.priceSectionView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.priceSectionView];
    
    self.priceTitleLabel = [[UILabel alloc] init];
    self.priceTitleLabel.text = @"价格计算规则";
    self.priceTitleLabel.font = [UIFont boldSystemFontOfSize:14];
    [self.priceSectionView addSubview:self.priceTitleLabel];
    
    self.priceTableView = [[UITableView alloc] init];
    self.priceTableView.delegate = self;
    self.priceTableView.dataSource = self;
    self.priceTableView.scrollEnabled = NO; // 表格不滚动，让外部ScrollView处理
    self.priceTableView.separatorStyle = UITableViewCellSeparatorStyleSingleLine;
    self.priceTableView.separatorColor = [UIColor colorWithRed:255/255.0 green:221/255.0 blue:238/255.0 alpha:1.0];
    self.priceTableView.backgroundColor = [UIColor clearColor];
    self.priceTableView.layer.cornerRadius = 8;
    self.priceTableView.clipsToBounds = YES;
    self.priceTableView.layer.borderColor = [UIColor colorWithRed:255/255.0 green:221/255.0 blue:238/255.0 alpha:1.0].CGColor;
    self.priceTableView.layer.borderWidth = 1.0;
//    self.priceTableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 0, CGFLOAT_MIN)];
    // 移除所有可能的空隙
        self.priceTableView.tableHeaderView = [[UIView alloc] initWithFrame:CGRectZero];
        self.priceTableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectZero];
        self.priceTableView.contentInset = UIEdgeInsetsZero;
        self.priceTableView.sectionHeaderHeight = 0;
        self.priceTableView.sectionFooterHeight = 0;
        self.priceTableView.estimatedSectionHeaderHeight = 0;
        self.priceTableView.estimatedSectionFooterHeight = 0;
        self.priceTableView.estimatedRowHeight = 0;
        if (@available(iOS 15.0, *)) {
            self.priceTableView.sectionHeaderTopPadding = 0;
        }
    [self.priceTableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"PriceCell"];
    [self.priceTableView registerClass:[UITableViewCell class] forCellReuseIdentifier:@"HeaderCell"];
    [self.priceSectionView addSubview:self.priceTableView];
    
    [self.priceSectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.infoSectionView.mas_bottom).offset(10);
        make.left.equalTo(self.contentView).offset(15);
        make.right.equalTo(self.contentView).offset(-15);
        make.bottom.equalTo(self.contentView).offset(-20); // 底部留出空间
    }];
    
    [self.priceTitleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.priceSectionView).offset(15);
        make.left.equalTo(self.priceSectionView).offset(15);
        make.right.equalTo(self.priceSectionView).offset(-15);
    }];
    
    // 计算表格高度（表头行高度加上数据行高度）
    CGFloat tableHeight = 64 + (self.rangeValues.count * 44);
    
    [self.priceTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.priceTitleLabel.mas_bottom).offset(15);
        make.left.equalTo(self.priceSectionView).offset(15);
        make.right.equalTo(self.priceSectionView).offset(-15);
        make.bottom.equalTo(self.priceSectionView).offset(-15);
        make.height.mas_equalTo(tableHeight); // 计算表格总高度
    }];
}

#pragma mark - Actions

- (void)backButtonTapped {
    [self.navigationController popViewControllerAnimated:YES];
}

- (void)switchButtonTapped {
    NSLog(@"点击切换至常规收费");
    // 在这里添加切换逻辑
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            [self.zhinengView setHidden:YES];
            [self.tableView setHidden:NO];
        }
    }] setChargeWithType:GCSettingChargeTypeZhineng value:1];
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (tableView != self.priceTableView) {
        return self.dataArr.count;
    }
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView != self.priceTableView) {
        return self.dataArr[section].count;
    }
    return 1 + self.rangeValues.count; // 标题行 + 数据行
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (tableView != self.priceTableView) {
        
        if (indexPath.section == 0 && indexPath.row == 0) {
            QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
            QX9_GCTitleSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCTitleSettingCell_MY7.class) forIndexPath:indexPath];
            item.titleCell = cell;
            [cell loadCellDate:item];
           
            return cell;
        }
        
        QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
        QX9_GCChargeSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChargeSettingCell_MY7.class) forIndexPath:indexPath];
        item.chargeCell = cell;
        [cell loadCellDate:item];
       
        return cell;
    }
    
    if (indexPath.row == 0) {
        // 标题行
        UITableViewCell *headerCell = [tableView dequeueReusableCellWithIdentifier:@"HeaderCell" forIndexPath:indexPath];
        headerCell.backgroundColor = [UIColor colorWithRed:255/255.0 green:240/255.0 blue:245/255.0 alpha:1.0];
        headerCell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        [self setupHeaderLabelsForCell:headerCell];
        
        return headerCell;
    } else {
        // 数据行
        UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"PriceCell" forIndexPath:indexPath];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        
        [self setupDataLabelsForCell:cell atIndex:indexPath.row - 1];
        
        return cell;
    }
}

- (void)setupHeaderLabelsForCell:(UITableViewCell *)cell {
    // 清除之前的视图
    for (UIView *subview in cell.contentView.subviews) {
        [subview removeFromSuperview];
    }
    
    // 设置粉色背景
    cell.backgroundColor = [UIColor colorWithRed:255/255.0 green:240/255.0 blue:245/255.0 alpha:1.0];
    
    // 创建列标题
    UILabel *rangeLabel = [self createLabelWithText:@"亲密度\n数值范围" font:[UIFont systemFontOfSize:13]];
    UILabel *textLabel = [self createLabelWithText:@"文字聊天\n收费限制\n(金币/条)" font:[UIFont systemFontOfSize:13]];
    UILabel *audioLabel = [self createLabelWithText:@"语音聊天\n收费限制\n(金币/分钟)" font:[UIFont systemFontOfSize:13]];
    UILabel *videoLabel = [self createLabelWithText:@"视频聊天\n收费限制\n(金币/分钟)" font:[UIFont systemFontOfSize:13]];
    
    [cell.contentView addSubview:rangeLabel];
    [cell.contentView addSubview:textLabel];
    [cell.contentView addSubview:audioLabel];
    [cell.contentView addSubview:videoLabel];
    
    // 添加垂直分割线
    [self addVerticalSeparatorAfterView:rangeLabel inCell:cell];
    [self addVerticalSeparatorAfterView:textLabel inCell:cell];
    [self addVerticalSeparatorAfterView:audioLabel inCell:cell];
    
    // 设置约束 - 采用等比例布局
    [rangeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
    }];
    
    [textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(rangeLabel.mas_right);
        make.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
    }];
    
    [audioLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(textLabel.mas_right);
        make.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
    }];
    
    [videoLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(audioLabel.mas_right);
        make.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
        make.right.equalTo(cell.contentView);
    }];
}

- (void)setupDataLabelsForCell:(UITableViewCell *)cell atIndex:(NSInteger)index {
    // 清除之前的视图
    for (UIView *subview in cell.contentView.subviews) {
        [subview removeFromSuperview];
    }
    
    // 创建数据标签
    UILabel *rangeLabel = [self createLabelWithText:self.rangeValues[index] font:[UIFont systemFontOfSize:13]];
    UILabel *textLabel = [self createLabelWithText:self.textPrices[index] font:[UIFont systemFontOfSize:13]];
    UILabel *audioLabel = [self createLabelWithText:self.audioPrices[index] font:[UIFont systemFontOfSize:13]];
    UILabel *videoLabel = [self createLabelWithText:self.videoPrices[index] font:[UIFont systemFontOfSize:13]];
    
    rangeLabel.backgroundColor = [UIColor colorWithRed:255/255.0 green:240/255.0 blue:245/255.0 alpha:1.0];
    
    [cell.contentView addSubview:rangeLabel];
    [cell.contentView addSubview:textLabel];
    [cell.contentView addSubview:audioLabel];
    [cell.contentView addSubview:videoLabel];
    
    // 添加垂直分割线
    [self addVerticalSeparatorAfterView:rangeLabel inCell:cell];
    [self addVerticalSeparatorAfterView:textLabel inCell:cell];
    [self addVerticalSeparatorAfterView:audioLabel inCell:cell];
    
    // 设置约束 - 采用等比例布局
    [rangeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
    }];
    
    [textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(rangeLabel.mas_right);
        make.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
    }];
    
    [audioLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(textLabel.mas_right);
        make.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
    }];
    
    [videoLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(audioLabel.mas_right);
        make.top.bottom.equalTo(cell.contentView);
        make.width.equalTo(cell.contentView).multipliedBy(0.25);
        make.right.equalTo(cell.contentView);
    }];
}

- (UILabel *)createLabelWithText:(NSString *)text font:(UIFont *)font {
    UILabel *label = [[UILabel alloc] init];
    label.text = text;
    label.font = font;
    label.textAlignment = NSTextAlignmentCenter;
    label.numberOfLines = 0;
    return label;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (tableView != self.priceTableView) {
        if (indexPath.section == 2 && indexPath.row == 0) {
            return 70;
        }
        return 50;
    }
    
    return indexPath.row == 0 ? 64 : 44;
}

// 添加垂直分隔线的助手方法
- (void)addVerticalSeparatorAfterView:(UIView *)view inCell:(UITableViewCell *)cell {
    UIView *separator = [[UIView alloc] init];
    separator.backgroundColor = [UIColor colorWithRed:255/255.0 green:221/255.0 blue:238/255.0 alpha:1.0]; // 粉红色
    [cell.contentView addSubview:separator];
    
    [separator mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(cell.contentView);
        make.left.equalTo(view.mas_right);
        make.width.mas_equalTo(1);
    }];
}
///智能

#pragma mark- setupData

/// 载入数据
- (void)setupData {
    
    __weak typeof(self) weakSelf = self;
    // 每次都从网络获取
    MWCache.userSetting.isUpdateSuccess = NO;
    //获取现有配置
    [[[self.api makeDataClass:[GCSettingModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            
            GCSettingModel * setting = response.data;
            GCChargeSettingModel * chargeSetting = setting.charge;
            
            [weakSelf setCellDataWithSetting:chargeSetting];
        }
    }] getUserSetting];
 
}

- (void)setCellDataWithSetting:(GCChargeSettingModel *)setting {
    
    [self.dataArr removeAllObjects];
    
    __weak typeof(self) weakSelf = self;
    
    QX9_GCSettingCellItemModel_MY7 *  tt = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:[NSString stringWithFormat:@"当前使用常规收费 (本周剩余切换次数: %d)",self.chargeRulesModel.lave]];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0]
                             range:NSMakeRange(0, 8)];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:255/255.0 green:102/255.0 blue:153/255.0 alpha:1.0]
                             range:NSMakeRange(8, attributedString.length - 8)];
    tt.attr = attributedString;
    [self.dataArr addObject:@[tt]];
    
    
    QX9_GCSettingCellItemModel_MY7 *  zhinengItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    zhinengItem.title = @"点击切换至智能收费";
    zhinengItem.content = @"";
    __weak typeof(zhinengItem) weakZhinengItem = zhinengItem;
    [zhinengItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {

        [[self.api makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                [self.zhinengView setHidden:NO];
                [self.tableView setHidden:YES];
            }
        }] setChargeWithType:GCSettingChargeTypeZhineng value:2];
        
    }];
    
    [self.dataArr addObject:@[zhinengItem]];
    
    QX9_GCSettingCellItemModel_MY7 *  msgPriceItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    msgPriceItem.title = @"消息价格";
    msgPriceItem.imageName = @"charge_message_price_icon";
    msgPriceItem.content = setting.msgCoin == 0 ? @"免费" : [NSString stringWithFormat:@"%d金币/条",setting.msgCoin/100];
    __weak typeof(msgPriceItem) weakMsgPriceItem = msgPriceItem;
    [msgPriceItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {

        [weakSelf priceItemDidSelectHandler:weakMsgPriceItem setting:setting type:GCSettingChargeTypeMsgCoin];
    }];
    [self.dataArr addObject:@[msgPriceItem]];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  voiceRecItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    voiceRecItem.title = @"语音接听";
    voiceRecItem.isOn = setting.recvVoice;
    [self.yyswitchV setOn:setting.recvVoice];
    voiceRecItem.imageName = @"charge_voice_accept_icon";
    [voiceRecItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
    
        UISwitch *openView = (UISwitch *)switchV;
        
        [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
               // switchV.on = isOn;
                openView.on = isOn;
                self.yyswitchV.on = isOn;
            }
        }] setChargeWithType:GCSettingChargeTypeRecVoice value:isOn];
        
    }];
    QX9_GCSettingCellItemModel_MY7 *  voicePriceItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    voicePriceItem.title = @"语音价格设置";
    voicePriceItem.content = setting.voiceCoin == 0 ? @"免费" : [NSString stringWithFormat:@"%d金币/分钟",setting.voiceCoin/100];
    voicePriceItem.imageName = @"charge_voice_price_icon";
    __weak typeof(voicePriceItem) weakVoicePriceItem = voicePriceItem;
    [voicePriceItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
        
        [weakSelf priceItemDidSelectHandler:weakVoicePriceItem setting:setting type:GCSettingChargeTypeVoiceCoin];
    }];
    [self.dataArr addObject:@[voiceRecItem,voicePriceItem]];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  meetRecItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    meetRecItem.title = @"视频接听";
    meetRecItem.isOn = setting.recvVideo;
    [self.spswitchV setOn:setting.recvVideo];
    meetRecItem.imageName = @"charge_video_accept_icon";
    [meetRecItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        
        UISwitch *openView = (UISwitch *)switchV;
        
        [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
            if (response.isSuccess) {
                openView.on = isOn;
                self.spswitchV.on = isOn;
            }
        }] setChargeWithType:GCSettingChargeTypeRecVideo value:isOn];
        
    }];
    
    QX9_GCSettingCellItemModel_MY7 *  meetPriceItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    meetPriceItem.title = @"视频价格设置";
    meetPriceItem.content = setting.videoCoin == 0 ? @"免费": [NSString stringWithFormat:@"%d金币/分钟",setting.videoCoin/100];
    meetPriceItem.imageName = @"charge_video_price_icon";
    __weak typeof(meetPriceItem) weakMeetPriceItem = meetPriceItem;
    [meetPriceItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
        [weakSelf priceItemDidSelectHandler:weakMeetPriceItem setting:setting type:GCSettingChargeTypeVideoCoin];
        
    }];
    
    
    QX9_GCSettingCellItemModel_MY7 *priceDesItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    
    priceDesItem.title = @"查看价格等级";
    
   
    [priceDesItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
    
        [weakSelf pushLevelInfo];
    }];
    
//    [self.dataArr addObject:@[meetRecItem,meetPriceItem,priceDesItem]];
    [self.dataArr addObject:@[meetRecItem,meetPriceItem]];

    [self.tableView reloadData];
}

- (void)priceItemDidSelectHandler:(QX9_GCSettingCellItemModel_MY7 *)priceitem setting:(GCChargeSettingModel *)setting type:(GCSettingChargeType)type {
    __weak typeof(self) weakSelf = self;
    __weak typeof(priceitem) weakPriceitem = priceitem;
    [self getChargeSettingListReq:^(QX9_GCChargeRuleModel_MY7 *rules) {
        
        //收费项目 coin/100显示
        QX9_GCChargeRuleModel_MY7 * rulesNew = [QX9_GCChargeRuleModel_MY7 yy_modelWithJSON:[rules yy_modelToJSONString]];
        
        if (rulesNew == nil) {
            return;
        }
        
        //获取对应的显示数据
        NSPredicate * pre;

        QX9_GCPickerView_MY7 * picker = [QX9_GCPickerView_MY7 showInViewC:weakSelf withType:GCPickerViewTypeCus];
        
        NSArray <GCChargeRuleItem *> * arr;
        if (type == GCSettingChargeTypeMsgCoin) {
            [picker setTitle:@"消息价格设置"];
            arr = [NSArray arrayWithArray:rulesNew.msg];
            pre = [NSPredicate predicateWithFormat:@"coin = %d",setting.msgCoin];
            
        } else if (type == GCSettingChargeTypeVoiceCoin) {
            [picker setTitle:@"语音价格设置"];
            arr = [NSArray arrayWithArray:rulesNew.voice];
            pre = [NSPredicate predicateWithFormat:@"coin = %d",setting.voiceCoin];

        } else if (type == GCSettingChargeTypeVideoCoin) {
            [picker setTitle:@"视频价格设置"];
            arr = [NSArray arrayWithArray:rulesNew.video];
            pre = [NSPredicate predicateWithFormat:@"coin = %d",setting.videoCoin];
        } else {
            return;
        }
        
        if(arr.count <= 0){
            MWToast.show(@"无法获取参数");
            return;
        }
        
        picker.sureDismiss = NO;
        __weak typeof(picker) weakPicker = picker;
        [picker setCusPickerDataArr:[arr yy_modelToJSONObject] showKeyName:@"desc" unit:nil];
        
        NSArray * result = [arr filteredArrayUsingPredicate:pre];
        GCChargeRuleItem * currSel =nil;
        if (result.count) {
            currSel = [result firstObject];
            [picker setCusPickerCurrData:currSel];
        }
        
        [picker setCusPickCompleteBlk:^(NSString * _Nonnull str, id  _Nonnull data) {
            
            GCChargeRuleItem *item = [GCChargeRuleItem yy_modelWithJSON:data];
            if (currSel && item.ruleId == currSel.ruleId) {
                //设置没改变，不重新设置
                [weakPicker dismiss];
                return;
            }
            
            [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
                
                if (response.isSuccess) {
                    
                    
                    if (type == GCSettingChargeTypeMsgCoin) {
                        setting.msgCoin = item.coin;
                        [weakPriceitem setContent:item.coin == 0 ? @"免费" : [NSString stringWithFormat:@"%d金币/条",item.coin/100]];
                    } else if (type == GCSettingChargeTypeVoiceCoin) {
                        setting.voiceCoin = item.coin;
                        
                        [weakPriceitem setContent:item.coin == 0 ? @"免费" : [NSString stringWithFormat:@"%d金币/分钟",item.coin/100]];
                        
                    } else if (type == GCSettingChargeTypeVideoCoin) {
                        setting.videoCoin = item.coin;
                        
                        [weakPriceitem setContent:item.coin == 0 ? @"免费" : [NSString stringWithFormat:@"%d金币/分钟",item.coin/100]];
                    }
                    [weakPicker dismiss];
                } else {
                    MWToast.showMsg(response.msg);
                    //设置失败，滚动到能设置最大的
                    if (type == GCSettingChargeTypeMsgCoin) {
                        
                        [weakSelf setMaxCanSetItemWithRules:rules.msg picker:weakPicker];
                    } else if (type == GCSettingChargeTypeVoiceCoin) {
                       
                        [weakSelf setMaxCanSetItemWithRules:rules.voice picker:weakPicker];
                    } else if (type == GCSettingChargeTypeVideoCoin) {
                        
                        [weakSelf setMaxCanSetItemWithRules:rules.video picker:weakPicker];
                    }
                    
                }
            }] setChargeWithType:type value:item.coin];
            
        }];

        
        
    }];
}

/// 设置能设置的最大值
/// @param rulsArr 数组
/// @param picker 选择器
- (void)setMaxCanSetItemWithRules:(NSArray <GCChargeRuleItem *> *)rulsArr picker:(QX9_GCPickerView_MY7 *)picker {
    int charmLevel = MWCache.user.charm.level;
    GCChargeRuleItem * maxItem = nil;
    for (GCChargeRuleItem * item in rulsArr) {
        if (item.level <= charmLevel && maxItem.level <= item.level) {
            maxItem = item;
        }
    }
    if (maxItem) {
        [picker setCusPickerCurrData:maxItem];
    }
}

//获取配置项 收费金额项
- (void)getChargeSettingListReq:(void(^)(QX9_GCChargeRuleModel_MY7 * rules))blk {
    
    if (self.chargeRulesModel) {
        !blk?:blk(self.chargeRulesModel);
        return;
    }
    
    __weak typeof(self) weakSelf = self;
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeDataClass:[QX9_GCChargeRuleModel_MY7 class]] makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            QX9_GCChargeRuleModel_MY7 * rules = response.data;
            weakSelf.chargeRulesModel = rules;
            !blk?:blk(rules);
        } else {
            !blk?:blk(nil);
        }
    }] getChargeSettingList];
}

#pragma mark- initUI

/// 载入UI
- (void)setupUI {
    
    [self initNavigationItemWithTitle:@"收费设置" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
   // _tableView.estimatedRowHeight = 60;
   // _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
    
    [_tableView registerClass:QX9_GCChargeSettingCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChargeSettingCell_MY7.class)];
    [_tableView registerClass:QX9_GCTitleSettingCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCTitleSettingCell_MY7.class)];
}


- (void)setUpFooterView
{
    //tableViewFooter
    UIView * footerView = [UIView new];
    footerView.backgroundColor = [UIColor clearColor];
    
    /*
    UIImageView *iconImgV = UIImageView.new;
    iconImgV.image = [GCMineModuleService imageNamed:@"recharge_set"];
    [footerView addSubview:iconImgV];
    
    CGFloat imgW = Screen_W - 16*2;
    CGFloat imgH = imgW * 0.42;
    
    [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(10);
        make.centerX.equalTo(footerView.mas_centerX);
        make.width.mas_equalTo(imgW);
        make.height.equalTo(@(imgH));
       // make.left.offset(16);
       // make.right.offset(-16);
    }];*/
    
   // NSString *priceStr = self.levelInfoItem.open ? @"查看价格等级" : @"";
    NSString * priceStr = @"";
    NSString *allString = [NSString stringWithFormat:@"收费设置说明： \n\n1、当周视频时长达到条件即可对应优质等级；。\n\n2、优质等级越高，可设置的视频收费价格越高； %@\n\n3、每周日24点清算本周视频通话时长；\n\n\n例如：第一周您若达到700分钟通话，将在通话500分钟时就升级为S6，第二周将依据上一周的视频分钟结算，保留您等级S6。但如第二周周日结算发现您第二周的时长落到S1等级，则第三周您将降级至S1，但在第三周您通话时长又涨回S6等级，则立即升为S6。   \n\n",priceStr];
    
    QX9_GCLinkLabel_MY7 * linkLab = [QX9_GCLinkLabel_MY7 shareInstanceWithFont:GCFont_Regular(12) linkFont:GCFont_Regular(12) textColor:[UIColor colorWithHexString:@"#999999"] textLinkColor:GCColor_Red];
    WeakSelf(self);
    [linkLab setText:allString linkStr:priceStr hightTapAction:^(UIView * _Nonnull containerView, NSAttributedString * _Nonnull text, NSRange range, CGRect rect) {
        
        //如何提升魅力
//        NSLog(@"点击了- %@",text);
        /*
        QX9_GCCharmViewController_MY7 * vc = [[QX9_GCCharmViewController_MY7 alloc] init];
        GCUserDetailModel * detailUser = [GCUserDetailModel new];
        detailUser.user = MWCache.user;
        [vc setUserInfo:detailUser];
        [weakself.navigationController pushViewController:vc animated:YES];*/
        [weakself pushLevelInfo];
        
    }];
    [footerView addSubview:linkLab];
    [linkLab mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(iconImgV.mas_bottom).offset(10);
        make.top.offset(10);
        make.width.mas_equalTo(Screen_W - 16*2);
        make.left.offset(16);
        make.right.offset(-16);
        make.bottom.offset(-10);
    }];
    CGFloat height = [footerView systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = footerView.frame;
    frame.size.height = height;
    frame.size.width = width;
    footerView.frame = frame;

    
    _tableView.tableFooterView = footerView;
}

#pragma mark -TableView DataSource

#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if (tableView != self.priceTableView) {
        if (section == 0) {
            return 10;
        }
    }
    return CGFLOAT_MIN;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [[UIView alloc] init];
}


- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- Event

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}


#pragma mark - 音视频开始的停止，退出页面
- (void)rtcCallStart {
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.25 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.navigationController popViewControllerAnimated:NO];
    });
}


#pragma mark - 获取等级收费信息
- (void)getLevelPriceInfo
{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeDataClass:QX9_GCLevelInfoItem_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {

        if(response.isSuccess){
            weakself.levelInfoItem = (QX9_GCLevelInfoItem_MY7 *)response.data;
        }
        
        [weakself setUpFooterView];
        
    }]getLevelPriceInfo] ;
}


- (void)pushLevelInfo
{
    NSString *url =  [NSString stringWithFormat:@"%@%@",GCBaseH5Url,self.levelInfoItem.jump_url];
    
    UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:url];
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}
@end

