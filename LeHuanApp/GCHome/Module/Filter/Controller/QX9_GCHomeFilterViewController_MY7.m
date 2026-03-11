//
//  GCHomeFilterViewController.m
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCHomeFilterViewController_MY7.h"
#import "GCPublic.h"

#import "QX9_GCHomeFilterTableHeaderView_MY7.h"
#import "QX9_GCHomeFilterTableViewCell_MY7.h"

#import "QX9_GCHomeFilterDataTool_MY7.h"




#import "QX9_GCNormalUserResultTableViewCell_MY7.h"
#import "QX9_GCAlbumUserResultTableViewCell_MY7.h"
#import "GCHomeListModel.h"

@interface QX9_GCHomeFilterViewController_MY7 ()

/** 表头 */
@property (nonatomic, strong) QX9_GCHomeFilterTableHeaderView_MY7 *tableHeaderview;
@property (nonatomic, strong) NSMutableArray *dataList;

// 从0开始
@property (nonatomic ,assign) NSInteger pageIndex;

@property (nonatomic ,strong) NSString *currentKeyWord;

@end

@implementation QX9_GCHomeFilterViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    self.pageIndex = 0;
    [self configSubviews];
}


#pragma mark -- UI

-(void)configSubviews{
    self.view.backgroundColor = [UIColor whiteColor];
    [self setupNavBar];
    [self setupTableview];

    [self reloadList];
    
}


/// 配置导航栏按钮
- (void)setupNavBar {

    [self fmakeTfunc:@""];
    
    
    UIButton * navLeftBtn = [UIButton new];
    //icon_arrow_left_black icon_nav_close_black
    [navLeftBtn setImage:[UIImage imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(leftClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.basennn addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    CGFloat searchViewH = 54;
    CGFloat offsetX = 16+ 30;
    
    [self.basennn addSubview:self.tableHeaderview];
    [self.tableHeaderview mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.basennn.mas_left).offset(offsetX);
        make.right.equalTo(self.basennn.mas_right);
        make.centerY.equalTo(navLeftBtn.mas_centerY);
        make.height.equalTo(@(searchViewH));
    }];
}
// 配置tableview
-(void)setupTableview{
    self.tableView.frame = CGRectMake(0, NaviBar_H, Screen_W, Screen_H - NaviBar_H );
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    //[self.tableView registerClass:QX9_GCUserResultTableViewCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCUserResultTableViewCell_MY7.class)];
    self.tableView.hidesFooterWhenNoMoreData = NO;
    self.tableView.hidesFooterWhenHasNoData = NO;
    
    [ self.tableView registerClass:QX9_GCNormalUserResultTableViewCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCNormalUserResultTableViewCell_MY7.class)];
    
    [ self.tableView registerClass:QX9_GCAlbumUserResultTableViewCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCAlbumUserResultTableViewCell_MY7.class)];
    WeakSelf(self);
    [self.tableView attachRefreshFooterBlock:^{
        StrongSelf(self);
        [self requestSearchUserIsNext:YES];
    }];
    
}
// 表头
- (QX9_GCHomeFilterTableHeaderView_MY7 *)tableHeaderview {
    if (!_tableHeaderview) {
        CGFloat offsetX = 16+ 30;
        _tableHeaderview = [[QX9_GCHomeFilterTableHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W-offsetX, 54)];
        WeakSelf(self);
        _tableHeaderview.didSearchActionHandle = ^(NSString * _Nonnull account) {
            StrongSelf(self);
            LHLog(@"搜索账号:%@",account);
            self.currentKeyWord = account;
           // [self requestSearchAccountWithAccount:account];
            [self requestSearchUserIsNext:NO];
            
        };
    }
    return _tableHeaderview;
}


- (NSMutableArray *)dataList {
    if (!_dataList) {
        _dataList = [[NSMutableArray alloc] init];
    }
    return _dataList;
}

#pragma mark -TableView DataSource

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section
{
    if (self.dataList.count >0) {
        UILabel *titleLab = UILabel.new;
        titleLab.frame = CGRectMake(0, 0,Screen_W, 20);
        titleLab.font = Fnt(12);
        titleLab.text = @"   用户信息";
        titleLab.textColor = Color(@"#333333");
        return titleLab;
    }
    
    return nil;
   
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section
{
    if (self.dataList.count >0) {
        return 20;
    }
   
    return 0.01;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataList.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    GCHomeListItemModel *model = self.dataList[indexPath.row];
    QX9_GCUserResultTableViewCell_MY7 *cell = nil;
    if(model.pictures.count > 0){
        cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAlbumUserResultTableViewCell_MY7.class) forIndexPath:indexPath];
    }else{
        cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCNormalUserResultTableViewCell_MY7.class) forIndexPath:indexPath];
    }
    [cell updateWithModel:model];
   
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath
{
    GCHomeListItemModel *model = self.dataList[indexPath.row];
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.user.userId withFromType:GCUserDetailFromTypeHome];
    [self.navigationController pushViewController:ctl animated:YES];
}

#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    GCHomeListItemModel *model = self.dataList[indexPath.row];
    if(model.pictures > 0){
        return [QX9_GCAlbumUserResultTableViewCell_MY7 cellHeight];
    }else{
        return [QX9_GCNormalUserResultTableViewCell_MY7 cellHeight];
    }
    
}


#pragma mark -- action
// 返回
-(void)leftClicked:(UIButton *)button{
    [self.navigationController gc_customPopAnimation];
}

-(void)reloadList{
    
}

#pragma mark - 数据请求

- (void)requestSearchUserIsNext:(BOOL)isNext
{
    if (!isNext) {
        self.pageIndex = 0;
    }
    
    WeakSelf(self);
    [[[self.api makeDataClass:GCHomeListModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        GCHomeListModel *model = [GCHomeListModel yy_modelWithJSON:response.responseObject];
        if (model.items.count <= 0) {
           // //MWToast.show(")
            [Global_lh_Current_VC.view showmsg:(@"没有搜索到匹配用户")];
            return;
        }
        
        if (isNext) {
            //[self.tableView.mj_footer endRefreshing];
        }
        
        if (!isNext) {
            [self.dataList removeAllObjects];
            [self.dataList addObjectsFromArray:model.items];
        }
        
        if (model.items.count >= 20) {
            self.pageIndex += 1;
            [self.tableView refreshSuccessWithHasNextPage:YES];
        }else{
            [self.tableView refreshSuccessWithHasNextPage:NO];
            //[self.tableView.mj_footer endRefreshingWithNoMoreData];
           // self.tableView.mj_footer.alpha = 1;
        }
        
       
        
        [self.tableView reloadData];
        
        [self queryUserOnlineStatus:model.items];
        
        
        
     }]requestUserSearch:self.currentKeyWord skip:(int32_t)self.pageIndex size:20];
}

#pragma mark - 更新在线状态

- (void)queryUserOnlineStatus:(NSArray *)item
{
    
}

@end
