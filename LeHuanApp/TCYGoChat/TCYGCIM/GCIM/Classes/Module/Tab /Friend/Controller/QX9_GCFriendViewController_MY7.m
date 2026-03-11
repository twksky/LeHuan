//
//  GCFriendViewController.m
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCFriendViewController_MY7.h"
#import <AFPageClient/AFPageClient.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCFriendItemViewController_MY7.h"
#import "QX9_GCFriendContactViewController_MY7.h"
#import "UIColor+YYAdd.h"
#import "UIImage+YYAdd.h"



@interface QX9_GCFriendViewController_MY7 () <AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;
//右上角排序按钮
@property (nonatomic, strong) UIButton *orderBtn;
//亲密列表Controller
@property (nonatomic, strong) QX9_GCFriendItemViewController_MY7 *closeCtl;

@end

@implementation QX9_GCFriendViewController_MY7

- (void)dealloc {
    
}

/// 初始化到指定的索引
/// @param index 指定索引
- (instancetype)initWithDefaultIndex:(NSInteger)index {
    if (self = [super init]) {
        self.defaultIndex = index;
    }
    return self;
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.needShowNavBar) {
        self.title = @"好友";
    }
}

- (void)viewDidDisappear:(BOOL)animated {
    [super viewDidDisappear:animated];
    [MWAudioPlayer stop];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    self.view.backgroundColor = UIColor.clearColor;
    [self setupItems];
    [self.pageClient reloadData];
    
//    self.orderBtn.hidden = self.defaultIndex != 0;
    self.orderBtn.hidden = YES;
    [self.pageClient setSelectedIndex:self.defaultIndex animated:NO];
}

/// 初始化pageClient的item
- (void)setupItems {
    QX9_GCFriendItemViewController_MY7 *closeCtl = [[QX9_GCFriendItemViewController_MY7 alloc] initWithStyle:UITableViewStylePlain];
    closeCtl.itemType = GCFriendItemTypeClose;
    closeCtl.superController = self;
    self.closeCtl = closeCtl;
    AFPageItem *closeItem = [self itemWithChildController:closeCtl content:@"亲密"];
    [self.items addObject:closeItem];
    
    QX9_GCFriendContactViewController_MY7 *friendCtl = [[QX9_GCFriendContactViewController_MY7 alloc] initWithStyle:UITableViewStyleGrouped];
    friendCtl.superController = self;
    AFPageItem *friendItem = [self itemWithChildController:friendCtl content:@"好友"];
    [self.items addObject:friendItem];
    
    QX9_GCFriendItemViewController_MY7 *attentionCtl = [[QX9_GCFriendItemViewController_MY7 alloc] initWithStyle:UITableViewStylePlain];
    attentionCtl.itemType = GCFriendItemTypeAttention;
    attentionCtl.superController = self;
    AFPageItem *attentionItem = [self itemWithChildController:attentionCtl content:@"关注"];
    [self.items addObject:attentionItem];
    
    QX9_GCFriendItemViewController_MY7 *fansCtl = [[QX9_GCFriendItemViewController_MY7 alloc] initWithStyle:UITableViewStylePlain];
    fansCtl.itemType = GCFriendItemTypeFans;
    fansCtl.superController = self;
    AFPageItem *fansItem = [self itemWithChildController:fansCtl content:@"粉丝"];
    [self.items addObject:fansItem];
    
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
    normalLabel.frame = CGRectMake(0, 0, 40, 21);
    
    UILabel *selectLabel = [[UILabel alloc] init];
    selectLabel.text = content;
    selectLabel.textColor = GCColor_Text1;
    selectLabel.textAlignment = NSTextAlignmentCenter;
    selectLabel.font = GCFont_Regular(12);
    selectLabel.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    selectLabel.layer.cornerRadius = 10.5;
    selectLabel.layer.masksToBounds = YES;
    selectLabel.frame = CGRectMake(0, 0, 40, 21);
    
    item.backgroundColor = [UIColor clearColor];
    item.childViewController = childController;
    item.content = normalLabel;
    item.selectedContent = selectLabel;
    return item;
}

- (void)orderAction {
    [UIView animateWithDuration:0.2 animations:^{
        self.orderBtn.transform = CGAffineTransformRotate(self.orderBtn.transform, M_PI);
    }];
    [self.closeCtl changeOrderType];
}

- (void)setDefaultIndex:(NSInteger)defaultIndex {
    _defaultIndex = defaultIndex;
    [self.pageClient setSelectedIndex:self.defaultIndex animated:NO];
}

#pragma mark - GCFriendDataInteractPotocol

- (void)friendDataInteractType:(GCFriendInteractType)type model:(id)model {
    [self.items enumerateObjectsUsingBlock:^(AFPageItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        id<GCFriendDataInteractPotocol> childController = (id<GCFriendDataInteractPotocol>)obj.childViewController;
        [childController friendDataInteractType:type model:model];
    }];
}

- (void)reloadAllData {
    [self.items enumerateObjectsUsingBlock:^(AFPageItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        id<GCFriendDataInteractPotocol> childController = (id<GCFriendDataInteractPotocol>)obj.childViewController;
        [childController reloadAllData];
    }];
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

/// 选中Item的回调
- (void)pageClient:(AFPageClient *)pageClient didSelectItemAtIndex:(NSInteger)index {
    //处理需要停止播放的音频
    [MWAudioPlayer stop];
//    self.orderBtn.hidden = index != 0;
}

/// 手势x方向回调
- (BOOL)pageClient:(AFPageClient *)pageClient horizontalScrollEnableWithGestureRecognizer:(UIGestureRecognizer *)gestureRecognizer {
    UIPanGestureRecognizer *pan = (UIPanGestureRecognizer *)gestureRecognizer;
    CGPoint velocity = [pan velocityInView:pan.view];
    if ((pageClient.selectedIndex == 0 && velocity.x > 0) || (pageClient.selectedIndex == 3 && velocity.x < 0)) {
        return NO;
    }
    return YES;
}

/// 自定义头部菜单栏的rightView
- (UIView *)rightViewForSegmentInPageClient:(AFPageClient *)pageClient {
    UIView *view = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 38, 22)];
    [view addSubview:self.orderBtn];
    self.orderBtn.frame = CGRectMake(0, 0, 22, 22);
    return view;
}

#pragma mark -Getter

// 分页控件
-(AFPageClient *)pageClient{
    if (!_pageClient) {
        // pageClient
        AFSegmentConfiguration *configuration = AFSegmentConfiguration.new;
        configuration.itemSpace = 10;
        configuration.insets = UIEdgeInsetsMake(0, 12, 0, 16);
//        configuration.scrollBar_bottomInset = 6;
        configuration.showScrollBar = NO;
        configuration.backgroundColor = UIColor.clearColor;
        CGFloat y = 0;
        if (self.needShowNavBar) {
            y = NaviBar_H-10;
        }
        _pageClient = [[AFPageClient alloc] initWithFrame:(CGRectMake(0, y, Screen_W, Screen_H-BottomBar_H)) parentController:self configuration:configuration];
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

- (UIButton *)orderBtn {
    if (!_orderBtn) {
        _orderBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        UIImage *image = [[GCIMModuleService imageNamed:@"setting_icon_next_black"] imageByRotateRight90];
        [_orderBtn setImage:image forState:UIControlStateNormal];
        [_orderBtn addTarget:self action:@selector(orderAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _orderBtn;
}

@end
