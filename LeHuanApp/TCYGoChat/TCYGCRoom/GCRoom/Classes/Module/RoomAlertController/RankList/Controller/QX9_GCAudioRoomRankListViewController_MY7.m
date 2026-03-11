//
//  GCAudioRoomRankListViewController.m
//  GCRoom
//
//  Created by 桓征 on 2022/3/29.
//

#import "QX9_GCAudioRoomRankListViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFPageClient/AFPageClient.h>
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCAudioRoomRankDetailViewController_MY7.h"
#import "NSString+YYAdd.h"

@interface QX9_GCAudioRoomRankListViewController_MY7 ()<AFPageClientDelegate>
//分页容器
@property (nonatomic, strong) AFPageClient *pageClient;
//分页对应Model
@property (nonatomic, strong) NSMutableArray *items;
//背景图
@property (nonatomic, strong) UIImageView *bgView;
@end

@implementation QX9_GCAudioRoomRankListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    if (self.parentViewController) {
        self.hidesNavigationBar = YES;
    }
}

/// view初始化和布局
- (void)setupViews {
    [self.navigationController setNavigationBarHidden:YES animated:NO];
//    self.view.backgroundColor = UIColor.clearColor;
    [self.view addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
}

/// 数据初始化和绑定
- (void)bindData {
    [self setupPageItems];
    [self.pageClient reloadPageClient:self.selectedIndex];
}

/// pageClient数据建立
- (void)setupPageItems {
    QX9_GCAudioRoomRankDetailViewController_MY7 *ctl2 = [[QX9_GCAudioRoomRankDetailViewController_MY7 alloc] init];
    ctl2.rankType = GCAudioRoomRankTypeSend;
    ctl2.roomId = self.roomId;
    ctl2.roomMode = self.roomMode;
    ctl2.didSelectHandler = self.didSelectHandler;
    AFPageItem *item2 = [self itemWithChildController:ctl2 content:@"送礼榜"];
    [self.items addObject:item2];
    
    QX9_GCAudioRoomRankDetailViewController_MY7 *ctl = [[QX9_GCAudioRoomRankDetailViewController_MY7 alloc] init];
    ctl.rankType = GCAudioRoomRankTypeRecieve;
    ctl.roomId = self.roomId;
    ctl.roomMode = self.roomMode;
    ctl.didSelectHandler = self.didSelectHandler;
    AFPageItem *item1 = [self itemWithChildController:ctl content:@"收礼榜"];
    [self.items addObject:item1];

    QX9_GCAudioRoomRankDetailViewController_MY7 *ctl3 = [[QX9_GCAudioRoomRankDetailViewController_MY7 alloc] init];
    ctl3.rankType = GCAudioRoomRankTypeOnline;
    ctl3.roomId = self.roomId;
    ctl3.roomMode = self.roomMode;
    ctl3.didSelectHandler = self.didSelectHandler;
    AFPageItem *item3 = [self itemWithChildController:ctl3 content:@"在线用户"];
    [self.items addObject:item3];
}

/// 创建AFPageItem
/// @param childController 对应的控制器
/// @param content 内容
- (AFPageItem *)itemWithChildController:(UIViewController *)childController content:(NSString *)content {
    CGFloat width = [content widthForFont:GCFont_Bold(14)];
    AFPageItem *item = AFPageItem.new;
    UILabel *normalLabel = [[UILabel alloc] init];
    normalLabel.text = content;
    normalLabel.textColor = GCColor_Text4;
    normalLabel.textAlignment = NSTextAlignmentCenter;
    normalLabel.font = GCFont_Regular(14);
    normalLabel.frame = CGRectMake(0, 0, width+2, 22);
    
    UILabel *selectLabel = [[UILabel alloc] init];
    selectLabel.text = content;
    selectLabel.textColor = GCColor_Text1;
    selectLabel.textAlignment = NSTextAlignmentCenter;
    selectLabel.font = GCFont_Bold(14);
    selectLabel.frame = CGRectMake(0, 0, width+2, 22);
    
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
-(AFPageClient *)pageClient {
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
    }
    return _pageClient;
}

- (NSMutableArray *)items {
    if (!_items) {
        _items = [NSMutableArray array];
    }
    return _items;
}

- (UIImageView *)bgView {
    if (!_bgView) {
        _bgView = [[UIImageView alloc] initWithFrame:CGRectZero];
        _bgView.image = [GCRoomModuleService imageNamed:@"room_rank_bg"];
    }
    return _bgView;
}

@end
