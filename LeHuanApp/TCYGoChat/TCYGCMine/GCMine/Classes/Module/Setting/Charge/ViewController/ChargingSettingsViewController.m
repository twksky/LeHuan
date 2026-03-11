#import "ChargingSettingsViewController.h"
#import "Masonry.h"

@interface ChargingSettingsViewController () <UITableViewDelegate, UITableViewDataSource>

@property (nonatomic, strong) UIScrollView *scrollView;
@property (nonatomic, strong) UIView *contentView;
@property (nonatomic, strong) UIView *currentPlanView;
@property (nonatomic, strong) UILabel *currentPlanLabel;
@property (nonatomic, strong) UIView *switchButtonView;
@property (nonatomic, strong) UILabel *switchButtonLabel;
@property (nonatomic, strong) UIImageView *arrowImageView;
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

@implementation ChargingSettingsViewController

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = [UIColor colorWithRed:245/255.0 green:245/255.0 blue:245/255.0 alpha:1.0];
    
    [self setupNavigationBar];
    [self setupDataSource];
    [self setupScrollView];
    [self setupCurrentPlanView];
    [self setupSwitchButtonView];
    [self setupInfoSectionView];
    [self setupPriceSectionView];
}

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

- (void)setupNavigationBar {
    self.title = @"收费设置";
    self.navigationController.navigationBar.tintColor = [UIColor blackColor];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithImage:[UIImage imageNamed:@"back_icon"]
                                                                              style:UIBarButtonItemStylePlain
                                                                             target:self
                                                                             action:@selector(backButtonTapped)];
}

- (void)setupDataSource {
    self.rangeValues = @[@"0≤X<10", @"10≤X<100", @"100≤X<1000", @"1000≤X<10000", @"10000≤X<9999999"];
    self.textPrices = @[@"3", @"5", @"7", @"9", @"10"];
    self.audioPrices = @[@"20", @"40", @"60", @"80", @"100"];
    self.videoPrices = @[@"30", @"60", @"90", @"120", @"150"];
}

- (void)setupScrollView {
    // 添加 ScrollView 作为主容器
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.showsVerticalScrollIndicator = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.alwaysBounceVertical = YES;
    [self.view addSubview:self.scrollView];
    
    // 添加内容视图作为所有元素的容器
    self.contentView = [[UIView alloc] init];
    [self.scrollView addSubview:self.contentView];
    
    // 设置 ScrollView 约束
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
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
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:@"当前使用智能收费 (本周剩余切换次数: X)"];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0]
                             range:NSMakeRange(0, 7)];
    [attributedString addAttribute:NSForegroundColorAttributeName
                             value:[UIColor colorWithRed:255/255.0 green:102/255.0 blue:153/255.0 alpha:1.0]
                             range:NSMakeRange(7, attributedString.length - 7)];
    self.currentPlanLabel.attributedText = attributedString;
    self.currentPlanLabel.font = [UIFont systemFontOfSize:15];
    [self.currentPlanView addSubview:self.currentPlanLabel];
    
    [self.currentPlanView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView);
        make.left.right.equalTo(self.contentView);
        make.height.mas_equalTo(50);
    }];
    
    [self.currentPlanLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.currentPlanView);
        make.left.equalTo(self.currentPlanView).offset(15);
        make.right.equalTo(self.currentPlanView).offset(-15);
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
    self.switchButtonLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.switchButtonView addSubview:self.switchButtonLabel];
    
    self.arrowImageView = [[UIImageView alloc] init];
    self.arrowImageView.contentMode = UIViewContentModeCenter;
    // 使用一个简单的 > 符号作为箭头，实际项目中应该用图片
    UILabel *arrowLabel = [[UILabel alloc] init];
    arrowLabel.text = @">";
    arrowLabel.textColor = [UIColor lightGrayColor];
    arrowLabel.font = [UIFont systemFontOfSize:20];
    [self.arrowImageView addSubview:arrowLabel];
    [arrowLabel sizeToFit];
    self.arrowImageView.bounds = arrowLabel.bounds;
    [self.switchButtonView addSubview:self.arrowImageView];
    
    [self.switchButtonView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.currentPlanView.mas_bottom).offset(10);
        make.left.equalTo(self.contentView).offset(15);
        make.right.equalTo(self.contentView).offset(-15);
        make.height.mas_equalTo(50);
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
}

- (void)setupInfoSectionView {
    // 智能收费说明视图
    self.infoSectionView = [[UIView alloc] init];
    self.infoSectionView.backgroundColor = [UIColor whiteColor];
    self.infoSectionView.layer.cornerRadius = 8;
    [self.contentView addSubview:self.infoSectionView];
    
    self.infoTitleLabel = [[UILabel alloc] init];
    self.infoTitleLabel.text = @"智能收费说明";
    self.infoTitleLabel.font = [UIFont boldSystemFontOfSize:16];
    [self.infoSectionView addSubview:self.infoTitleLabel];
    
    self.infoContentLabel = [[UILabel alloc] init];
    self.infoContentLabel.text = @"1、亲密度收费体系，由用户之间亲密度数值定义收费价格，用户间的收费价格相互独立，互不影响；\n\n2、可主动选择开启切换亲密度收费&常规收费，每周切换收费体系1次，通话过程中不允许切换收费体系";
    self.infoContentLabel.textColor = [UIColor colorWithRed:102/255.0 green:102/255.0 blue:102/255.0 alpha:1.0];
    self.infoContentLabel.font = [UIFont systemFontOfSize:15];
    self.infoContentLabel.numberOfLines = 0;
    self.infoContentLabel.lineBreakMode = NSLineBreakByWordWrapping;
    [self.infoSectionView addSubview:self.infoContentLabel];
    
    [self.infoSectionView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.switchButtonView.mas_bottom).offset(10);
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
    self.priceTitleLabel.font = [UIFont boldSystemFontOfSize:16];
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
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return 1 + self.rangeValues.count; // 标题行 + 数据行
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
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
    UILabel *rangeLabel = [self createLabelWithText:@"亲密度\n数值范围" font:[UIFont systemFontOfSize:14]];
    UILabel *textLabel = [self createLabelWithText:@"文字聊天\n收费限制\n(金币/条)" font:[UIFont systemFontOfSize:14]];
    UILabel *audioLabel = [self createLabelWithText:@"语音聊天\n收费限制\n(金币/分钟)" font:[UIFont systemFontOfSize:14]];
    UILabel *videoLabel = [self createLabelWithText:@"视频聊天\n收费限制\n(金币/分钟)" font:[UIFont systemFontOfSize:14]];
    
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
    UILabel *rangeLabel = [self createLabelWithText:self.rangeValues[index] font:[UIFont systemFontOfSize:14]];
    UILabel *textLabel = [self createLabelWithText:self.textPrices[index] font:[UIFont systemFontOfSize:14]];
    UILabel *audioLabel = [self createLabelWithText:self.audioPrices[index] font:[UIFont systemFontOfSize:14]];
    UILabel *videoLabel = [self createLabelWithText:self.videoPrices[index] font:[UIFont systemFontOfSize:14]];
    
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

@end
