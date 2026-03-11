//
//  GCHistoryViewController.m
//  GCMine
//
//  Created by alfie on 2022/1/12.
//

#import "QX9_GCHistoryViewController_MY7.h"
#import "QX9_GCHistoryListViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDatabase.h>

@interface QX9_GCHistoryViewController_MY7 ()<AFPageClientDelegate>
///分页控制器
@property (nonatomic, strong) AFPageClient *pageClient;
@end

@implementation QX9_GCHistoryViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    // 清空谁看过我的角标
    GCConversation *conversation = [GCDatabase getConversationWithId:GCConversationId_Visitor type:(GCConversationTypeChat) createIfNotExit:NO];
    [GCBadgeService clearBadgeForConversation:conversation completion:nil];
    [self configSubviews];
}

#pragma mark -- UI

-(void)configSubviews{
    [self configPageClient];
    [self setupNavBar];
}
/// 配置导航栏按钮
- (void)setupNavBar {
    UIButton *btnBack = [[UIButton alloc] initWithFrame:CGRectMake(0, StatusBar_H, 44, 44)];
    [btnBack setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [btnBack addTarget:self action:@selector(leftClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:btnBack];
}

/// 配置pageClient
- (void)configPageClient {
    // pageClient
    AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
    configuration.scrollBarColor = UIColor.clearColor; // 设置滚动条颜色
    configuration.scrollBar_minW = 20;
    configuration.scrollBar_H = 3;
    configuration.scrollBar_bottomInset = 6;
    configuration.backgroundColor = UIColor.whiteColor;
    configuration.itemSpace = 20;
    
    CGFloat inset = (Screen_W - 72 * 2 - 16)/2.0;
    configuration.insets = UIEdgeInsetsMake(0, inset, 0, inset);
    
    self.pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, StatusBar_H, Screen_W, Screen_H - StatusBar_H)) parentController:self configuration:configuration];
    self.pageClient.delegate = self;
    [self.pageClient reloadData];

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
            QX9_GCHistoryListViewController_MY7 *vc = [[QX9_GCHistoryListViewController_MY7 alloc] init];
            vc.type = GCHistoryListTypeLookedMy;
            item.childViewController = vc;
            item.content = @"谁看过我";
        }
            break;
        case 1: {
            QX9_GCHistoryListViewController_MY7 *vc = [[QX9_GCHistoryListViewController_MY7 alloc] init];
            vc.type = GCHistoryListTypeMyLooked;
            item.childViewController = vc;
            item.content = @"我看过谁";
        }
            break;
           
        default: {
        }
            break;
    }
    return item;
}
- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) return NO;
    return YES;
}
/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
   
}
#pragma mark -- action
// 返回
-(void)leftClicked:(UIButton *)button{
    [self.navigationController popViewControllerAnimated:YES];
}
@end
