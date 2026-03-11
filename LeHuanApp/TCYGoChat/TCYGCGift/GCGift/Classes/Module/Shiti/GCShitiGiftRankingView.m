//
//  GCShitiGiftRankingView.m
//  GCGift
//
//  Created on 2024.
//  排行榜视图实现
//

#import "GCShitiGiftRankingView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import <SDWebImage/SDWebImage.h>
#import "GCShitiGiftRankingHelper.h"
#import "GCShitiGiftRankModel.h"

@interface GCShitiGiftRankingView () <UIScrollViewDelegate, UITableViewDataSource, UITableViewDelegate>

/// 日榜/月榜切换容器
@property (nonatomic, strong) UIView *rankingTypeContainerView;

/// 日榜按钮
@property (nonatomic, strong) UIButton *dayRankingButton;

/// 月榜按钮
@property (nonatomic, strong) UIButton *monthRankingButton;

/// 规则按钮
@property (nonatomic, strong) UIButton *rulesButton;

/// 滚动视图（用于切换日榜和月榜）
@property (nonatomic, strong) UIScrollView *scrollView;

/// 日榜内容视图
@property (nonatomic, strong) UIView *dayRankingContentView;

/// 月榜内容视图
@property (nonatomic, strong) UIView *monthRankingContentView;

/// 前三名容器（日榜）
@property (nonatomic, strong) UIView *dayTopThreeContainer;

/// 前三名容器（月榜）
@property (nonatomic, strong) UIView *monthTopThreeContainer;

/// 列表视图（日榜，显示4-6名）
@property (nonatomic, strong) UITableView *dayRankingTableView;

/// 列表视图（月榜，显示4-6名）
@property (nonatomic, strong) UITableView *monthRankingTableView;

/// "我的"排名视图（日榜，固定在底部）
@property (nonatomic, strong) UIView *dayMyRankingView;

/// "我的"排名视图（月榜，固定在底部）
@property (nonatomic, strong) UIView *monthMyRankingView;

@end

@implementation GCShitiGiftRankingView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.currentRankingType = GCShitiGiftRankingTypeDay;
        [self setupSubviews];
    }
    return self;
}

#pragma mark - Setup

- (void)setupSubviews {
    self.backgroundColor = [UIColor whiteColor];
    
    // 设置日榜/月榜切换
    [self setupRankingTypeContainer];
    
    // 设置滚动视图
    [self setupScrollView];
    
    // 设置日榜视图
    [self setupDayRankingView];
    
    // 设置月榜视图
    [self setupMonthRankingView];
}

- (void)setupRankingTypeContainer {
    self.rankingTypeContainerView = [[UIView alloc] init];
    self.rankingTypeContainerView.backgroundColor = [UIColor whiteColor];
    [self addSubview:self.rankingTypeContainerView];
    
    [self.rankingTypeContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self);
        make.height.mas_equalTo(36); // 减少高度，使间距更紧凑
    }];
    
    // Switch样式的容器（带描边）
    UIView *switchContainer = [[UIView alloc] init];
    switchContainer.backgroundColor = [UIColor colorWithRed:0xFB/255.0 green:0xE7/255.0 blue:0xC0/255.0 alpha:1.0]; // #FBE7C0
    switchContainer.layer.cornerRadius = 15;
    switchContainer.layer.borderWidth = 1.0;
    switchContainer.layer.borderColor = [UIColor colorWithRed:0xFB/255.0 green:0xE7/255.0 blue:0xC0/255.0 alpha:1.0].CGColor; // 描边颜色与背景色相同
    switchContainer.clipsToBounds = NO; // 允许描边显示
    [self.rankingTypeContainerView addSubview:switchContainer];
    
    [switchContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.rankingTypeContainerView);
        make.centerY.equalTo(self.rankingTypeContainerView);
        make.width.mas_equalTo(140); // 增加20：120 -> 140
        make.height.mas_equalTo(30);
    }];
    
    // 日榜按钮
    self.dayRankingButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.dayRankingButton setTitle:@"周榜" forState:UIControlStateNormal];
    [self.dayRankingButton setTitleColor:[UIColor colorWithRed:0x69/255.0 green:0x3D/255.0 blue:0x22/255.0 alpha:1.0] forState:UIControlStateNormal]; // #693D22
    self.dayRankingButton.titleLabel.font = GCFont_Regular(12);
    [self.dayRankingButton addTarget:self action:@selector(dayRankingButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    self.dayRankingButton.layer.cornerRadius = 15;
    self.dayRankingButton.clipsToBounds = YES;
    [switchContainer addSubview:self.dayRankingButton];
    
    [self.dayRankingButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.bottom.equalTo(switchContainer);
        make.width.equalTo(switchContainer).multipliedBy(0.5);
    }];
    
    // 月榜按钮
    self.monthRankingButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.monthRankingButton setTitle:@"月榜" forState:UIControlStateNormal];
    [self.monthRankingButton setTitleColor:[UIColor colorWithRed:0x69/255.0 green:0x3D/255.0 blue:0x22/255.0 alpha:1.0] forState:UIControlStateNormal]; // #693D22
    self.monthRankingButton.titleLabel.font = GCFont_Regular(12);
    [self.monthRankingButton addTarget:self action:@selector(monthRankingButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    self.monthRankingButton.layer.cornerRadius = 15;
    self.monthRankingButton.clipsToBounds = YES;
    [switchContainer addSubview:self.monthRankingButton];
    
    [self.monthRankingButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.top.bottom.equalTo(switchContainer);
        make.width.equalTo(switchContainer).multipliedBy(0.5);
    }];
    
    // 规则按钮（图标+文字）
    self.rulesButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.rulesButton setImage:[GCGiftModuleService imageNamed:@"paihangbang_icon_rankingrule"] forState:UIControlStateNormal];
    [self.rulesButton setTitle:@"规则" forState:UIControlStateNormal];
    [self.rulesButton setTitleColor:[UIColor blackColor] forState:UIControlStateNormal];
    self.rulesButton.titleLabel.font = GCFont_Regular(12);
    [self.rulesButton addTarget:self action:@selector(rulesButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    
    // 设置图标和文字的间距
    self.rulesButton.imageEdgeInsets = UIEdgeInsetsMake(0, 0, 0, 4);
    self.rulesButton.titleEdgeInsets = UIEdgeInsetsMake(0, 4, 0, 0);
    self.rulesButton.contentHorizontalAlignment = UIControlContentHorizontalAlignmentRight;
    
    [self.rankingTypeContainerView addSubview:self.rulesButton];
    
    [self.rulesButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rankingTypeContainerView).offset(-20);
        make.centerY.equalTo(self.rankingTypeContainerView);
        make.height.mas_equalTo(24);
        make.width.mas_greaterThanOrEqualTo(50); // 增加宽度，确保文字显示完整
    }];
    
    // 更新按钮状态
    [self updateRankingTypeAppearance];
}

- (void)setupScrollView {
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.delegate = self;
    self.scrollView.pagingEnabled = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.bounces = NO;
    self.scrollView.backgroundColor = [UIColor whiteColor];
    [self addSubview:self.scrollView];
    
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.rankingTypeContainerView.mas_bottom);
        make.left.right.bottom.equalTo(self);
    }];
    
    // 设置 contentSize（在布局完成后更新）
    dispatch_async(dispatch_get_main_queue(), ^{
        [self updateScrollViewContentSize];
    });
}

- (void)updateScrollViewContentSize {
    [self layoutIfNeeded];
    CGFloat width = CGRectGetWidth(self.bounds);
    if (width > 0) {
        self.scrollView.contentSize = CGSizeMake(width * 2, 0);
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self updateScrollViewContentSize];
}

- (void)setupDayRankingView {
    self.dayRankingContentView = [[UIView alloc] init];
    self.dayRankingContentView.backgroundColor = [UIColor whiteColor];
    [self.scrollView addSubview:self.dayRankingContentView];
    
    [self.dayRankingContentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(self.scrollView);
        make.left.equalTo(self.scrollView);
        make.width.equalTo(self);
        make.height.equalTo(self.scrollView);
    }];
    
    // 前三名容器
    self.dayTopThreeContainer = [[UIView alloc] init];
    self.dayTopThreeContainer.backgroundColor = [UIColor clearColor];
    [self.dayRankingContentView addSubview:self.dayTopThreeContainer];
    
    [self.dayTopThreeContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.dayRankingContentView);
        make.height.mas_equalTo(180); // 减少高度，使间距更紧凑
    }];
    
    // 列表视图（只显示4-6名，不包含"我的"）
    self.dayRankingTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.dayRankingTableView.dataSource = self;
    self.dayRankingTableView.delegate = self;
    self.dayRankingTableView.backgroundColor = [UIColor whiteColor];
    self.dayRankingTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.dayRankingTableView.showsVerticalScrollIndicator = NO;
    self.dayRankingTableView.tag = 100; // 用于区分日榜和月榜
    [self.dayRankingContentView addSubview:self.dayRankingTableView];
    
    // "我的"排名视图（固定在底部）
    self.dayMyRankingView = [[UIView alloc] init];
    self.dayMyRankingView.backgroundColor = [UIColor whiteColor];
    [self.dayRankingContentView addSubview:self.dayMyRankingView];
    
    [self.dayMyRankingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.dayRankingContentView);
        make.height.mas_equalTo(80);
    }];
    
    [self.dayRankingTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.dayTopThreeContainer.mas_bottom).offset(-10); // 减少间距
        make.left.right.equalTo(self.dayRankingContentView);
        make.bottom.equalTo(self.dayMyRankingView.mas_top);
    }];
    [self.dayRankingTableView attachRefreshHeaderBlock:^{
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_BackRealGiftPicture object:nil];
    }];
}

- (void)setupMonthRankingView {
    self.monthRankingContentView = [[UIView alloc] init];
    self.monthRankingContentView.backgroundColor = [UIColor whiteColor];
    [self.scrollView addSubview:self.monthRankingContentView];
    
    [self.monthRankingContentView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(self.scrollView);
        make.left.equalTo(self.dayRankingContentView.mas_right);
        make.right.equalTo(self.scrollView);
        make.width.equalTo(self);
        make.height.equalTo(self.scrollView);
    }];
    
    // 前三名容器
    self.monthTopThreeContainer = [[UIView alloc] init];
    self.monthTopThreeContainer.backgroundColor = [UIColor clearColor];
    [self.monthRankingContentView addSubview:self.monthTopThreeContainer];
    
    [self.monthTopThreeContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.monthRankingContentView);
        make.height.mas_equalTo(180); // 减少高度，使间距更紧凑
    }];
    
    // 列表视图（只显示4-6名，不包含"我的"）
    self.monthRankingTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.monthRankingTableView.dataSource = self;
    self.monthRankingTableView.delegate = self;
    self.monthRankingTableView.backgroundColor = [UIColor whiteColor];
    self.monthRankingTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.monthRankingTableView.showsVerticalScrollIndicator = NO;
    self.monthRankingTableView.tag = 200; // 用于区分日榜和月榜
    [self.monthRankingContentView addSubview:self.monthRankingTableView];
    
    // "我的"排名视图（固定在底部）
    self.monthMyRankingView = [[UIView alloc] init];
    self.monthMyRankingView.backgroundColor = [UIColor whiteColor];
    [self.monthRankingContentView addSubview:self.monthMyRankingView];
    
    [self.monthMyRankingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.equalTo(self.monthRankingContentView);
        make.height.mas_equalTo(80);
    }];
    
    [self.monthRankingTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.monthTopThreeContainer.mas_bottom).offset(-10); // 减少间距
        make.left.right.equalTo(self.monthRankingContentView);
        make.bottom.equalTo(self.monthMyRankingView.mas_top);
    }];
    [self.monthRankingTableView attachRefreshHeaderBlock:^{
        [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_BackRealGiftPicture object:nil];
    }];
}

#pragma mark - Public Methods

- (void)reloadData {
    [self.monthRankingTableView.mj_header endRefreshing];
    [self.dayRankingTableView.mj_header endRefreshing];
    [self reloadTopThreeForType:self.currentRankingType];
    [self reloadTableViewForType:self.currentRankingType];
    [self reloadMyRankingViewForType:self.currentRankingType];
}

#pragma mark - Private Methods

- (void)updateRankingTypeAppearance {
    BOOL isDay = (self.currentRankingType == GCShitiGiftRankingTypeDay);
    
    // Switch效果：选中项有白色背景，未选中项透明，文字颜色都是#693D22
    UIColor *textColor = [UIColor colorWithRed:0x69/255.0 green:0x3D/255.0 blue:0x22/255.0 alpha:1.0]; // #693D22
    
    if (isDay) {
        self.dayRankingButton.titleLabel.font = GCFont_Medium(12);
        self.monthRankingButton.titleLabel.font = GCFont_Regular(12);
        [self.dayRankingButton setTitleColor:textColor forState:UIControlStateNormal];
        [self.monthRankingButton setTitleColor:textColor forState:UIControlStateNormal];
        self.dayRankingButton.backgroundColor = [UIColor whiteColor];
        self.monthRankingButton.backgroundColor = [UIColor clearColor];
    } else {
        self.monthRankingButton.titleLabel.font = GCFont_Medium(12);
        self.dayRankingButton.titleLabel.font = GCFont_Regular(12);
        [self.monthRankingButton setTitleColor:textColor forState:UIControlStateNormal];
        [self.dayRankingButton setTitleColor:textColor forState:UIControlStateNormal];
        self.monthRankingButton.backgroundColor = [UIColor whiteColor];
        self.dayRankingButton.backgroundColor = [UIColor clearColor];
    }
    
    // 更新圆角
    self.dayRankingButton.layer.cornerRadius = 15;
    self.monthRankingButton.layer.cornerRadius = 15;
    self.dayRankingButton.clipsToBounds = YES;
    self.monthRankingButton.clipsToBounds = YES;
}

- (void)reloadTopThreeForType:(GCShitiGiftRankingType)type {
    UIView *container = (type == GCShitiGiftRankingTypeDay) ? self.dayTopThreeContainer : self.monthTopThreeContainer;
    NSArray<GCShitiGiftRankModel *> *rankList = (type == GCShitiGiftRankingTypeDay) ? self.weekRankList : self.monthRankList;
    
    // 清除之前的子视图
    [container.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    GCShitiGiftRankModel *first = nil;
    GCShitiGiftRankModel *second = nil;
    GCShitiGiftRankModel *third = nil;
    
    if (rankList.count == 1) {
        first = rankList[0];
    }
    
    if (rankList.count == 2) {
        first = rankList[0];
        second = rankList[1];
    }
    
    if (rankList.count >= 3) {
        first = rankList[0];
        second = rankList[1];
        third = rankList[2];
    }
    // 获取前三名
    
    // 使用辅助类创建前三名视图
    [GCShitiGiftRankingHelper setupTopThreeRankingViewInContainer:container
                                                          firstRank:first
                                                         secondRank:second
                                                          thirdRank:third];
}

- (void)reloadTableViewForType:(GCShitiGiftRankingType)type {
    UITableView *tableView = (type == GCShitiGiftRankingTypeDay) ? self.dayRankingTableView : self.monthRankingTableView;
    [tableView reloadData];
}

- (void)reloadMyRankingViewForType:(GCShitiGiftRankingType)type {
    UIView *myRankingView = (type == GCShitiGiftRankingTypeDay) ? self.dayMyRankingView : self.monthMyRankingView;
    GCShitiGiftRankModel *myRank = (type == GCShitiGiftRankingTypeDay) ? self.myWeekRank : self.myMonthRank;
    
    // 清除之前的子视图
    [myRankingView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    if (myRank) {
        UIView *rankView = [GCShitiGiftRankingHelper createMyRankingViewWithModel:myRank];
        [myRankingView addSubview:rankView];
        
        [rankView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(myRankingView).insets(UIEdgeInsetsMake(8, 0, 0, 0));
        }];
    }
}

#pragma mark - Actions

- (void)dayRankingButtonTapped:(UIButton *)sender {
    if (self.currentRankingType == GCShitiGiftRankingTypeDay) {
        return;
    }
    [self switchToRankingType:GCShitiGiftRankingTypeDay animated:YES];
}

- (void)monthRankingButtonTapped:(UIButton *)sender {
    if (self.currentRankingType == GCShitiGiftRankingTypeMonth) {
        return;
    }
    [self switchToRankingType:GCShitiGiftRankingTypeMonth animated:YES];
}

- (void)rulesButtonTapped:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(rankingViewDidTapRules:)]) {
        [self.delegate rankingViewDidTapRules:self];
    }
}

- (void)switchToRankingType:(GCShitiGiftRankingType)type animated:(BOOL)animated {
    self.currentRankingType = type;
    [self updateRankingTypeAppearance];
    
    CGFloat width = CGRectGetWidth(self.bounds);
    if (width == 0) {
        width = Screen_W;
    }
    CGFloat offsetX = (type == GCShitiGiftRankingTypeDay) ? 0 : width;
    [self.scrollView setContentOffset:CGPointMake(offsetX, 0) animated:animated];
    
    [self reloadData];
}

#pragma mark - UIScrollViewDelegate

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView == self.scrollView) {
        CGFloat width = CGRectGetWidth(self.bounds);
        if (width == 0) {
            width = Screen_W;
        }
        NSInteger page = (NSInteger)(scrollView.contentOffset.x / width);
        GCShitiGiftRankingType type = (page == 0) ? GCShitiGiftRankingTypeDay : GCShitiGiftRankingTypeMonth;
        
        if (self.currentRankingType != type) {
            self.currentRankingType = type;
            [self updateRankingTypeAppearance];
            [self reloadData];
        }
    }
}

- (void)scrollViewDidEndScrollingAnimation:(UIScrollView *)scrollView {
    [self scrollViewDidEndDecelerating:scrollView];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSArray<GCShitiGiftRankModel *> *rankList = (tableView.tag == 100) ? self.weekRankList : self.monthRankList;
    
    // 只显示4-6名（"我的"已移到独立视图）
    // 如果总数不超过3，没有4-6名可显示
    if (rankList.count <= 3) {
        return 0;
    }
    // 显示4-6名，最多3个
    return MIN(3, rankList.count - 3);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"RankingListCell";
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.backgroundColor = [UIColor whiteColor];
    }
    
    // 清除之前的子视图
    [cell.contentView.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    NSArray<GCShitiGiftRankModel *> *rankList = (tableView.tag == 100) ? self.weekRankList : self.monthRankList;
    
    // 只显示4-6名
    NSInteger rankIndex = indexPath.row + 3; // 4, 5, 6
    
    // 安全检查：确保不会越界
    if (rankIndex >= rankList.count) {
        // 如果越界，返回空cell
        return cell;
    }
    
    GCShitiGiftRankModel *rankModel = rankList[rankIndex];
    UIView *itemView = [GCShitiGiftRankingHelper createRankingListItemViewWithModel:rankModel rank:rankModel.rank];
    
    if (itemView) {
        [cell.contentView addSubview:itemView];
        [itemView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(cell.contentView).offset(8);
            make.left.equalTo(cell.contentView).offset(16);
            make.right.equalTo(cell.contentView).offset(-16);
            make.height.mas_equalTo(44 + 10); // 原有高度44，增加20
        }];
    }
    
    return cell;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 60; // 4-6名的高度，增加20以容纳更高的itemView
}

@end

