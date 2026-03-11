//
//  GCShieldSettingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCShieldSettingViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>

#import "QX9_GCBlackListSubViewController_MY7.h"
#import <GCPublic/GCMomentModuleService.h>

@interface QX9_GCShieldSettingViewController_MY7 ()<AFPageClientDelegate>

///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;

/// 返回按钮
@property (nonatomic, strong) UIButton * leftBtn;

@end

@implementation QX9_GCShieldSettingViewController_MY7
#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    [self setupView];
}

- (void)viewWillAppear:(BOOL)animated {

    [super viewWillAppear:animated];
    self.leftBtn.hidden = YES;
}

- (void)viewDidAppear:(BOOL)animated {

    [super viewDidAppear:animated];
    self.leftBtn.hidden = NO;
}


- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
   
    [self configPageClient];
    self.popGestureRecognizerOption = MWPopGestureRecognizerOptionDisable;
}
///初始化PageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.clearColor;
    
    CGFloat leftItemWidth = [@"屏蔽管理" boundingRectWithSize:CGSizeMake(300, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin attributes:@{NSFontAttributeName:GCFont_Semibold(18)} context:nil].size.width;
    
    CGFloat leftItemX = CGRectGetWidth(self.leftBtn.frame);
    CGFloat inset = Screen_W/2 - (leftItemWidth + configuration.itemSpace/2) - leftItemX;
    configuration.insets = UIEdgeInsetsMake(0, inset, 0, 0);

    configuration.itemSpace = 20;
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    UITableView *tableView = [self.pageClient performSelector:@selector(tableView)];
    tableView.scrollEnabled = NO;
    tableView.allowsSelection = NO;
    [self.pageClient reloadData];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.2 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        UICollectionView *collectionView = [self.pageClient performSelector:@selector(collectionView)];
        collectionView.allowsSelection = NO;;
    });

}

#pragma mark - AFPageClientDelegate
/// 返回item的数量
- (NSInteger)numberOfItemsInPageClient:(AFPageClient *)pageClient {
    return 2;
}

/// 构造item数据源，内部会自动缓存item以提升性能，如果需要更新数据源，需要调用reloadData
- (AFPageItem *)pageClient:(AFPageClient *)pageClient itemForPageAtIndex:(NSInteger)index {
    
    AFPageItem *item = AFPageItem.new;
    item.textColor = GCColor_Text4;
    item.selectedTextColor = GCColor_Text1;
    item.font = GCFont_Regular(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    
    switch (index) {
        case 0: {
            item.childViewController = [GCMomentModuleService getShieldViewController];
            item.content = @"屏蔽管理";
        }
            break;
           
        default: {
            item.childViewController = QX9_GCBlackListSubViewController_MY7.new;
            item.content = @"黑名单";
        }
            break;
    }
    return item;
}

- (UIView *)leftViewForSegmentInPageClient:(AFPageClient *)pageClient {
    return self.leftBtn;
}


#pragma mark- Event
- (void)backAction {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark- Getting
- (UIButton *)leftBtn {
    if (!_leftBtn) {
        _leftBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _leftBtn.frame = CGRectMake(0, StatusBar_H, 62, 44);
        [_leftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
        [_leftBtn addTarget:self action:@selector(backAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _leftBtn;
}

@end
