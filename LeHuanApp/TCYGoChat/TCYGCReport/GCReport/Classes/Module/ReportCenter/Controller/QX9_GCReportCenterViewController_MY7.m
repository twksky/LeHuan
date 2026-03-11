//
//  GCReportCenterViewController.m
//  GCReport
//
//  Created by alfie on 2022/8/2.
//

#import "QX9_GCReportCenterViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFPageClient/AFPageClient.h>
#import "QX9_GCReportCenterItemViewController_MY7.h"

@interface QX9_GCReportCenterViewController_MY7 () <AFPageClientDelegate>

/** pageClient */
@property (nonatomic, strong) AFPageClient            *pageClient;

@end


@implementation QX9_GCReportCenterViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];

    [self initNavigationItemWithTitle:@"举报中心" backgroundColor:UIColor.whiteColor showLine:NO];
    self.statusBarStyle = MWStatusBarStyleDarkContent;
    [self configSubViews];
}


#pragma mark - 配置UI
- (void)configSubViews {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.scrollBarColor = GCColor_Text1;
    configuration.scrollBar_minW = 15;
    configuration.scrollBar_H = 2.5;
    configuration.scrollBar_bottomInset = 6;
    configuration.insets = UIEdgeInsetsMake(0, 14, 0, 0);
    configuration.itemSpace = 20;
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, Screen_H - NaviBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    [self.pageClient reloadPageClient:0];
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
    item.font = GCFont_Semibold(16);
    item.selectedFont = GCFont_Semibold(18);
    item.backgroundColor = [UIColor clearColor];
    QX9_GCReportCenterItemViewController_MY7 *childVc = QX9_GCReportCenterItemViewController_MY7.new;
    childVc.type = index + 1;
    item.childViewController = childVc;
    item.content = index ? @"被人举报" : @"我的举报";
    return item;
}

- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) return NO;
    return YES;
}


@end
