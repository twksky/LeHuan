//
//  GCRoomAdminListViewController.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/6/21.
//

#import "QX9_GCRoomAdminListViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCRoomAdminListTableViewCell_MY7.h"
#import "QX9_GCRoomAdminListModel_MY7.h"
#import "QX9_GCRoomAddAdminView_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCRoomAdminListViewController_MY7 ()<MWPageStateDelegate>
/* 表头 */
@property(nonatomic,strong)UIView *tabHeaderView;
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 添加管理员 */
@property(nonatomic,strong)UIButton *addBtn;
/* dataSource */
@property(nonatomic,strong)NSMutableArray *dataSource;
@end

@implementation QX9_GCRoomAdminListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
    [self requestAdminListDataIsUpdate:NO];
}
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
        titLab.textColor = GCColor_Text4;
        titLab.font = GCFont_Regular(11);
        titLab.text = @"管理员（0/20）";
        [_tabHeaderView addSubview:titLab];
        [titLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(14);
            make.height.mas_equalTo(22);
        }];
        self.titLab = titLab;
        // 关闭按钮
        UIButton *addBtn = [UIButton new];
        [addBtn setTitle:@"添加管理员" forState:UIControlStateNormal];
        [addBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
        [addBtn setBackgroundColor:GCColorFromStringA(@"F53A67", 0.1)];
        addBtn.titleLabel.font = GCFont_Regular(12);
        GCViewRadius(addBtn, 6);
        [addBtn addTarget:self action:@selector(addClicked) forControlEvents:UIControlEventTouchUpInside];
        [_tabHeaderView addSubview:addBtn];
        [addBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(74, 24));
            make.right.mas_equalTo(-12);
            make.centerY.mas_equalTo(titLab.mas_centerY);
        }];
        addBtn.hidden = YES;
        self.addBtn = addBtn;
    }
    return _tabHeaderView;
}
// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.tabHeaderView.mas_bottom).mas_offset(10);
        make.left.right.bottom.equalTo(self.view);
    }];
//    self.tableView.bounces = NO;// 弹簧导致无法下拉加载
    self.tableView.backgroundColor = UIColor.whiteColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    // 设置无网络界面
    self.tableView.pageStateDelegate = self;
    WeakSelf(self);
    self.tableView.makePageState(MWPageStateNetworkUnreachable).backgroundColor(UIColor.clearColor).btnAction(^(MWPageState state) {
        StrongSelf(self);
        [self requestAdminListDataIsUpdate:NO];
    });
    // 无数据页面
    self.tableView.makePageState(MWPageStateEmptyData).offset(CGPointMake(0, -30)).backgroundColor(UIColor.clearColor).title(@"暂无管理员哦").titleColor(GCColor_Text4).font(GCFont_Regular(14)).image_space_title(3).image([GCRoomModuleService imageNamed:@"room_admin_empty"]).imageSize(CGSizeMake(129, 129))
                .btnTitle(@"新增管理员")
                .btnSize(CGSizeMake(183, 44))
                .btnBackgroundColor(GCColor_Main)
                .btnCornerRadius(10)
                .title_space_btn(40)
                .btnAction(^(MWPageState state) {
                    StrongSelf(self)
                    [self addClicked];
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
    QX9_GCRoomAdminListTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCRoomAdminListTableViewCell_MY7.class)];
    if (!cell) {
        cell = [[QX9_GCRoomAdminListTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCRoomAdminListTableViewCell_MY7.class)];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.model = self.dataSource[indexPath.row];
    WeakSelf(self);
    cell.cancelAdminActionHandler = ^(QX9_GCRoomAdminListModel_MY7 * _Nonnull resultModel) {
        StrongSelf(self);
        [self requestUpdateAdminWithOp:GCOperateAdminTypeDelete withAccount:resultModel.user.account];
    };
    return cell;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 44;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
   
    // 跳转用户详情
    QX9_GCRoomAdminListModel_MY7 *model = self.dataSource[indexPath.row];
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.user.userId withFromType:GCUserDetailFromTypeNone];
    [self.navigationController pushViewController:ctl animated:YES];
}

#pragma mark - event

// 添加管理员
-(void)addClicked{
    QX9_GCRoomAddAdminView_MY7 *contentView = [[QX9_GCRoomAddAdminView_MY7 alloc] initWithFrame:CGRectMake(0, 0, 240, 238)];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:contentView alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    maker.observeKeyboardEnable = YES;
    [maker style].cornerRadius = 16;
    maker.alerterId = GCAlerterId_PlayRoomAddAdmin;
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
//    WeakSelf(alerter);
    // 取消
    contentView.cancelHandler = ^{
        [MWAlerter hideAlerterId:GCAlerterId_PlayRoomAddAdmin];
    };
    // 添加
    contentView.doneHandler = ^(NSString * _Nonnull text) {
        if (text.length) {
            [self requestUpdateAdminWithOp:GCOperateAdminTypeAdd withAccount:text];
        }
        else{
            NSString *msg = [NSString stringWithFormat:@"请输入%@号",kAppName];
            MWToast.showMsg(msg);
        }
    };
}
// 更新列表
-(void)reloadListData{
    // 表头刷新
    self.titLab.text = [NSString stringWithFormat:@"管理员（%lu/20）",(unsigned long)self.dataSource.count];
    if (self.dataSource.count > 0 && self.dataSource.count <= 20) {
        self.addBtn.hidden = NO;
    }
    else{
        self.addBtn.hidden = YES;
    }
    // 列表刷新
    [self.tableView reloadData];
}
#pragma mark - 接口
// 管理员列表接口
// isUpdate：是否是增删改管理员
-(void)requestAdminListDataIsUpdate:(BOOL)isUpdate{
    MWProgressHudOption option = isUpdate ? MWProgressHudOptionOnlyMessage : MWProgressHudOptionAll;
    WeakSelf(self);
    [[[[[GCApi new] makeHudOption:option]makeDataClass:GCRoomAdminListItemsModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [self.dataSource removeAllObjects];
            GCRoomAdminListItemsModel *listModel = (GCRoomAdminListItemsModel *)response.data;
            [self.dataSource addObjectsFromArray:listModel.items];
            if (self.dataSource.count > 20) {
                [self.dataSource subarrayWithRange:NSMakeRange(0, 20)];
            }
            // 刷新列表
            [self reloadListData];
        }
        else{
            [self.tableView refreshFailure];
        }
        // 无网络/空数据页面
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] getPlayRoomAdminListWithRoomId:self.roomId];
}

// 更新管理员
-(void)requestUpdateAdminWithOp:(GCOperateAdminType)op withAccount:(NSString *)account{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            if (op == GCOperateAdminTypeAdd) {
                [MWAlerter hideAlerterId:GCAlerterId_PlayRoomAddAdmin];
                MWToast.showMsg(@"添加成功");
            }
            else if (op == GCOperateAdminTypeDelete){
                MWToast.showMsg(@"取消成功");
            }
            // 请求列表接口，刷新数据
            [self requestAdminListDataIsUpdate:YES];
        }
    }] setPlayRoomAdminWithRoomId:self.roomId op:op account:account];
}
@end
