//
//  GCFamilyRankingViewController.m
//  GCIM
//
//  Created by HuanZheng on 2022/3/3.
//

#import "QX9_GCFamilyRankingViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCFamilyRankingBgView_MY7.h"
#import "QX9_GCFamilyRankingListController_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCFamilyRankingViewController_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;
//背景图
@property (nonatomic, strong) QX9_GCFamilyRankingBgView_MY7 *bgView;
@end

@implementation QX9_GCFamilyRankingViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setupViews];
    [self bindData];
}

- (void)viewDidAppear:(BOOL)animated {
    [super viewDidAppear:animated];
    MWCache.isInChatVc = YES;
}

- (void)setupViews {
    [self.navigationController setNavigationBarHidden:YES animated:NO];
    self.view.backgroundColor = UIColor.clearColor;
    [self.view addSubview:self.bgView];
}

- (void)bindData {
    [self setupPageItems];
    [self.pageClient reloadData];
}

- (void)setupPageItems {
    QX9_GCFamilyRankingListController_MY7 *ctl = [[QX9_GCFamilyRankingListController_MY7 alloc] init];
    ctl.rankType = GCFamilyRankingTypeCharm;
    ctl.familyId = self.familyId;
    ctl.jump2ViewControllerHandler = self.jump2ViewControllerHandler;
    AFPageItem *item1 = [self itemWithChildController:ctl content:@"魅力榜"];
    [self.items addObject:item1];
    
    QX9_GCFamilyRankingListController_MY7 *ctl2 = [[QX9_GCFamilyRankingListController_MY7 alloc] init];
    ctl2.rankType = GCFamilyRankingTypeWealth;
    ctl2.familyId = self.familyId;
    ctl2.jump2ViewControllerHandler = self.jump2ViewControllerHandler;
    AFPageItem *item2 = [self itemWithChildController:ctl2 content:@"富豪榜"];
    [self.items addObject:item2];
    //先进行屏蔽，产品还没搞清楚逻辑
//    GCFamilyRankingListController *ctl3 = [[GCFamilyRankingListController alloc] init];
//    ctl3.rankType = GCFamilyRankingTypeLove;
//    ctl3.familyId = self.familyId;
//    ctl3.jump2ViewControllerHandler = self.jump2ViewControllerHandler;
//    AFPageItem *item3 = [self itemWithChildController:ctl3 content:@"恩爱榜"];
//    [self.items addObject:item3];
}

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content {
    AFPageItem *item = AFPageItem.new;
    UILabel *normalLabel = [[UILabel alloc] init];
    normalLabel.text = content;
    normalLabel.textColor = GCColor_Text4;
    normalLabel.textAlignment = NSTextAlignmentCenter;
    normalLabel.font = GCFont_Regular(14);
    normalLabel.frame = CGRectMake(0, 0, 45, 22);
    
    UILabel *selectLabel = [[UILabel alloc] init];
    selectLabel.text = content;
    selectLabel.textColor = GCColor_Text1;
    selectLabel.textAlignment = NSTextAlignmentCenter;
    selectLabel.font = GCFont_Bold(14);
    selectLabel.frame = CGRectMake(0, 0, 45, 22);
    
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = normalLabel;
    item.selectedContent = selectLabel;
    return item;
}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return self.items.count;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = [self.items objectAtIndex:index];
    return item;
}

#pragma mark -Getter

// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        // pageClient
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.showScrollBar = NO;
        configuration.backgroundColor = UIColor.clearColor;
        configuration.insets = UIEdgeInsetsMake(0, 8, 0, 0);
        configuration.itemSpace = 16;
        
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, 10, Screen_W, Screen_W * 386 / 375.0)) parentController:self configuration:configuration];
        _pageClient.delegate = self;
        UITableView *tableView = [_pageClient performSelector:@selector(tableView)];
        tableView.scrollEnabled = NO;
        tableView.allowsSelection = NO;
        tableView.backgroundColor = UIColor.clearColor;
        _pageClient.backgroundColor = UIColor.clearColor;
        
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

- (QX9_GCFamilyRankingBgView_MY7 *)bgView {
    if (!_bgView) {
        _bgView = [[QX9_GCFamilyRankingBgView_MY7 alloc] initWithFrame:CGRectZero];
    }
    return _bgView;
}

@end
