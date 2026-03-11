//
//  GCAirDropDetailViewController.m
//  GCIM
//
//  Created by alfie on 2022/3/22.
//

#import "QX9_GCAirDropDetailViewController_MY7.h"
#import "QX9_GCAirDropDetailTableViewCell_MY7.h"
#import "QX9_GCAirDropDetailTableHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCAirdropDetailModel_MY7.h"

@interface QX9_GCAirDropDetailViewController_MY7 ()<GCAirDropDetailTableViewCellDelegate>
/* 表头 */
@property(nonatomic,strong)QX9_GCAirDropDetailTableHeaderView_MY7 *tableHeaderView;
/* 数据源 */
@property(nonatomic,strong)QX9_GCAirdropDetailModel_MY7 *detailModel;
@end

@implementation QX9_GCAirDropDetailViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self configSubview];
}

#pragma mark - UI

-(void)configSubview{
    [self requestAirdropDetail];
    [self setupTablview];
    [self setupNavBar];
}

#pragma mark - lazy
// 表头
-(QX9_GCAirDropDetailTableHeaderView_MY7 *)tableHeaderView{
    if (!_tableHeaderView) {
        _tableHeaderView = [[QX9_GCAirDropDetailTableHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 332 - 88 + NaviBar_H)];
        WeakSelf(self);
        _tableHeaderView.clickUserDetailActionHandler = ^(GCUserModel * _Nonnull userModel) {
            StrongSelf(self);
            // 跳转用户详情
            UIViewController *ctl = [GCMineModuleService getUserInfoViewController:userModel.userId withFromType:GCUserDetailFromTypeAirDropDetail];
            [self.navigationController pushViewController:ctl animated:YES];
        };
    }
    return _tableHeaderView;
}
/// 配置导航栏按钮
- (void)setupNavBar {
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(16);
    titleLab.textAlignment = NSTextAlignmentCenter;
    [self.navigationView addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.width.lessThanOrEqualTo(@(Screen_W - 80*2));
        make.centerY.offset(StatusBar_H/2);
    }];
    titleLab.text = @"空投详情";
}

/// 配置tableview
-(void)setupTablview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    self.tableView.tableHeaderView = self.tableHeaderView;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = [UIColor whiteColor];
    self.tableView.bounces = NO;
}
#pragma mark - action
// 返回
-(void)backAction:(UIButton *)button{
    [self.navigationController popViewControllerAnimated:YES];
}
// 刷新列表数据
-(void)reloadListData{
    self.tableHeaderView.model = self.detailModel;
    [self.tableView reloadData];
}

#pragma mark -TableView DataSource TableView Delegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.detailModel.receivers.count;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifier = @"GCAirDropDetailTableViewCell";
    QX9_GCAirDropDetailTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
    if (cell == nil) {
        cell = [[QX9_GCAirDropDetailTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    cell.model = self.detailModel.receivers[indexPath.row];
    cell.delegate = self;
    return cell;
}
- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    
}

-(CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath{
    return 60;
}
#pragma mark - 代理 GCAirDropDetailTableViewCellDelegate
-(void)didJumpUserDetailWithUserId:(int64_t)userId{
    // 跳转用户详情
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeAirDropDetail];
    [self.navigationController pushViewController:ctl animated:YES];
}
#pragma mark - 接口
// 空投领取详情
-(void)requestAirdropDetail{
    WeakSelf(self);
    [[[self.api makeDataClass:QX9_GCAirdropDetailModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            self.detailModel = response.data;
            [self reloadListData];
        }
    }]aridropDetailWithEventId:self.eventId];
}
@end
