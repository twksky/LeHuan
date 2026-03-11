//
//  GCRoomAuctionedListViewController.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/6/21.
//

#import "QX9_GCRoomAuctionedListViewController_MY7.h"
#import "QX9_GCRoomAuctionedListTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCRoomAuctionedRecordModel_MY7.h"
@interface QX9_GCRoomAuctionedListViewController_MY7 ()<MWPageStateDelegate>
/* 表头 */
@property(nonatomic,strong)UIView *tabHeaderView;
/* dataSource */
@property(nonatomic,strong)NSMutableArray *dataSource;
@end

@implementation QX9_GCRoomAuctionedListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
    [self requestListDataWithIsLoadNextPage:NO];
}
#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = UIColor.whiteColor;
    [self.view addSubview:self.tabHeaderView];
    [self setupTableview];
}
-(UIView *)tabHeaderView{
    if (!_tabHeaderView) {
        _tabHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 40)];
        // 标题
        UILabel *titLab = [UILabel new];
        titLab.textColor = GCColor_Text1;
        titLab.font = GCFont_Semibold(16);
        titLab.text = @"拍下的关系";
        [_tabHeaderView addSubview:titLab];
        [titLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(12);
            make.height.mas_equalTo(22);
        }];
        // 关闭按钮
        UIButton *closeBtn = [UIButton new];
        [closeBtn addTarget:self action:@selector(closeClicked:) forControlEvents:UIControlEventTouchUpInside];
        [closeBtn setImage:[GCRoomModuleService imageNamed:@"room_info_close"] forState:0];
        // 按钮点击区域扩大
        [closeBtn mwui_setEnlargeEdgeWithLen:8];
        [_tabHeaderView addSubview:closeBtn];
        [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.right.mas_equalTo(-12);
            make.centerY.mas_equalTo(titLab.mas_centerY);
        }];
    }
    return _tabHeaderView;
}
// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tabHeaderView.mas_bottom);
        make.left.right.bottom.equalTo(self.view);
    }];
//    self.tableView.bounces = NO;// 弹簧导致无法下拉加载
    self.tableView.backgroundColor = UIColor.whiteColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    WeakSelf(self);
    [self.tableView attachRefreshFooterBlock:^{
        StrongSelf(self);
        [self requestListDataWithIsLoadNextPage:YES];
    }];
    // 设置无网络界面
    self.tableView.pageStateDelegate = self;
    self.tableView.makePageState(MWPageStateNetworkUnreachable).backgroundColor(UIColor.clearColor).btnAction(^(MWPageState state) {
        StrongSelf(self);
        [self requestListDataWithIsLoadNextPage:NO];
    });
}


-(NSMutableArray *)dataSource{
    if (!_dataSource) {
        _dataSource = [NSMutableArray new];
    }
    return _dataSource;
}

#pragma mark - tableview delegate datasource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return 1;
}
- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}
- (nonnull UITableViewCell *)tableView:(nonnull UITableView *)tableView cellForRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    QX9_GCRoomAuctionedListTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCRoomAuctionedListTableViewCell_MY7.class)];
    if (!cell) {
        cell = [[QX9_GCRoomAuctionedListTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCRoomAuctionedListTableViewCell_MY7.class)];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.model = self.dataSource[indexPath.row];
    return cell;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 76;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    // 跳转用户详情
    QX9_GCRoomAuctionedRecordListModel_MY7 *model = self.dataSource[indexPath.row];
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.user.userId withFromType:GCUserDetailFromTypeNone];
    [self.navigationController pushViewController:ctl animated:YES];
}
#pragma mark - event
// 关闭弹窗
-(void)closeClicked:(UIButton *)button{
    [MWAlerter hideAlerterId:GCAlerterId_AuctionedRelationListVC];
}

#pragma mark - 接口
// 拍下关系接口
-(void)requestListDataWithIsLoadNextPage:(BOOL)isLoadNextPage{
    WeakSelf(self);
    self.tableView.nextPosition = isLoadNextPage ? self.tableView.nextPosition : 0;
    [[[[[GCApi new] makeHudOption:MWProgressHudOptionAll]makeDataClass:QX9_GCRoomAuctionedRecordModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCRoomAuctionedRecordModel_MY7 *listModel = (QX9_GCRoomAuctionedRecordModel_MY7 *)response.data;
            if (!isLoadNextPage) {
                [self.dataSource removeAllObjects];
            }
            [self.dataSource addObjectsFromArray:listModel.record];
            [self.tableView refreshSuccessWithHasNextPage:listModel.hasNext];
            // 是否下一个页
            [self.tableView refreshSuccessWithNextPosition:listModel.hasNext ? listModel.nextPos : 0];
            self.tableView.nextPosition = listModel.nextPos;
            // 刷新列表
            [self.tableView reloadData];
        }
        else{
            [self.tableView refreshFailure];
        }
        // 无网络/空数据页面
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] getAuctionedHistoryWithUserId:self.userId page:self.tableView.nextPosition];
}
@end
