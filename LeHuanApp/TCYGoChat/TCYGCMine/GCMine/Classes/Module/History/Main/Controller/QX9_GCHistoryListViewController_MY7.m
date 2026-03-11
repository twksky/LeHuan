//
//  GCHistoryListViewController.m
//  GCMine
//
//  Created by pst on 2022/2/23.
//

#import "QX9_GCHistoryListViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCHistoryListTableViewCell_MY7.h"
#import "QX9_GCHistoryListModel_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import "QX9_GCHistoryNobleView_MY7.h"
#import "QX9_GCOpenVIPViewController_MY7.h"

@interface QX9_GCHistoryListViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource,QX9_GCHistoryListTableViewCellDelegate_MY7,MWPageStateDelegate>
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;
/** 开通贵族view */
@property (nonatomic, strong) QX9_GCHistoryNobleView_MY7 *nobleView;

@end

@implementation QX9_GCHistoryListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self configSubviews];
}
-(void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    
    GCUserModel *userModel = MWCache.user;
    [self.view bringSubviewToFront:self.nobleView];
    
    if (![userModel.vip isVip] && self.type == GCHistoryListTypeLookedMy && MWCache.user.gender == GCGenderTypeMale) {
        self.nobleView.hidden = NO;
    }
    else{
        self.nobleView.hidden = YES;
    }
}
#pragma mark -- UI

-(void)configSubviews{
    [self setupTableview];
    [self getNetData:NO];
}
#pragma mark- lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}
// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.top.equalTo(self.view);
    }];
    
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    
    WeakSelf(self);
    [self.tableView attachRefreshHeaderBlock:^{
        StrongSelf(self)
        [self getNetData:NO];
    }];
    
    [self.tableView attachRefreshFooterBlock:^{
        StrongSelf(self);
        [self getNetData:YES];
    }];
    
    // 无数据页面
    self.tableView.updatePageStateWhenReload = YES;
       self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]);
    
}
// 开通贵族
- (QX9_GCHistoryNobleView_MY7 *)nobleView {
    if (!_nobleView) {
        _nobleView = [[QX9_GCHistoryNobleView_MY7 alloc] init];
        _nobleView.hidden = YES;
        _nobleView.backgroundColor = [UIColor whiteColor];
        [self.view addSubview:_nobleView];
        [_nobleView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.view);
        }];
        WeakSelf(self);
        _nobleView.didHistoryNobleActionHandle = ^{
            StrongSelf(self);
            QX9_GCOpenVIPViewController_MY7 *vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
            [self.navigationController pushViewController:vc animated:YES];

        };
    }
    return _nobleView;
}
#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCHistoryListTableViewCell";
    QX9_GCHistoryListTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[QX9_GCHistoryListTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.model = self.dataArr[indexPath.row];
    cell.delegate = self;
    return cell;
}
#pragma mark TableView Delegate
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    // 跳转用户详情
    QX9_GCHistoryListItemModel_MY7 *model = self.dataArr[indexPath.row];
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.user.userId withFromType:GCUserDetailFromTypeNone];
    [self.navigationController pushViewController:ctl animated:YES];

}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 100;
}
#pragma mark- action

// 刷新指定的cell
- (void)updateCellWithIndex:(NSInteger)index {
    NSIndexPath *indexPath = [NSIndexPath indexPathForRow:index inSection:0];
    [self.tableView beginUpdates];
    [self.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
    [self.tableView endUpdates];
}
#pragma mark -- GCHistoryListTableViewCellDelegate

// 搭讪/私信
- (void)didLikeOrChatWithModel:(QX9_GCHistoryListItemModel_MY7 *)model{
    NSInteger index = [self.dataArr indexOfObject:model];
    // 点击私信
    if (model.user.liked) {
        // 跳转聊天详情页
        UIViewController *vc = [GCIMModuleService getChatViewControllerWithUser:model.user];
        [self.navigationController pushViewController:vc animated:YES];
    }
    else{
        // 发起搭讪
        [self requestSendLikeUserWithItemModel:model];
    }
}

#pragma mark - MWPageStateDelegate 无网络/空页面点击代理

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

#pragma mark -- 接口

/// 请求网络数据
/// @param isLoadNext 是否为加载更多
- (void)getNetData:(BOOL)isLoadNext{
    if (!isLoadNext) {
        self.tableView.nextPosition = 0;
    }
    BOOL isMine = self.type == GCHistoryListTypeMyLooked ? YES : NO;
    @weakify(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:QX9_GCHistoryListModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (response.isSuccess) {
            QX9_GCHistoryListModel_MY7 *listModel = (QX9_GCHistoryListModel_MY7 *)response.data;
            if (!isLoadNext) {
                [self.dataArr removeAllObjects];
            }
            [self.dataArr addObjectsFromArray:listModel.items];
            [self.tableView refreshSuccessWithHasNextPage:listModel.hasNext];
            
            if (listModel.hasNext) {
                [self.tableView refreshSuccessWithNextPosition:listModel.nextPos];
            }
            else{
                [self.tableView refreshSuccessWithNextPosition:0];
            }
            
            [self.tableView reloadData];
            self.nobleView.listModel = listModel;
        }
        else{
            @strongify(self);
            [self.tableView refreshFailure];
        }
        // 无网络/空数据页面
        
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataArr.count userInfo:nil];
    }]getVisitHistoryWithIsMine:isMine size:20 pos:self.tableView.nextPosition] ;
}


// 发起心动
-(void)requestSendLikeUserWithItemModel:(QX9_GCHistoryListItemModel_MY7 *)itemModel{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
            if (!response.isSuccess) {
                if (response.code == GCResponseCodeFailedLackCoin ||
                    response.code == GCResponseCodeFailedLackCoinTotal) {
                    //余额不足
                    [MWAlerter alertBalanceNotEnoughWithFrontPage:@"搭讪" isFake:response.code == GCResponseCodeFailedLackCoinTotal];
                }
            }else{
                // 重置回原状态
                NSInteger index = [self.dataArr indexOfObject:itemModel];
                itemModel.user.liked = !itemModel.user.liked;
                [self updateCellWithIndex:index];
            }
    }]setHomeListLikeUserWithUserId:itemModel.user.userId] ;
}


@end
