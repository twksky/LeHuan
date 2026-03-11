//
//  GCShitiGiftView.m
//  GCGift
//
//  Created on 2024.
//  实物好礼视图实现
//
#import "GCShitiGiftView.h"
#import "GCshitiExchangePicView.h"
#import "GCshitiPicView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "GCGiftModuleService+Extension.h"
#import <QuartzCore/QuartzCore.h>
#import "GCShitiGiftCell.h"
#import "QX9_GCHotChatGiftViewModel_MY7.h"
#import "MWCache+Disk.h"
#import "MWCache+Memory.h"
#import "GCUserModel.h"
#import "MWCache+MemoryAndDisk.h"
#import "QX9_GCDataUtils_MY7.h"
#import "GCShitiGiftRankingView.h"
#import "GCShitiGiftRankModel.h"
#import "GCShitiGiftRankingMockData.h"
#import "QX9_GCWebViewURLHelp_MY7.h"

@interface GCShitiGiftView () <UITableViewDataSource, UITableViewDelegate, UIScrollViewDelegate, GCShitiGiftCellDelegate, GCShitiGiftRankingViewDelegate>

/// 半透明背景遮罩（上半部分，可点击收起）
@property (nonatomic, strong) UIView *overlayView;

/// 白色卡片容器（下半部分，50%高度）
@property (nonatomic, strong) UIView *cardView;

/// 横幅背景视图
@property (nonatomic, strong) UIImageView *bannerImageView;

/// 标签页容器
@property (nonatomic, strong) UIView *tabContainerView;

/// 我收到的标签按钮
@property (nonatomic, strong) UIButton *receivedTabButton;

/// 我赠送的标签按钮
@property (nonatomic, strong) UIButton *sentTabButton;

/// 排行榜标签按钮
@property (nonatomic, strong) UIButton *rankingTabButton;

//kefu
@property (nonatomic, strong) UIButton *kefuTagButton;

/// 玩法按钮
@property (nonatomic, strong) UIButton *ruleButton;

/// 标签下划线
@property (nonatomic, strong) UIView *tabUnderlineView;

/// 内容容器（ScrollView包含两个TableView）
@property (nonatomic, strong) UIView *contentContainerView;

/// 横向滚动视图（包含两个TableView）
@property (nonatomic, strong) UIScrollView *scrollView;

/// 我收到的表格视图
@property (nonatomic, strong) UITableView *receivedTableView;

/// 我赠送的表格视图
@property (nonatomic, strong) UITableView *sentTableView;

/// 排行榜视图
@property (nonatomic, strong) GCShitiGiftRankingView *rankingView;

/// 我收到的空状态视图
@property (nonatomic, strong) UIView *receivedEmptyStateView;

/// 我赠送的空状态视图
@property (nonatomic, strong) UIView *sentEmptyStateView;

/// 当前标签类型
@property (nonatomic, assign) GCShitiGiftTabType currentTabType;

/// 我收到的数据
@property (nonatomic, strong) NSMutableArray<GCShiwuGiftModel *> *receivedDataArray;

/// 我赠送的数据
@property (nonatomic, strong) NSMutableArray<GCShiwuGiftModel *> *sentDataArray;

@property (nonatomic, assign) NSInteger page1;
@property (nonatomic, assign) NSInteger page2;

@end

@implementation GCShitiGiftView

#pragma mark - Lifecycle

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.currentTabType = GCShitiGiftTabTypeReceived;
        self.receivedDataArray = [NSMutableArray array];
        self.sentDataArray = [NSMutableArray array];
        self.cardViewHeightRatio = 0.85; // 默认85%
        [self setupSubviews];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(freshB) name:GCNotification_BackRealGiftPicture object:nil];
    }
    return self;
}

-(void)freshB{
    self.page1 = 1;
    self.page2 = 1;
    [self.receivedTableView.mj_header beginRefreshing];
    [self.sentTableView.mj_header beginRefreshing];
    [self loadRankingData];
}

-(void)getdatatype:(NSInteger)type page:(NSInteger)page{
    WeakSelf(self);
    NSDictionary * param = @{
        @"type":@(type),
        @"page":@(page)
    };
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            if (type == 1 && page == 1) {
                [self.receivedDataArray removeAllObjects];
            }
            if (type == 2 && page == 1) {
                [self.sentDataArray removeAllObjects];
            }
            if (type == 1) {
                for (NSDictionary *dic in response.data[@"items"]) {
                    [self.receivedDataArray addObject:[GCShiwuGiftModel yy_modelWithJSON:dic]];;
                }
                NSArray *ar = response.data[@"items"];
                if (ar.count == 0) {
                    [self.receivedTableView.mj_header endRefreshing];
                    [self.receivedTableView.mj_footer endRefreshingWithNoMoreData];
                }else{
                    [self.receivedTableView.mj_header endRefreshing];
                    [self.receivedTableView.mj_footer endRefreshing];
                }
                [self.receivedTableView reloadData];
            }
            if (type == 2) {
                for (NSDictionary *dic in response.data[@"items"]) {
                    [self.sentDataArray addObject:[GCShiwuGiftModel yy_modelWithJSON:dic]];;
                }
                NSArray *ar = response.data[@"items"];
                if (ar.count == 0) {
                    [self.sentTableView.mj_header endRefreshing];
                    [self.sentTableView.mj_footer endRefreshingWithNoMoreData];
                }else{
                    [self.sentTableView.mj_header endRefreshing];
                    [self.sentTableView.mj_footer endRefreshing];
                }
                [self.sentTableView reloadData];
            }
            
        } else {
            MWToast.showMsg(response.msg);
            if (type == 1) {
                [self.receivedTableView.mj_header endRefreshing];
                [self.receivedTableView.mj_footer endRefreshing];
            }
            if (type == 2) {
                [self.sentTableView.mj_header endRefreshing];
                [self.sentTableView.mj_footer endRefreshing];
            }
        }
    }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_realGiftPage)] SOCKET];
}

- (void)dealloc {
    // 清理资源
}

#pragma mark - Setup

- (void)setupSubviews {
    self.backgroundColor = [UIColor clearColor];
    
    // 设置半透明背景遮罩（上半部分，50%高度）
    [self setupOverlayView];
    
    // 设置白色卡片（下半部分，50%高度）
    [self setupCardView];
    
    // 设置横幅
    [self setupBanner];
    
    // 设置玩法按钮
    [self setupRuleButton];
    
    // 设置标签页
    [self setupTabs];
    
    // 设置内容区域
    [self setupContentArea];
}

- (void)setupOverlayView {
    self.overlayView = [[UIView alloc] init];
    self.overlayView.backgroundColor = [[UIColor blackColor] colorWithAlphaComponent:0.5];
    [self addSubview:self.overlayView];
    
    UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(overlayTapped:)];
    [self.overlayView addGestureRecognizer:tapGesture];
    
    [self.overlayView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.bottom.equalTo(self);
    }];
}

- (void)setupCardView {
    self.cardView = [[UIView alloc] init];
    self.cardView.backgroundColor = [UIColor whiteColor];
    [self addSubview:self.cardView];
    
    [self.cardView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.left.right.equalTo(self);
        make.height.equalTo(self).multipliedBy(self.cardViewHeightRatio);
    }];
}

- (void)setupBanner {
    // 横幅背景图片（文案已在图片中）
    self.bannerImageView = [[UIImageView alloc] init];
    self.bannerImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_bg"];
    self.bannerImageView.contentMode = UIViewContentModeScaleAspectFill;
    self.bannerImageView.clipsToBounds = YES;
    [self.cardView addSubview:self.bannerImageView];
    
    [self.bannerImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.cardView);
        make.height.mas_equalTo(Screen_W/360.f*172.f);
    }];
}

- (void)setupRuleButton {
    // 玩法按钮
    self.ruleButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.ruleButton setImage:[GCGiftModuleService imageNamed:@"paihangbang_icon_rule"] forState:UIControlStateNormal];
    [self.ruleButton addTarget:self action:@selector(ruleButtonTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.ruleButton];
    
    [self.ruleButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.cardView).offset(5);
        make.right.equalTo(self.cardView).offset(-5);
        make.width.height.mas_equalTo(44); // 按钮大小，可根据图片调整
    }];
}

- (void)setupTabs {
    self.tabContainerView = [[UIView alloc] init];
    self.tabContainerView.backgroundColor = [UIColor whiteColor];
    [self.cardView addSubview:self.tabContainerView];
    
    [self.tabContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bannerImageView.mas_bottom);
        make.left.right.equalTo(self.cardView);
        make.height.mas_equalTo(44);
    }];
    
    // 我收到的标签
    self.receivedTabButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.receivedTabButton setTitle:@"我收到的" forState:UIControlStateNormal];
    self.receivedTabButton.titleLabel.font = GCFont_Bold(18);
    [self.receivedTabButton addTarget:self action:@selector(receivedTabTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.tabContainerView addSubview:self.receivedTabButton];
    
    [self.receivedTabButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.tabContainerView).offset(20);
        make.centerY.equalTo(self.tabContainerView);
        make.width.mas_greaterThanOrEqualTo(80);
        make.height.mas_equalTo(30);
    }];
    
    // 我赠送的标签
    self.sentTabButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.sentTabButton setTitle:@"我赠送的" forState:UIControlStateNormal];
    self.sentTabButton.titleLabel.font = GCFont_Bold(18);
    [self.sentTabButton addTarget:self action:@selector(sentTabTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.tabContainerView addSubview:self.sentTabButton];
    
    [self.sentTabButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.receivedTabButton.mas_right).offset(20);
        make.centerY.equalTo(self.tabContainerView);
        make.width.mas_greaterThanOrEqualTo(80);
        make.height.mas_equalTo(30);
    }];
    
    if (MWCache.user.gender == GCGenderTypeFemale) {
        // 排行榜标签
        self.rankingTabButton = [UIButton buttonWithType:UIButtonTypeCustom];
        [self.rankingTabButton setTitle:@"排行榜" forState:UIControlStateNormal];
        self.rankingTabButton.titleLabel.font = GCFont_Bold(18);
        [self.rankingTabButton addTarget:self action:@selector(rankingTabTapped:) forControlEvents:UIControlEventTouchUpInside];
        [self.tabContainerView addSubview:self.rankingTabButton];
        
        [self.rankingTabButton mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sentTabButton.mas_right).offset(20);
            make.centerY.equalTo(self.tabContainerView);
            make.width.mas_greaterThanOrEqualTo(80);
            make.height.mas_equalTo(30);
        }];
    }
   
    self.kefuTagButton = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.kefuTagButton setBackgroundImage:[GCGiftModuleService imageNamed:@"gift_shiti_service"] forState:UIControlStateNormal];
    [self.kefuTagButton addTarget:self action:@selector(kefuTapped:) forControlEvents:UIControlEventTouchUpInside];
    [self.cardView addSubview:self.kefuTagButton];
    
    [self.kefuTagButton mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.top.equalTo(self.tabContainerView);
        make.width.mas_equalTo(40);
        make.height.mas_equalTo(40);
    }];
    
    // 标签下划线
    self.tabUnderlineView = [[UIView alloc] init];
    self.tabUnderlineView.backgroundColor = [UIColor colorWithRed:1.0 green:0.8 blue:0.0 alpha:1.0];
    [self.tabContainerView insertSubview:self.tabUnderlineView atIndex:0];
    
    [self.tabUnderlineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.tabContainerView).offset(-10);
        make.height.mas_equalTo(10);
        make.width.mas_equalTo(68);
        make.centerX.equalTo(self.receivedTabButton);
    }];
    
    // 更新标签状态
    [self updateTabAppearance];
}

- (void)setupContentArea {
    self.contentContainerView = [[UIView alloc] init];
    self.contentContainerView.backgroundColor = [UIColor whiteColor];
    [self.cardView addSubview:self.contentContainerView];
    
    [self.contentContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tabContainerView.mas_bottom);
        make.left.right.bottom.equalTo(self.cardView);
    }];
    
    // 设置横向滚动视图
    [self setupScrollView];
    
    // 设置两个TableView
    [self setupTableViews];
    
    // 设置排行榜视图
    [self setupRankingView];
    
    // 设置空状态视图
    [self setupEmptyStateViews];
    
    // 初始显示空状态
    [self updateContentDisplay];
}

- (void)setupScrollView {
    self.scrollView = [[UIScrollView alloc] init];
    self.scrollView.delegate = self;
    self.scrollView.pagingEnabled = YES;
    self.scrollView.showsHorizontalScrollIndicator = NO;
    self.scrollView.showsVerticalScrollIndicator = NO;
    self.scrollView.bounces = NO;
    self.scrollView.backgroundColor = [UIColor whiteColor];
    [self.contentContainerView addSubview:self.scrollView];
    
    [self.scrollView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentContainerView);
    }];
    
    // 设置 contentSize（在布局完成后更新）
    dispatch_async(dispatch_get_main_queue(), ^{
        [self updateScrollViewContentSize];
    });
}

- (void)updateScrollViewContentSize {
    [self.contentContainerView layoutIfNeeded];
    CGFloat width = CGRectGetWidth(self.contentContainerView.bounds);
    if (width > 0) {
        if (MWCache.user.gender == GCGenderTypeFemale) {
            self.scrollView.contentSize = CGSizeMake(width * 3, 0);
        }else{
            self.scrollView.contentSize = CGSizeMake(width * 2, 0);
        }
    }
}

- (void)layoutSubviews {
    [super layoutSubviews];
    // 布局改变时更新 scrollView 的 contentSize
    [self updateScrollViewContentSize];
}

- (void)setupTableViews {
    // 我收到的TableView
    self.receivedTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.receivedTableView.dataSource = self;
    self.receivedTableView.delegate = self;
    self.receivedTableView.backgroundColor = [UIColor whiteColor];
    self.receivedTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.receivedTableView.showsVerticalScrollIndicator = YES;
    self.receivedTableView.tag = GCShitiGiftTabTypeReceived;
    [self.scrollView addSubview:self.receivedTableView];
    
    [self.receivedTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(self.scrollView);
        make.left.equalTo(self.scrollView);
        make.width.equalTo(self.contentContainerView);
        make.height.equalTo(self.contentContainerView);
    }];
    [self.receivedTableView attachRefreshHeaderBlock:^{
        self.page1 = 1;
        [self getdatatype:1 page:self.page1];
    }];
    [self.receivedTableView attachRefreshFooterBlock:^{
        self.page1 ++;
        [self getdatatype:1 page:self.page1];
    }];
    
    
    // 我赠送的TableView
    self.sentTableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
    self.sentTableView.dataSource = self;
    self.sentTableView.delegate = self;
    self.sentTableView.backgroundColor = [UIColor whiteColor];
    self.sentTableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.sentTableView.showsVerticalScrollIndicator = YES;
    self.sentTableView.tag = GCShitiGiftTabTypeSent;
    [self.scrollView addSubview:self.sentTableView];
    
    [self.sentTableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(self.scrollView);
        make.left.equalTo(self.receivedTableView.mas_right);
        make.width.equalTo(self.contentContainerView);
        make.height.equalTo(self.contentContainerView);
    }];
    [self.sentTableView attachRefreshHeaderBlock:^{
        self.page2 = 1;
        [self getdatatype:2 page:self.page2];
    }];
    [self.sentTableView attachRefreshFooterBlock:^{
        self.page2 ++;
        [self getdatatype:2 page:self.page2];
    }];
    
    // 注册cell
    [self.receivedTableView registerClass:[GCShitiGiftCell class] forCellReuseIdentifier:@"GCShitiGiftReceivedCell"];
    [self.sentTableView registerClass:[GCShitiGiftCell class] forCellReuseIdentifier:@"GCShitiGiftSentCell"];
}

- (void)setupRankingView {
    self.rankingView = [[GCShitiGiftRankingView alloc] init];
    self.rankingView.delegate = self;
    [self.scrollView addSubview:self.rankingView];
    
    [self.rankingView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.equalTo(self.scrollView);
        make.left.equalTo(self.sentTableView.mas_right);
        make.width.equalTo(self.contentContainerView);
        make.height.equalTo(self.contentContainerView);
    }];
}

- (void)setupEmptyStateViews {
    // 我收到的空状态视图
    self.receivedEmptyStateView = [[UIView alloc] init];
    self.receivedEmptyStateView.backgroundColor = [UIColor whiteColor];
    self.receivedEmptyStateView.userInteractionEnabled = NO;
    [self.receivedTableView addSubview:self.receivedEmptyStateView];
    
    [self.receivedEmptyStateView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.edges.equalTo(self.receivedTableView);
        make.width.mas_equalTo(Screen_W);
        make.left.mas_equalTo(0);
        make.top.mas_equalTo(40);
        make.height.mas_equalTo(200);
    }];
    
    // 创建容器视图用于整体居中
    UIView *receivedContainerView = [[UIView alloc] init];
    receivedContainerView.backgroundColor = [UIColor clearColor];
    [self.receivedEmptyStateView addSubview:receivedContainerView];
    
    UIImageView *receivedEmptyImageView = [[UIImageView alloc] init];
    receivedEmptyImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_default"];
    receivedEmptyImageView.contentMode = UIViewContentModeScaleAspectFit;
    [receivedContainerView addSubview:receivedEmptyImageView];
    
    [receivedEmptyImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.centerX.equalTo(receivedContainerView);
        make.width.mas_equalTo(140);
        make.height.mas_equalTo(80);
    }];
    
    UILabel *receivedEmptyLabel = [[UILabel alloc] init];
    receivedEmptyLabel.text = @"暂无任何内容";
    receivedEmptyLabel.font = GCFont_Regular(14);
    receivedEmptyLabel.textColor = GCColor_Text3;
    receivedEmptyLabel.textAlignment = NSTextAlignmentCenter;
    [receivedContainerView addSubview:receivedEmptyLabel];
    
    [receivedEmptyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(receivedEmptyImageView.mas_bottom).offset(20);
        make.left.right.bottom.equalTo(receivedContainerView);
    }];
    
    // 容器视图居中
    [receivedContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.receivedEmptyStateView);
    }];
    
    // 我赠送的空状态视图
    self.sentEmptyStateView = [[UIView alloc] init];
    self.sentEmptyStateView.backgroundColor = [UIColor whiteColor];
    self.sentEmptyStateView.userInteractionEnabled = NO;
    [self.sentTableView addSubview:self.sentEmptyStateView];
    
    [self.sentEmptyStateView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(Screen_W);
        make.left.mas_equalTo(0);
        make.top.mas_equalTo(40);
        make.height.mas_equalTo(200);
    }];
    
    // 创建容器视图用于整体居中
    UIView *sentContainerView = [[UIView alloc] init];
    sentContainerView.backgroundColor = [UIColor clearColor];
    [self.sentEmptyStateView addSubview:sentContainerView];
    
    UIImageView *sentEmptyImageView = [[UIImageView alloc] init];
    sentEmptyImageView.image = [GCGiftModuleService imageNamed:@"gift_shiti_default"];
    sentEmptyImageView.contentMode = UIViewContentModeScaleAspectFit;
    [sentContainerView addSubview:sentEmptyImageView];
    
    [sentEmptyImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.centerX.equalTo(sentContainerView);
        make.width.mas_equalTo(140);
        make.height.mas_equalTo(80);
    }];
    
    UILabel *sentEmptyLabel = [[UILabel alloc] init];
    sentEmptyLabel.text = @"暂无任何内容";
    sentEmptyLabel.font = GCFont_Regular(14);
    sentEmptyLabel.textColor = GCColor_Text3;
    sentEmptyLabel.textAlignment = NSTextAlignmentCenter;
    [sentContainerView addSubview:sentEmptyLabel];
    
    [sentEmptyLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(sentEmptyImageView.mas_bottom).offset(20);
        make.left.right.bottom.equalTo(sentContainerView);
    }];
    
    // 容器视图居中
    [sentContainerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.center.equalTo(self.sentEmptyStateView);
    }];
}

#pragma mark - Public Methods

- (void)showInView:(UIView *)superView {
    if (self.superview) {
        [self removeFromSuperview];
    }
    
    self.frame = superView.bounds;
    [superView addSubview:self];
    
    // 确保视图布局完成
    [self setNeedsLayout];
    [self layoutIfNeeded];
    
    // 初始位置：卡片在屏幕外 - 使用 superView 的高度计算，确保正确
    CGFloat cardHeight = CGRectGetHeight(superView.bounds) * self.cardViewHeightRatio;
    self.cardView.transform = CGAffineTransformMakeTranslation(0, cardHeight);
    self.overlayView.alpha = 0;
    
    // 延迟一帧确保布局完成后再执行动画和设置圆角
    dispatch_async(dispatch_get_main_queue(), ^{
        // 更新 scrollView 的 contentSize
        [self updateScrollViewContentSize];
        
        // 布局完成后设置圆角（仅顶部两个角）- 使用layer方式确保圆角正确
        [self.cardView layoutIfNeeded];
        UIBezierPath *maskPath = [UIBezierPath bezierPathWithRoundedRect:self.cardView.bounds
                                                      byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight
                                                            cornerRadii:CGSizeMake(16, 16)];
        CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
        maskLayer.frame = self.cardView.bounds;
        maskLayer.path = maskPath.CGPath;
        self.cardView.layer.mask = maskLayer;
        
        // 动画显示
        [UIView animateWithDuration:0.3 animations:^{
            self.cardView.transform = CGAffineTransformIdentity;
            self.overlayView.alpha = 1.0;
        } completion:^(BOOL finished) {
            self.page1 = 1;
            self.page2 = 1;
            [self getdatatype:1 page:self.page1];
            [self getdatatype:2 page:self.page2];
        }];
    });
}

- (void)dismiss {
    CGFloat cardHeight = CGRectGetHeight(self.cardView.bounds);
    if (cardHeight == 0) {
        cardHeight = CGRectGetHeight(self.bounds) * self.cardViewHeightRatio;
    }
    
    [UIView animateWithDuration:0.3 animations:^{
        self.cardView.transform = CGAffineTransformMakeTranslation(0, cardHeight);
        self.overlayView.alpha = 0;
    } completion:^(BOOL finished) {
        [self removeFromSuperview];
        [self.receivedDataArray removeAllObjects];
        [self.sentDataArray removeAllObjects];
        [self.receivedTableView reloadData];
        [self.sentTableView reloadData];
    }];
}

#pragma mark - Private Methods

- (void)updateTabAppearance {
    // 重置所有按钮样式：字体都是18Bold，未选中颜色#CCCCCC
    UIColor *unselectedColor = [UIColor colorWithRed:0xCC/255.0 green:0xCC/255.0 blue:0xCC/255.0 alpha:1.0]; // #CCCCCC
    UIColor *selectedColor = [UIColor blackColor];
    
    self.receivedTabButton.titleLabel.font = GCFont_Bold(18);
    self.sentTabButton.titleLabel.font = GCFont_Bold(18);
    self.rankingTabButton.titleLabel.font = GCFont_Bold(18);
    [self.receivedTabButton setTitleColor:unselectedColor forState:UIControlStateNormal];
    [self.sentTabButton setTitleColor:unselectedColor forState:UIControlStateNormal];
    [self.rankingTabButton setTitleColor:unselectedColor forState:UIControlStateNormal];
    
    if (self.currentTabType == GCShitiGiftTabTypeReceived) {
        [self.receivedTabButton setTitleColor:selectedColor forState:UIControlStateNormal];
        
        [self.tabUnderlineView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.tabContainerView).offset(-10);
            make.height.mas_equalTo(10);
            make.width.mas_equalTo(68);
            make.centerX.equalTo(self.receivedTabButton);
        }];
    } else if (self.currentTabType == GCShitiGiftTabTypeSent) {
        [self.sentTabButton setTitleColor:selectedColor forState:UIControlStateNormal];
        
        [self.tabUnderlineView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.tabContainerView).offset(-10);
            make.height.mas_equalTo(10);
            make.width.mas_equalTo(68);
            make.centerX.equalTo(self.sentTabButton);
        }];
    } else if (self.currentTabType == GCShitiGiftTabTypeRanking) {
        [self.rankingTabButton setTitleColor:selectedColor forState:UIControlStateNormal];
        
        [self.tabUnderlineView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.tabContainerView).offset(-10);
            make.height.mas_equalTo(10);
            make.width.mas_equalTo(68);
            make.centerX.equalTo(self.rankingTabButton);
        }];
    }
    
    [UIView animateWithDuration:0.2 animations:^{
        [self.tabContainerView layoutIfNeeded];
    }];
}

- (void)updateContentDisplay {
    [self updateContentDisplayForTab:GCShitiGiftTabTypeReceived];
    [self updateContentDisplayForTab:GCShitiGiftTabTypeSent];
}

- (void)updateContentDisplayForTab:(GCShitiGiftTabType)tabType {
    NSArray *dataArray = (tabType == GCShitiGiftTabTypeReceived) ? self.receivedDataArray : self.sentDataArray;
    BOOL hasData = dataArray.count > 0;
    
    if (tabType == GCShitiGiftTabTypeReceived) {
        self.receivedEmptyStateView.hidden = hasData;
    } else {
        self.sentEmptyStateView.hidden = hasData;
    }
}

#pragma mark - Actions

- (void)overlayTapped:(UITapGestureRecognizer *)gesture {
    [self dismiss];
}

- (void)receivedTabTapped:(UIButton *)sender {
    if (self.currentTabType == GCShitiGiftTabTypeReceived) {
        return;
    }
    
    [self switchToTab:GCShitiGiftTabTypeReceived animated:YES];
}

- (void)kefuTapped:(UIButton *)sender {
    
    NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service rtcExt:ext targetId:MWCache.user.userId];
    NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
    [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service_click rtcExt:ext2 targetId:MWCache.user.userId];
    
    [GCMineModuleService pushCustomerServiceViewController];
}

- (void)sentTabTapped:(UIButton *)sender {
    if (self.currentTabType == GCShitiGiftTabTypeSent) {
        return;
    }
    
    [self switchToTab:GCShitiGiftTabTypeSent animated:YES];
}

- (void)ruleButtonTapped:(UIButton *)sender {
    // TODO: 实现玩法按钮点击事件
    UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:giftHouse]];
    [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
}

- (void)rankingTabTapped:(UIButton *)sender {
    if (self.currentTabType == GCShitiGiftTabTypeRanking) {
        return;
    }
    
    [self switchToTab:GCShitiGiftTabTypeRanking animated:YES];
}

- (void)switchToTab:(GCShitiGiftTabType)tabType animated:(BOOL)animated {
    self.currentTabType = tabType;
    [self updateTabAppearance];
    
    CGFloat width = CGRectGetWidth(self.contentContainerView.bounds);
    if (width == 0) {
        width = Screen_W;
    }
    CGFloat offsetX = 0;
    if (tabType == GCShitiGiftTabTypeReceived) {
        offsetX = 0;
    } else if (tabType == GCShitiGiftTabTypeSent) {
        offsetX = width;
    } else if (tabType == GCShitiGiftTabTypeRanking) {
        NSDictionary *ext = @{@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_rank_click rtcExt:ext targetId:0];
        offsetX = width * 2;
    }
    [self.scrollView setContentOffset:CGPointMake(offsetX, 0) animated:animated];
    
    // 如果是排行榜tab，加载排行榜数据
    if (tabType == GCShitiGiftTabTypeRanking) {
        [self loadRankingData];
        NSDictionary *ext = @{@"entranceType":@(1),@"appId":@(kAppId),@"uid":@(MWCache.user.userId),@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_rankinglist_click rtcExt:ext targetId:0];
    }
}

#pragma mark - UIScrollViewDelegate

- (void)scrollViewDidEndDecelerating:(UIScrollView *)scrollView {
    if (scrollView == self.scrollView) {
        CGFloat width = CGRectGetWidth(self.contentContainerView.bounds);
        if (width == 0) {
            width = Screen_W;
        }
        NSInteger page = (NSInteger)(scrollView.contentOffset.x / width);
        GCShitiGiftTabType tabType = GCShitiGiftTabTypeReceived;
        if (page == 0) {
            tabType = GCShitiGiftTabTypeReceived;
        } else if (page == 1) {
            tabType = GCShitiGiftTabTypeSent;
        } else if (page == 2) {
            tabType = GCShitiGiftTabTypeRanking;
        }
        
        if (self.currentTabType != tabType) {
            self.currentTabType = tabType;
            [self updateTabAppearance];
            
            // 如果是排行榜tab，加载排行榜数据
            if (tabType == GCShitiGiftTabTypeRanking) {
                [self loadRankingData];
            }
        }
    }
}

- (void)scrollViewDidEndScrollingAnimation:(UIScrollView *)scrollView {
    // 处理程序化滑动结束
    [self scrollViewDidEndDecelerating:scrollView];
}

#pragma mark - UITableViewDataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (tableView == self.receivedTableView) {
        if (self.receivedDataArray.count == 0) {
            self.receivedEmptyStateView.hidden = NO;
        }else{
            self.receivedEmptyStateView.hidden = YES;
        }
        return self.receivedDataArray.count;
    } else if (tableView == self.sentTableView) {
        if (self.sentDataArray.count == 0) {
            self.sentEmptyStateView.hidden = NO;
        }else{
            self.sentEmptyStateView.hidden = YES;
        }
        return self.sentDataArray.count;
    }
    return 0;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    WeakSelf(self);
    NSString *identifier = (tableView == self.receivedTableView) ? @"GCShitiGiftReceivedCell" : @"GCShitiGiftSentCell";
    GCShitiGiftCell *cell = [tableView dequeueReusableCellWithIdentifier:identifier];
    if (!cell) {
        cell = [[GCShitiGiftCell alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:identifier];
    }
    cell.delegate = weakself;
    
    NSArray<GCShiwuGiftModel *> *dataArray = (tableView == self.receivedTableView) ? self.receivedDataArray : self.sentDataArray;
    GCShiwuGiftModel *dataModel = dataArray[indexPath.row];
    
    // 根据实际数据模型配置cell
    // 这里需要根据实际的数据模型结构来解析数据
    // 示例：假设数据模型有这些属性
    GCShitiGiftCellType cellType = (tableView == self.receivedTableView) ? GCShitiGiftCellTypeReceived : GCShitiGiftCellTypeSent;
    (tableView == self.receivedTableView) ? (cell.type = GCShitiGiftCellTypeReceived) : (cell.type = GCShitiGiftCellTypeSent);
    cell.model = dataModel;
    
    return cell;
}

#pragma mark - UITableViewDelegate

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    // 根据cell内容计算高度，大约140-160左右
    return 200;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    
    // TODO: 处理cell点击事件
}

#pragma mark - GCShitiGiftCellDelegate

/// 点击发送消息按钮
- (void)shitiGiftCellDidTapSendMessage:(GCShitiGiftCell *)cell {
    UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithConversationId:cell.model.targetId type:(GCConversationTypeChat)];
    [GoChat.currentVc.navigationController pushViewController:chatVc animated:YES];
}

/// 点击上传返图按钮
- (void)shitiGiftCellDidTapUploadImage:(GCShitiGiftCell *)cell {
    // 显示拍个美照吧弹窗
//    [self dismiss];
    GCshitiPicView *picView = [[GCshitiPicView alloc] init];
    picView.model = cell.model;
    [picView showInView:self.superview];
    if (cell.model.photoStatus == 3) {
        NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_upload_pic rtcExt:ext targetId:MWCache.user.userId];
    }else{
        NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(1)};
        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_upload_pic rtcExt:ext targetId:MWCache.user.userId];
    }
}

/// 点击联系客服兑换按钮
- (void)shitiGiftCellDidTapContactService:(GCShitiGiftCell *)cell {
//    [self dismiss];
    
    if (MWCache.user.gender == GCGenderTypeMale) {

        WeakSelf(self);
        NSDictionary * param = @{
            @"id":@(cell.model.rId),
            @"kind":@(1)
        };
        [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
            StrongSelf(self);
            
            NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service rtcExt:ext targetId:MWCache.user.userId];
            
            NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
            [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service_click rtcExt:ext2 targetId:MWCache.user.userId];
            
            [GCMineModuleService pushCustomerServiceViewControllerWithCode:response.data[@"code"]];
           
        }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_exchangeRealGift)] SOCKET];
       
    }else{
        
//        WeakSelf(self);
//        NSDictionary * param = @{
//            @"id":@(cell.model.rId),
//            @"kind":@(1)
//        };
//        [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
            // 显示兑换方式弹窗
            GCshitiExchangePicView *methodView = [[GCshitiExchangePicView alloc] init];
            methodView.model = cell.model;
            [methodView showInView:self.superview];
            
//            NSDictionary *ext = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11),@"type":@(2)};
//            [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service rtcExt:ext targetId:MWCache.user.userId];
//        NSDictionary *ext2 = @{@"gender":MWCache.user.gender == GCGenderTypeMale?@(1):@(11)};
//        [QX9_GCDataUtils_MY7 reportEvent:UEvent_phy_gift_connect_service_click rtcExt:ext2 targetId:MWCache.user.userId];
            
//        }] makeParameters:param] makeReqOp:(GCReqOp_shiwu_exchangeRealGift)] SOCKET];
    }
}

#pragma mark - Ranking Data

- (void)loadRankingData {
    // 同时加载周榜和月榜数据
    [self loadRankingDataWithType:1]; // type == 1 是周数据
    [self loadRankingDataWithType:2]; // type == 2 是月数据
}

- (void)loadRankingDataWithType:(NSInteger)type {
    WeakSelf(self);
    NSDictionary *parameters = @{@"type": @(type)};
    [[[[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            if (type == 1) {
                // 解析周榜数据：rankList 对应 weekRank，myRank 对应 myWeekRank
                NSArray<GCShitiGiftRankModel *> *weekRankList = [NSArray yy_modelArrayWithClass:[GCShitiGiftRankModel class] json:response.data[@"weekRank"]];
                
                // 解析我的周榜排名
                GCShitiGiftRankModel *myWeekRank = [GCShitiGiftRankModel yy_modelWithJSON:response.data[@"myWeekRank"]];
                
                // 更新周榜数据
                self.rankingView.weekRankList = weekRankList ?: @[];
                self.rankingView.myWeekRank = myWeekRank;
            } else if (type == 2) {
                // 解析月榜数据：rankList 对应 monthRank，myRank 对应 myMonthRank
                NSArray<GCShitiGiftRankModel *> *monthRankList = [NSArray yy_modelArrayWithClass:[GCShitiGiftRankModel class] json:response.data[@"monthRank"]];
                
                // 解析我的月榜排名
                GCShitiGiftRankModel *myMonthRank = [GCShitiGiftRankModel yy_modelWithJSON:response.data[@"myMonthRank"]];
                
                // 更新月榜数据
                self.rankingView.monthRankList = monthRankList ?: @[];
                self.rankingView.myMonthRank = myMonthRank;
            }
            
            // 刷新排行榜视图
            [self.rankingView reloadData];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] makeParameters:parameters] makeReqOp:(GCReqOp_shiwu_realGiftRank)] SOCKET];
}

#pragma mark - GCShitiGiftRankingViewDelegate

- (void)rankingViewDidTapRules:(GCShitiGiftRankingView *)rankingView {
    // TODO: 显示排行榜规则弹窗
//    MWToast.showMsg(@"排行榜规则");
    UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:giftRankings]];
    [GoChat.currentVc.navigationController pushViewController:ctl animated:YES];
}

@end

