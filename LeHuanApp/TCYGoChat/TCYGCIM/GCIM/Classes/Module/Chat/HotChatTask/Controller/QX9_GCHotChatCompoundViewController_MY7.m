//
//  GCHotChatCompoundViewController.m
//  Pods
//
//  Created by HuanZheng on 2022/4/13.
//

#import "QX9_GCHotChatCompoundViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCHotChatFormulaViewController_MY7.h"
#import "UIButton+Extension.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "TCYGCApi+IM.h"
#import "TCYGCApi+Mine.h"
#import "QX9_GCHotChatCompondModel_MY7.h"
#import "MWCache+MemoryAndDisk.h"
#import <GCPublic/GCWallet.h>

@interface QX9_GCHotChatCompoundViewController_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;
//充值按钮
@property (nonatomic, strong) UIButton *rechargeBtn;
//金币个数
@property (nonatomic, strong) UIButton *coinNumBtn;
//返回到背包
@property (nonatomic, strong) UIButton *returnGiftBtn;
//默认选择tab
@property (nonatomic, assign) NSInteger defaultSelectIndex;
//默认选择策略
@property (nonatomic, assign) int32_t selectedSeriesId;
//跳转到其他页面时，当前显示的子控制器
@property (nonatomic, weak) QX9_GCHotChatFormulaViewController_MY7 *currentShowCtl;
@end

@implementation QX9_GCHotChatCompoundViewController_MY7

- (void)dealloc {
    GCLog(@"dealloc success");
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.currentShowCtl) {
        [self.currentShowCtl reStartAnimationIfNeed];
    }
}

/// view的初始化和布局
- (void)setupViews {
    self.view.backgroundColor = UIColor.clearColor;
    [self.view addSubview:self.coinNumBtn];
    [self.coinNumBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(22);
        make.bottom.mas_equalTo(-(SafeArea_H + 24));
        make.left.mas_equalTo(24);
    }];
    [self.view addSubview:self.rechargeBtn];
    [self.rechargeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(22);
        make.centerY.equalTo(self.coinNumBtn.mas_centerY);
        make.left .equalTo(self.coinNumBtn.mas_right).offset(6);
        make.width.mas_equalTo(36);
    }];
    [self.view addSubview:self.returnGiftBtn];
    [self.returnGiftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(132, 36));
        make.centerY.equalTo(self.coinNumBtn.mas_centerY);
        make.right.mas_equalTo(-20);
    }];
}

/// 数据的请求和绑定处理
- (void)bindData {
    self.selectedSeriesId = MWCache.hotChatCompoundHistorySeriesId;
    [self getNetData];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rechargeSuccessAction) name:GCNotification_RechargeSuccess object:nil];
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(applicationBecomeActive) name:UIApplicationDidBecomeActiveNotification object:nil];
}

/// 获取网络数据
- (void)getNetData {
    @weakify(self);
    [[[[self.api makeDataClass:GCHotChatCompondConfigModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCHotChatCompondConfigModel *model = (GCHotChatCompondConfigModel *)response.data;
        self.config = model;
        [self.coinNumBtn setTitle:@(model.coin / 100).stringValue forState:UIControlStateNormal];
        [self.items removeAllObjects];
        [self setupItemsWithModels:model.energyGiftConfig];
        if (self.defaultSelectIndex >= self.items.count) {
            self.defaultSelectIndex = 0;
        }
        [self.pageClient reloadPageClient:self.defaultSelectIndex];
        [self bringViewsFront];
        if (self.defaultSelectIndex > 0 && model.energyGiftConfig.count > self.defaultSelectIndex) {
            !self.changeBackgroundImageHandler ?: self.changeBackgroundImageHandler(model.energyGiftConfig[self.defaultSelectIndex].backgroundImage);
        }
        [self.view setPageStateWithResponseCode:response.code hasData:YES userInfo:nil];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.view setPageStateWithResponseCode:response.code hasData:self.config ? YES : NO userInfo:nil];
    }] getHotChatCompoundConfig];
}

/// 初始化pageClient的item
- (void)setupItemsWithModels:(NSArray<QX9_GCHotChatCompondModel_MY7 *> *)models {
    [models enumerateObjectsUsingBlock:^(QX9_GCHotChatCompondModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCHotChatFormulaViewController_MY7 *ctl = [[QX9_GCHotChatFormulaViewController_MY7 alloc] init];
        ctl.model = obj;
        @weakify(self);
        ctl.hasAddedGiftHandler = ^(BOOL hasAdded, QX9_GCHotChatFormulaViewController_MY7 *childCtl) {
            @strongify(self);
            if (self.pageClient.selectedItem.childViewController == childCtl) {
                self.returnGiftBtn.enabled = hasAdded;
            }
        };
        ctl.coinChangeHandler = ^(int64_t coin) {
            @strongify(self);
            [self.coinNumBtn setTitle:@(coin / 100).stringValue forState:UIControlStateNormal];
        };
        ctl.wakeupFailHandler = ^(int32_t seriesId){
            @strongify(self);
            self.selectedSeriesId = seriesId;
            [self getNetData];
        };
        AFPageItem *item = [self itemWithChildController:ctl content:obj.seriesName];
        [self.items addObject:item];
        if (obj.seriesId == self.selectedSeriesId) {
            self.defaultSelectIndex = idx;
        }
    }];
}

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content {
    AFPageItem *item = AFPageItem.new;
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeCustom];
    [btn setBackgroundImage:[GCIMModuleService imageNamed:@"hotchat_icon_tab_normal"] forState:UIControlStateNormal];
    [btn setTitle:content forState:UIControlStateNormal];
    [btn setTitleColor:[UIColor colorWithHexString:@"#FFFFFF" alpha:0.5] forState:UIControlStateNormal];
    btn.frame = CGRectMake(0, 0, 78, GCScaleFloat(30));
    btn.titleLabel.font = GCFont_Semibold(12);
    btn.userInteractionEnabled = NO;
    
    UIButton *selectBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [selectBtn setBackgroundImage:[GCIMModuleService imageNamed:@"hotchat_icon_tab_selected"] forState:UIControlStateNormal];
    [selectBtn setTitle:content forState:UIControlStateNormal];
    [selectBtn setTitleColor:[UIColor colorWithHexString:@"#FFFFFF" alpha:0.5] forState:UIControlStateNormal];
    selectBtn.frame = CGRectMake(0, 0, 78, GCScaleFloat(30));
    selectBtn.titleLabel.font = GCFont_Semibold(12);
    selectBtn.userInteractionEnabled = NO;
    
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = btn;
    item.selectedContent = selectBtn;
    return item;
}

/// 将一些控件放到上层
- (void)bringViewsFront {
    [self.view bringSubviewToFront:self.coinNumBtn];
    [self.view bringSubviewToFront:self.rechargeBtn];
    [self.view bringSubviewToFront:self.returnGiftBtn];
}

#pragma mark - Public

/// 缓存可能正在执行动画的子控制器
- (void)cacheCurrentAnimationView {
    AFPageItem *item = self.pageClient.selectedItem;
    self.currentShowCtl = (QX9_GCHotChatFormulaViewController_MY7 *)item.childViewController;
}

#pragma mark - Action

/// 充值
- (void)rechargeAction {
    UIViewController *ctl = [GCMineModuleService getRechangeViewController];
    !self.jump2VCHandler ?: self.jump2VCHandler(ctl);
    [self cacheCurrentAnimationView];
}

/// 礼物退回背包
- (void)returnGiftAction {
    if (self.pageClient.selectedIndex >= self.items.count) {
        return;
    }
    AFPageItem *item = [self.items objectAtIndex:self.pageClient.selectedIndex];
    QX9_GCHotChatFormulaViewController_MY7 *ctl = (QX9_GCHotChatFormulaViewController_MY7 *)item.childViewController;
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        [ctl returnAllGiftToPack];
        self.returnGiftBtn.enabled = NO;
        MWToast.show(@"退回成功");
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.showMsg(response.msg);
    }] reqHotChatReturnGiftWithSeriesId:ctl.model.seriesId];
}

/// 收到充值成功通知
- (void)rechargeSuccessAction {
    @weakify(self);
    [[[[self.api makeDataClass:GCWallet.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCWallet *wallet = (GCWallet *)response.data;
        [self.coinNumBtn setTitle:@(wallet.coin2 / 100).stringValue forState:UIControlStateNormal];
    }] makeFailureHandler:^(MWResponseModel *response) {
        MWToast.show(response.msg);
    }] getWalletBalance];
}

/// app从后台进入前台
- (void)applicationBecomeActive {
    AFPageItem *item = self.pageClient.selectedItem;
    QX9_GCHotChatFormulaViewController_MY7 *ctl = (QX9_GCHotChatFormulaViewController_MY7 *)item.childViewController;
    [ctl reStartAnimationIfNeed];
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return self.items.count;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    if (index > self.items.count -1 || self.items.count == 0) {
        return nil;
    }
    AFPageItem *item = [self.items objectAtIndex:index];
    return item;
}

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    if (index > self.items.count-1) {
        return;
    }
    AFPageItem *item = [self.items objectAtIndex:index];
    QX9_GCHotChatFormulaViewController_MY7 *ctl = (QX9_GCHotChatFormulaViewController_MY7 *)item.childViewController;
    NSNumber *exist = [MWCache.hotChatAlerts objectForKey:@(ctl.model.seriesId).stringValue];
    if (!exist.boolValue) {
        if (ctl.viewLoaded) {
            [ctl resetFirstGiftState];
            dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
                [ctl doGetFreeGfitAnimation];
            });
        } else {
            ctl.needShowGetGiftAnimation = YES;
        }
        NSMutableDictionary *dic = [NSMutableDictionary dictionaryWithDictionary:MWCache.hotChatAlerts];
        [dic setObject:@(YES) forKey:@(ctl.model.seriesId).stringValue];
        MWCache.hotChatAlerts = dic;
    }
    [ctl reStartAnimationIfNeed];
    !self.changeBackgroundImageHandler ?: self.changeBackgroundImageHandler(ctl.model.backgroundImage);
    self.returnGiftBtn.enabled = [ctl ifCanReturnGiftToPack];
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

/// 配置状态样式
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            make.backgroundColor(UIColor.clearColor);
            break;
            
        default:
            break;
    }
}

#pragma mark -Getter

// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        // pageClient
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.itemSpace = 10.5;
        configuration.insets = UIEdgeInsetsMake(0, 56, 0, 16);
        configuration.showScrollBar = NO;
        configuration.backgroundColor = UIColor.clearColor;
        configuration.frame = CGRectMake(0, 0, Screen_W, GCScaleFloat(44));
        CGFloat y = 0;
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, y, Screen_W, self.view.height)) parentController:self configuration:configuration];
        _pageClient.delegate = self;
        _pageClient.backgroundColor = UIColor.clearColor;
        UITableView *tableView = [_pageClient performSelector:@selector(tableView)];
        tableView.scrollEnabled = NO;
        tableView.allowsSelection = NO;
        tableView.backgroundColor = UIColor.clearColor;
        
        if (@available(iOS 13, *)) {
            tableView.automaticallyAdjustsScrollIndicatorInsets = NO;
        }
        if (@available(iOS 11.0, *)) {
            tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
        } else {
            self.automaticallyAdjustsScrollViewInsets = NO;
        }
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            UICollectionView *collectionView = [_pageClient performSelector:@selector(collectionView)];
            collectionView.allowsSelection = NO;
        });
    }
    return _pageClient;
}

- (NSMutableArray *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}

- (UIButton *)rechargeBtn {
    if (!_rechargeBtn) {
        _rechargeBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_rechargeBtn setTitle:@"充值" forState:UIControlStateNormal];
        [_rechargeBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _rechargeBtn.titleLabel.font = GCFont_Regular(12);
        _rechargeBtn.backgroundColor = [UIColor colorWithHexString:@"#FFFFFF" alpha:0.2];
        _rechargeBtn.layer.cornerRadius = 6.0f;
        [_rechargeBtn addTarget:self action:@selector(rechargeAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _rechargeBtn;
}

- (UIButton *)coinNumBtn {
    if (!_coinNumBtn) {
        _coinNumBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_coinNumBtn setImage:[GCIMModuleService imageNamed:@"airdrop_detail_coin"] forState:UIControlStateNormal];
        [_coinNumBtn setTitle:@"0" forState:UIControlStateNormal];
        [_coinNumBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _coinNumBtn.titleLabel.font = GCFont_GilroyRegular(14);
        _coinNumBtn.backgroundColor = UIColor.clearColor;
        _coinNumBtn.userInteractionEnabled = NO;
        [_coinNumBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:2];
    }
    return _coinNumBtn;
}

- (UIButton *)returnGiftBtn {
    if (!_returnGiftBtn) {
        _returnGiftBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_returnGiftBtn setTitle:@"礼物退回背包" forState:UIControlStateNormal];
        [_returnGiftBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_returnGiftBtn setTitleColor:[UIColor colorWithHexString:@"#FFFFFF" alpha:0.3] forState:UIControlStateDisabled];
        _returnGiftBtn.titleLabel.font = GCFont_Regular(14);
        _returnGiftBtn.backgroundColor = [UIColor colorWithHexString:@"#977AC5" alpha:0.28];
        _returnGiftBtn.layer.cornerRadius = 8.0f;
        _returnGiftBtn.layer.borderColor = [UIColor colorWithHexString:@"#9267D8" alpha:0.22].CGColor;
        [_returnGiftBtn addTarget:self action:@selector(returnGiftAction) forControlEvents:UIControlEventTouchUpInside];
        _returnGiftBtn.enabled = NO;
    }
    return _returnGiftBtn;
}

@end
