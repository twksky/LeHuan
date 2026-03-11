//
//  GCKnapsackViewController.m
//  GCMine
//
//  Created by Apple on 2023/3/22.
//

#import "QX9_GCKnapsackViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCKnapsackSegmentView_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import "QX9_GCKnapsackAllViewController_MY7.h"
#import "QX9_GCKnapsackGiftViewController_MY7.h"
#import "QX9_GCKnapsackMemberViewController_MY7.h"
#import "QX9_GCKnapsackPropViewController_MY7.h"
#import "QX9_GCKnapsackDecorationViewController.h"
#import "UIView+SDCorner.h"


@interface QX9_GCKnapsackViewController_MY7 ()<AFPageClientDelegate>

@property (nonatomic, strong) NSMutableArray * dataList;

//@property (nonatomic, strong) QX9_GCKnapsackSegmentView_MY7* segmentView;

@property (nonatomic, strong)UIImageView *bgImgV;

/** pageClient */
@property (nonatomic, strong) AFPageClient            *pageClient;

@property (nonatomic, strong) NSMutableArray *items;

@property (nonatomic, assign)NSInteger vcIndex;

@end

@implementation QX9_GCKnapsackViewController_MY7

- (instancetype)initWithIndex:(NSInteger)vcIndex
{
    self = [super init];
    {
        _vcIndex = vcIndex;
    }
    return self;
    
}

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
  //  self.statusBarStyle = MWStatusBarStyleLightContent;
    
    [self setupUI];
    //[self setupData];
    
    
    [self setupItems];
   
    
    [self switchVc:self.vcIndex];
    [self.pageClient reloadData];
    
    //[self.segmentView setSegmentIndex:self.vcIndex];
}


/// 初始化pageClient的item
- (void)setupItems {
    QX9_GCKnapsackAllViewController_MY7 *allCtl = [[QX9_GCKnapsackAllViewController_MY7 alloc] init];

    AFPageItem *closeItem = [self itemWithChildController:allCtl content:@"全部"];
    [self.items addObject:closeItem];
    
    QX9_GCKnapsackMemberViewController_MY7 *attentionCtl = [[QX9_GCKnapsackMemberViewController_MY7 alloc] init];
    AFPageItem *attentionItem = [self itemWithChildController:attentionCtl content:@"会员"];
    [self.items addObject:attentionItem];
    
    QX9_GCKnapsackGiftViewController_MY7 *giftCtl = [[QX9_GCKnapsackGiftViewController_MY7 alloc] init];
    AFPageItem *friendItem = [self itemWithChildController:giftCtl content:@"礼物"];
    [self.items addObject:friendItem];
    
    
    QX9_GCKnapsackPropViewController_MY7 *fansCtl = [[QX9_GCKnapsackPropViewController_MY7 alloc] init];
    AFPageItem *fansItem = [self itemWithChildController:fansCtl content:@"道具"];
    [self.items addObject:fansItem];
    
//    QX9_GCKnapsackDecorationViewController *deCtl = [[QX9_GCKnapsackDecorationViewController alloc] init];
//    AFPageItem *deItem = [self itemWithChildController:deCtl content:@"装扮"];
//    [self.items addObject:deItem];
    
}
#pragma mark- initUI

- (void)setupUI
{
    self.view.backgroundColor = UIColor.whiteColor;
    [self bgImgV];
    [self initNavigationItemWithTitle:@"我的背包" backgroundColor:[UIColor clearColor] showLine:NO];
    
    /*
    UIButton *backBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [backBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_white"]  forState:UIControlStateNormal];
    self.navigationItem.leftBarButtonItem = [[UIBarButtonItem alloc] initWithCustomView:backBtn];
    */
    
   

}

- (void)viewWillAppear:(BOOL)animated
{
    [super viewWillAppear:animated];
   // [self.navigationController.navigationBar setTitleTextAttributes:@{NSForegroundColorAttributeName : UIColor.whiteColor, NSFontAttributeName : GCFont_Semibold(18)}];
}


- (void)viewWillDisappear:(BOOL)animated
{
    [super viewWillDisappear:animated];
    
  //  [self.navigationController.navigationBar setTitleTextAttributes:@{NSForegroundColorAttributeName : GCColor_Text1, NSFontAttributeName : GCFont_Semibold(18)}];
}

#pragma mark - getter

// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.scrollBarColor = [UIColor colorWithHexString:@"#F44185"];
       
        configuration.scrollBar_minW = 15;
        configuration.scrollBar_H = 2.5;
        configuration.scrollBar_bottomInset = 6;
        configuration.insets = UIEdgeInsetsMake(0, 14, 0, 0);
        configuration.itemSpace = 20;
        configuration.frame = CGRectMake(0, 0, Screen_W, 40);
        configuration.backgroundColor = [UIColor clearColor];
        CGFloat offsetY = NaviBar_H+10;
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, offsetY, Screen_W, Screen_H - offsetY)) parentController:self configuration:configuration];
        _pageClient.backgroundColor = [UIColor clearColor];
        _pageClient.delegate = self;
       
      //  GCViewRadius(_pageClient.segmentView, 10);
    }
    return _pageClient;
}



//
//- (QX9_GCKnapsackSegmentView_MY7 *)segmentView
//{
//    if(!_segmentView){
//        _segmentView = [[QX9_GCKnapsackSegmentView_MY7 alloc] init];
//
//        WeakSelf(self)
//        _segmentView.itemClickBlk = ^(NSInteger index) {
//            [weakself switchVc:index];
//        };
//    }
//    return _segmentView;
//}

- (NSMutableArray *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}

- (UIImageView *)bgImgV
{
    if (!_bgImgV) {
        _bgImgV = UIImageView.new;
        _bgImgV.frame = CGRectMake(0, 0, Screen_W, 180);
        //_bgImgV.backgroundColor = [UIColor colorWithHexString:@"#FF3880"];
        _bgImgV.image = [GCHomeModuleService imageNamed:@"home_bg"];
        
        [self.view addSubview:_bgImgV];
        /*
        CGFloat height = NaviBar_H + 25 + 40;
        [_bgImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.offset(0);
            make.height.equalTo(@(height));
        }];*/
        
        UIView *bottomV = UIView.new;
        bottomV.backgroundColor = [UIColor whiteColor];
        bottomV.frame = CGRectMake(0, 0, Screen_W, 40);
        [_bgImgV addSubview:bottomV];
        
        [bottomV viewTopCornerRadius:16 borderColor:nil];
        [bottomV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.offset(0);
            make.left.right.offset(0);
            make.height.equalTo(@(40));
        }];
        
        
    }
    return _bgImgV;
}


#pragma mark - private

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content {
    
    AFPageItem *item = AFPageItem.new;
    item.textColor = [UIColor colorWithHexString:@"#707070"];
    item.selectedTextColor = [UIColor colorWithHexString:@"#FF6699"];
    item.font = GCFont_Regular(14);
    item.selectedFont = GCFont_Regular(14);
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = content;
    
    return item;
}

#pragma mark -AFPageClientDelegate
/// 必须实现， 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient
{
    return self.items.count;
}

/// 必须实现，构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadPageClient:
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index
{
    AFPageItem *item = [self.items objectAtIndex:index];
    return item;
}

- (void)pageClient:(AFPageClient *)pageClient didScrollHorizontal:(UIScrollView *)scrollView
{
    
}

- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index
{
   // [self.segmentView setSegmentIndex:index];
}


- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) return NO;
    return YES;
}

#pragma mark - actions

- (void)switchVc:(NSInteger)index
{
    //[self.pageClient reloadPageClient:<#(NSInteger)#>];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.1 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        [self.pageClient setSelectedIndex:index animated:YES];
    });
   
    
   
}

//返回事件
- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
    
}


@end
