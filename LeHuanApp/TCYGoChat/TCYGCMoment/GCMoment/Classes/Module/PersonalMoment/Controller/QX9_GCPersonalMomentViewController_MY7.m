//
//  GCPersonalMomentViewController.m
//  GCMoment
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCPersonalMomentViewController_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCMomentPhotosCell_MY7.h"
#import "QX9_GCMomentSignatureCell_MY7.h"
#import "QX9_GCMomentVideoCell_MY7.h"
#import <GCPublic/GCMomentModuleService.h>
#import "QX9_GCMomentListItemHelper_MY7.h"
#import <GCPublic/GCApi+Moment.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import "TCYGCMomentSyncCenter.h"
#import "QX9_GCMomentPublishView_MY7.h"
#import "QX9_GCMomentPublishManager_MY7.h"

@interface QX9_GCPersonalMomentViewController_MY7 ()<GCMomentListItemHelperProtocol, MWPageStateDelegate>
//逻辑处理类
@property (nonatomic, strong) QX9_GCMomentListItemHelper_MY7 *itemHelper;
//发布入口
@property (nonatomic, strong) QX9_GCMomentPublishView_MY7 *publishView;
//数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//总数
@property (nonatomic, assign) NSUInteger totalNum;
/// 注销毛玻璃
@property(nonatomic, strong) UIVisualEffectView *effectView;
@end

@implementation QX9_GCPersonalMomentViewController_MY7

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [[GCMomentSyncCenter shareInstance] removeObserver:self];
}

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

/// view布局相关初始化
- (void)setupViews {
    self.view.backgroundColor = UIColor.whiteColor;
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"暂无动态").image([GCMomentModuleService imageNamed:@"moment_icon_list_empty"]);;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.allowsSelection = NO;
    self.tableView.tableFooterView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
    [self.tableView registerClass:[QX9_GCMomentPhotosCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentSignatureCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class)];
    [self.tableView registerClass:[QX9_GCMomentVideoCell_MY7 class] forCellReuseIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class)];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.right.bottom.mas_equalTo(0);
    }];
    @weakify(self);
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
    [self.view addSubview:self.publishView];
    [self.publishView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(44, 44));
        make.right.mas_equalTo(-12);
        make.bottom.mas_equalTo(-40);
    }];
}

/// 数据相关初始化
- (void)bindData {
    [self updateTitle];
    [self getNetData:NO];
    @weakify(self);
    [[GCMomentSyncCenter shareInstance] registerObserver:self changeHandler:^(GCMomentSyncEvent event, int64_t uid, NSUInteger num, BOOL state) {
        if (event != GCMomentSyncEventBlock &&  event != GCMomentSyncEventDelete) {
            return;
        }
        __block GCMomentBaseCellItem *targetItem = nil;
        [weak_self.dataSource enumerateObjectsUsingBlock:^(GCMomentBaseCellItem*  _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            if (obj.momentId == uid) {
                targetItem = obj;
                *stop = YES;
            }
        }];
        if (targetItem) {
            [weak_self.dataSource removeObject:targetItem];
            weak_self.totalNum -= 1;
            [weak_self updateTitle];
            [weak_self.tableView reloadData];
            if (weak_self.dataSource.count == 0) {
                [weak_self.tableView reloadPageState:MWPageStateEmptyData];
            }
        }
    }];
    self.publishView.hidden = self.owner.userId != MWCache.user.userId;
    if (self.owner.userId == MWCache.user.userId) {
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(publishMomentSuccessAction) name:GCNotification_SendMomentSuccess object:nil];
    }
}

/// 请求网络数据
/// @param isLoadNext 是否为加载更多
- (void)getNetData:(BOOL)isLoadNext {
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
    }
    @weakify(self);
    [[[[self.api makeDataClass:GCMomentListModel.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        GCMomentListModel *listModel = (GCMomentListModel *)response.data;
        if (!isLoadNext) {
            [self.dataSource removeAllObjects];
            self.tableView.mj_footer = nil;
            [self.tableView setPageStateWithResponseCode:response.code hasData:listModel.items.count userInfo:nil];
        }
        [listModel.items enumerateObjectsUsingBlock:^(QX9_GCMomentModel_MY7 * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
            obj.owner = self.owner;
        }];
        if (listModel.total) {
            self.totalNum = listModel.total;
            [self updateTitle];
        }
        NSArray *items = [self.itemHelper itemsTransformFromModels:listModel.items];
        [self.dataSource addObjectsFromArray:items];
        if (listModel.hasNext) {
            [self addTableViewRefreshFooter];
        }
        [self.tableView refreshSuccessWithNextPosition:listModel.nextPos];
        
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
        if (!isLoadNext && self.dataSource.count == 0) {
            [self.tableView setPageStateWithResponseCode:response.code hasData:NO userInfo:nil];
        }
        // 用户已注销
        if (response.code == GCResponseCodeAccountRevoked) {
            // 注销弹窗
            [self showRevokedView];
        }
        else{
            self.effectView.hidden = YES;
        }
    }] getPersonalMomentWithPos:self.tableView.nextPosition size:20 userId:self.owner.userId];
}

/// 加载更多添加
- (void)addTableViewRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

/// 更新标题
- (void)updateTitle {
    NSString *title = @"";
    if (self.owner.userId == MWCache.user.userId) {
        title = @"我的动态";
    } else {
        title = self.owner.gender == GCGenderTypeMale ? @"他的动态" : @"她的动态";
    }
    title = [NSString stringWithFormat:@"%@(%lu)", title, self.totalNum];
    [self initNavigationItemWithTitle:title backgroundColor:UIColor.whiteColor showLine:NO];
}

/// 动态发布成功
- (void)publishMomentSuccessAction {
    [self.tableView.mj_header beginRefreshing];
}

#pragma mark - MWPageStateDelegate

- (void)pageView:(UIView *)pageView btnActionForPageState:(MWPageState)state {
    switch (state) {
        case MWPageStateFailed:
        case MWPageStateNetworkUnreachable:
        case MWPageStateServiceUnreachable:
            [self getNetData:NO];
            break;
            
        default:
            break;
    }
}

#pragma mark - UITableViewDataSource && UITableViewDelegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    GCMomentBaseCellItem *item = [self.dataSource objectAtIndex:indexPath.row];
    item.cellLocation = GCMomentListCellLocation_OtherUser;
    if (!item) {
        return UITableViewCell.new;
    }
    QX9_GCMomentBaseCell_MY7 *cell = nil;
    switch (item.type) {
        case GCMomentListCellTypePhoto:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentPhotosCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeVideo:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentVideoCell_MY7.class) forIndexPath:indexPath];
            break;
        case GCMomentListCellTypeSignature:
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMomentSignatureCell_MY7.class) forIndexPath:indexPath];
            break;
        default:
            cell = QX9_GCMomentBaseCell_MY7.new;
            break;
    }
    if (indexPath.row == self.dataSource.count-1) {
        item.isShowLine = NO;
    }
    [cell reloadWithItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 240.f;
}

#pragma mark - Getter

- (QX9_GCMomentListItemHelper_MY7 *)itemHelper {
    if (!_itemHelper) {
        _itemHelper = [[QX9_GCMomentListItemHelper_MY7 alloc] init];
        _itemHelper.target = self;
        _itemHelper.businessType = GCMomentItemHelperBusinessTypePersonal;
    }
    return _itemHelper;
}

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (QX9_GCMomentPublishView_MY7 *)publishView {
    if (!_publishView) {
        _publishView = [[QX9_GCMomentPublishView_MY7 alloc] initWithFrame:CGRectZero];
        @weakify(self);
        _publishView.clickHandler = ^{
            @strongify(self);
            [[QX9_GCMomentPublishManager_MY7 shareInstance] startByPickImagesFromVC:self];
        };
    }
    return _publishView;
}
// 毛玻璃
-(UIVisualEffectView *)effectView{
    if (!_effectView) {
        _effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:20]];
        _effectView.frame = self.view.bounds;
        [self.view addSubview:_effectView];
    }
    return _effectView;
}
#pragma mark - event
// 展示注销弹窗
-(void)showRevokedView{
    WeakSelf(self);
    self.effectView.hidden = NO;
    [self.view bringSubviewToFront:self.effectView];
    [MWAlerter alertTitle:@"用户已注销" msg:@"人海茫茫，有缘再见！" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        StrongSelf(self);
        // 需求：已注销的情况下，如果上一个页面是他人用户详情页，直接跳过，避免在详情页再次弹出注销弹窗
        int index = (int)[[self.navigationController viewControllers]indexOfObject:self];
        if (index - 1 > 0) {
            if ([[self.navigationController.viewControllers objectAtIndex:index - 1] isKindOfClass:NSClassFromString(@"QX9_GCOtherUserInfoViewController_MY7")]) {
                if (index - 2 > 0) {
                    [self.navigationController popToViewController:[self.navigationController.viewControllers objectAtIndex:(index -2)] animated:YES];
                    return;
                }
            }
        }
        [self.navigationController popViewControllerAnimated:YES];
    } hideWhenTouchOutside:NO];
}
@end
