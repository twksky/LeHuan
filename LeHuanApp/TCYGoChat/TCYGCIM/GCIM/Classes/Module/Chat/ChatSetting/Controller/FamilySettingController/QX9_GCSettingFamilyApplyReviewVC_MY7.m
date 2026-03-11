//
//  GCSettingFamilyApplyReviewVC.m
//  GCIM
//
//  Created by xqh on 2022/2/22.
//

#import "QX9_GCSettingFamilyApplyReviewVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFPageClient/AFPageClient.h>
#import "QX9_GCSettingFamilyApplySubVC_MY7.h"

@interface QX9_GCSettingFamilyApplyReviewVC_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;

@property (nonatomic, assign) int64_t badgeCount;

@end

@implementation QX9_GCSettingFamilyApplyReviewVC_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.title = @"申请审核";
    self.view.backgroundColor = [UIColor whiteColor];
    [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(updateApplyBadge:) name:GCNotification_FamilyApplyBadge object:nil];
    
    [self bindData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

}


- (void)bindData {
    [self setupItems];
    [self.pageClient reloadData];
}

/// 初始化pageClient的item
- (void)setupItems {
    
    NSArray *array =  @[@"加入申请",@"退出申请"];
    
    [array enumerateObjectsUsingBlock:^(id _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCSettingFamilyApplySubVC_MY7 *applyVC = [[QX9_GCSettingFamilyApplySubVC_MY7 alloc] init];
        applyVC.type = idx;
        applyVC.familyId = self.chatVm.conversation.conversationId;
        AFPageItem *item = [self itemWithChildController:applyVC content:obj];
        [self.items addObject:item];
    }];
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
    normalLabel.font = GCFont_Regular(12);
    normalLabel.frame = CGRectMake(0, 0, 64, 21);
    
    UILabel *selectLabel = [[UILabel alloc] init];
    selectLabel.text = content;
    selectLabel.textColor = GCColor_Text1;
    selectLabel.textAlignment = NSTextAlignmentCenter;
    selectLabel.font = GCFont_Regular(12);
    selectLabel.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    selectLabel.layer.cornerRadius = 10.5;
    selectLabel.layer.masksToBounds = YES;
    selectLabel.frame = CGRectMake(0, 0, 64, 21);
    
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = normalLabel;
    item.selectedContent = selectLabel;
    return item;
}

- (void)updateApplyBadge:(NSNotification *)noti {
    NSNumber *badge = noti.object;
    self.badgeCount = badge.longLongValue;
    dispatch_async(dispatch_get_main_queue(), ^{
        [self.pageClient reloadBadgeAtIndex:0];
    });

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

/// 手势x方向回调
- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if (pageClient.selectedIndex == 0 && velocity.x > 0) {
        return NO;
    }
    return YES;
}

- (AFPageItemBadge *)pageClient:(AFPageClient *)pageClient badgeForItemAtIndex:(NSInteger)index {
    if (self.badgeCount == 0) {
        return nil;
    }

    AFPageItemBadge *badgeItem = [AFPageItemBadge new];
    badgeItem.backgroundColor = [UIColor colorWithHexString:@"F53A67"];
    badgeItem.font = GCFont_GilroyMedium(9);
    badgeItem.cornerRadius = 8;
    badgeItem.borderWidth = 2;
    badgeItem.borderColor = UIColor.whiteColor;
    badgeItem.content = self.badgeCount > 99 ? @"99+" : [NSString stringWithFormat:@"%lld",self.badgeCount];
    badgeItem.contentInsets = UIEdgeInsetsMake(0, 3, 0, 3);
    badgeItem.offset = CGPointMake(5, 8);
    return badgeItem;
}



#pragma mark - Getter

// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        // pageClient
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.backgroundColor = [UIColor whiteColor];
        configuration.itemSpace = 9;
        configuration.insets = UIEdgeInsetsMake(0, 16, 0, 16);
        configuration.scrollBar_bottomInset = 6;
        configuration.showScrollBar = NO;
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, NaviBar_H, Screen_W, Screen_H-NaviBar_H)) parentController:self configuration:configuration];
        _pageClient.delegate = self;
    }
    return _pageClient;
}

- (NSMutableArray *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}

@end
