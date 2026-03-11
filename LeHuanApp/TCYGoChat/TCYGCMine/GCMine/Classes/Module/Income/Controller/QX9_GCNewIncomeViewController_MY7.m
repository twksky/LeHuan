//
//  GCNewIncomeViewController.m
//  GCMine
//
//  Created by Apple on 2024/1/22.
//

#import "QX9_GCNewIncomeViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <AFPageClient/AFSegmentView.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCSubIncomeViewController_MY7.h"
#import "QX9_GCNewIncomeHeaderView_MY7.h"

#import "GCWallet.h"
#import "TCYGCApi+Mine.h"
#import "MWCache+MemoryAndDisk.h"


@interface QX9_GCNewIncomeViewController_MY7 ()<AFPageClientDelegate>
@property (nonatomic, strong) AFPageClient *pageClient;
@property (nonatomic ,strong) NSArray<AFPageItem *>* pageItemList;

@property (nonatomic, strong) QX9_GCNewIncomeHeaderView_MY7 *homeHeaderView;
@property (nonatomic, strong) GCWallet * walletData;


@property (nonatomic ,strong)QX9_GCSubIncomeViewController_MY7 *chatVc;
@property (nonatomic, strong)QX9_GCSubIncomeViewController_MY7 *activeVc;
@property (nonatomic, strong)QX9_GCSubIncomeViewController_MY7 *promotionVc;

@property (nonatomic, strong)UIImageView *topImgV;

@end

@implementation QX9_GCNewIncomeViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
   // self.hidesNavigationBar = YES;
    
    [self configPageClient];
    [self setupNavBar];
    
    [self requestData];

}


#pragma mark - lazy

/// 配置导航栏按钮
- (void)setupNavBar {

    [self initNavigationItemWithTitle:@"积分余额" backgroundColor:[UIColor clearColor] showLine:NO];
    self.view.backgroundColor = GCColor_Background;
    [self topImgV];
    
   // self.navigationView.backgroundColor = GCColor_Main;
    //self.navigationView.backgroundColor = [UIColor clearColor];
    
    /*
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"]  forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = [UIColor whiteColor];
    titleLab.text = @"积分余额";
    titleLab.font = GCFont_Regular(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.navigationView addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];*/
}

///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    //configuration.style = AFPageClientStylePullItem;
    //configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBarColor = [UIColor colorWithHexString:@"#333333"];
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.clearColor;
    configuration.insets = UIEdgeInsetsMake(0, 50, 0, 50);
    configuration.frame = CGRectMake(0,  0, Screen_W, 44);
    
    configuration.itemSpace = 20;
    configuration.headerViewScrollEnable = YES;
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, Screen_H-NaviBar_H )) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    self.pageClient.backgroundColor = [UIColor clearColor];
    [self.pageClient reloadData];
    self.pageClient.segmentView.backgroundColor = [UIColor clearColor];
    self.pageClient.scrollProxy.showsVerticalScrollIndicator = NO;
}


- (NSArray<AFPageItem*> *)pageItemList
{
    if (!_pageItemList) {
        
        QX9_GCSubIncomeViewController_MY7 *vc2 = QX9_GCSubIncomeViewController_MY7.new;
        vc2.type = GCSubIncomeType_ActiveData;
        self.activeVc = vc2;
        AFPageItem *item2 = [self itemWithChildController:vc2 withTitle:@"活跃详情"];
        
        
        
        QX9_GCSubIncomeViewController_MY7 *vc1 = QX9_GCSubIncomeViewController_MY7.new;
        vc1.type = GCSubIncomeType_ChatData;
        self.chatVc = vc1;
        
        NSString *text = MWCache.user.isMale ?  @"积分分析": @"聊天奖励";
        AFPageItem *item1 = [self itemWithChildController:vc1 withTitle:text];
        
       
        
        QX9_GCSubIncomeViewController_MY7 *vc3 = QX9_GCSubIncomeViewController_MY7.new;
        self.promotionVc = vc3;
        vc3.type = GCSubIncomeType_ProtoData;
        
        AFPageItem *item3 = [self itemWithChildController:vc3 withTitle:@"推广奖励"];
        if (MWCache.user.isMale) {
            _pageItemList = @[item1,item3];
           // _pageItemList = @[item2,item1,item3];
        }else{
            _pageItemList = @[item2,item1,item3];
        }
        
    }
    return _pageItemList;
}

- (QX9_GCNewIncomeHeaderView_MY7 *)homeHeaderView
{
    if (!_homeHeaderView) {
        CGFloat height = [QX9_GCNewIncomeHeaderView_MY7 height];
        _homeHeaderView = [[QX9_GCNewIncomeHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, height)];
    }
    return _homeHeaderView;
}

- (AFPageItem *)itemWithChildController:(UIViewController *)childVC withTitle:(NSString *)title
{
    AFPageItem *item = AFPageItem.new;
    item.textColor = [UIColor colorWithHexString:@"#999999"];
    item.selectedTextColor = [UIColor colorWithHexString:@"#333333"];;
    item.font = GCFont_Semibold(14);
    item.selectedFont = GCFont_Semibold(16);
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childVC;
    item.content = title;
    return item;
}

- (UIImageView *)topImgV
{
    if (!_topImgV) {
        _topImgV = UIImageView.new;
        _topImgV.image = [GCMineModuleService imageNamed:@"income_top_bg"];
        [self.view insertSubview:_topImgV atIndex:0];
        CGFloat height = 0.57*Screen_W;
        [_topImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.offset(0);
            make.height.equalTo(@(height));
        }];
    }
    return _topImgV;
}


#pragma mark - AFPageClientDelegate

/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return self.pageItemList.count;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    AFPageItem *item = self.pageItemList[index];
    return item;
}

- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) return NO;
    return YES;
}

- (UIView *)headerViewForPageClient:(AFPageClient *)pageClient {
    return self.homeHeaderView;
}


#pragma mark - actions

/// 返回上一级
- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


#pragma mark - data

/// 加载数据
- (void)requestData {
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCWallet * model = response.data;
            self.walletData = model;
            [self.homeHeaderView updateWithWalletData:model];
            
        } else {
            MWToast.showMsg(response.msg);
        }
    }]getWalletBalance];
}





@end
