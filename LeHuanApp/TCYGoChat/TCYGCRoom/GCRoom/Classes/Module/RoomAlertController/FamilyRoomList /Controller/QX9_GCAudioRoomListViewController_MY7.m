//
//  GCAudioRoomListViewController.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/12.
//

#import "QX9_GCAudioRoomListViewController_MY7.h"
#import "QX9_GCAudioRoomListTableViewCell_MY7.h"
#import "QX9_GCAudioRoomListHeaderView_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>
#import "QX9_GCRoomModel_MY7.h"
#import <GCPublic/GCFamilyDetailModel.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCAudioRoomListViewController_MY7 ()<MWPageStateDelegate>
/* 背景图 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 有数据时，显示右上角房间logo */
@property(nonatomic,strong)UIImageView *rightTopLogoImg;
/* 头部 */
@property(nonatomic,strong)QX9_GCAudioRoomListHeaderView_MY7 *headerView;

/* dataSource */
@property(nonatomic,strong)NSMutableArray *dataSource;
/* 是否显示创建按钮 */
@property(nonatomic,assign)BOOL isShowCreateBtn;
@end

@implementation QX9_GCAudioRoomListViewController_MY7

-(void)dealloc{
#if DEBUG
    MWCache.GCRoomListDeallocInt = MWCache.GCRoomListDeallocInt + 1;
    GCLog(@"pst语聊房列表释放：%d，地址：%@",MWCache.GCRoomListDeallocInt,self);
#endif
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
#if DEBUG
    MWCache.GCRoomListCreateInt = MWCache.GCRoomListCreateInt + 1;
    GCLog(@"pst语聊房列表创建：%d，地址：%@",MWCache.GCRoomListCreateInt,self);
#endif
    [self configSubview];
}

#pragma mark - UI

-(void)configSubview{
    
    // 背景图
    [self.view addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.view);
    }];
    [self.view sendSubviewToBack:self.bgImg];
    // 右上角logo图
    [self.bgImg addSubview:self.rightTopLogoImg];
    [self.rightTopLogoImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(120, 90));
        make.top.right.offset(0);
    }];
    // 顶部view
    [self.bgImg addSubview:self.headerView];
    [self.headerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.right.equalTo(self.bgImg);
        make.height.mas_equalTo(49);
    }];
    
    // 列表
    [self setupTableview];
    // 家族详情
    [self requestFamilyHomeWithDidCreateBtn:NO];
}

#pragma mark - lazy

-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [UIImageView new];
        _bgImg.image = [GCRoomModuleService imageNamed:@"room_list_bg"];
        _bgImg.userInteractionEnabled = YES;
    }
    return _bgImg;
}
-(UIImageView *)rightTopLogoImg{
    if (!_rightTopLogoImg) {
        _rightTopLogoImg = [UIImageView new];
        _rightTopLogoImg.hidden = YES;
//        _rightTopLogoImg.contentMode = UIViewContentModeScaleAspectFill;
        _rightTopLogoImg.image = [GCRoomModuleService imageNamed:@"room_list_bg_icon"];
    }
    return _rightTopLogoImg;
}

-(QX9_GCAudioRoomListHeaderView_MY7 *)headerView{
    if (!_headerView) {
        _headerView = [QX9_GCAudioRoomListHeaderView_MY7 new];
        WeakSelf(self);
        _headerView.headerViewClickActionHandler = ^(GCAudioRoomListHeaderViewType opType) {
            StrongSelf(self);
            switch (opType) {
                    // 刷新
                case GCAudioRoomListHeaderViewTypeRefresh:
                {
                    [self refreshList];
                }
                    break;
                    // 添加
                case GCAudioRoomListHeaderViewTypeAdd:
                {
                    [self createRoom];
                }
                    break;
                default:
                    break;
            }
        };
    }
    return _headerView;
}

// 配置tableview
-(void)setupTableview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerView.mas_bottom);
        make.left.right.bottom.equalTo(self.view);
    }];
//    self.tableView.bounces = NO;// 弹簧导致无法下拉加载
    self.tableView.backgroundColor = UIColor.clearColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    WeakSelf(self);
    [self.tableView attachRefreshFooterBlock:^{
        StrongSelf(self);
        [self requestRoomListWithIsLoadNextPage:YES];
    }];
    // 设置无网络界面
    self.tableView.pageStateDelegate = self;
    self.tableView.makePageState(MWPageStateNetworkUnreachable).backgroundColor(UIColor.clearColor).btnAction(^(MWPageState state) {
        StrongSelf(self);
        [self refreshList];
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
    QX9_GCAudioRoomListTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAudioRoomListTableViewCell_MY7.class)];
    if (!cell) {
        cell = [[QX9_GCAudioRoomListTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCAudioRoomListTableViewCell_MY7.class)];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.model = self.dataSource[indexPath.row];
    return cell;
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 64 + 12;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    QX9_GCRoomModel_MY7 *model = self.dataSource[indexPath.row];
    !self.enterRoomActionHandler ?: self.enterRoomActionHandler(model.roomId);
}

#pragma mark - action
// 刷新
-(void)refreshList{
    // 家族详情
    [self requestFamilyHomeWithDidCreateBtn:NO];
}
// 添加房间
-(void)createRoom{
    [self requestCurrentRoom];
}

// 刷新列表
-(void)reloadListData{
    [self.tableView reloadData];
    self.rightTopLogoImg.hidden = self.dataSource.count > 0 ? NO : YES;
    // 头部
    BOOL isShowAddBtn = NO;
    // 有权限添加 && 列表数据不为空
    if (self.isShowCreateBtn && self.dataSource.count > 0 ) {
        isShowAddBtn = YES;
    }
    else{
        isShowAddBtn = NO;
    }
    self.headerView.isShowAddBtn = isShowAddBtn;
//    self.headerView.isShowRefreshBtn = self.dataSource.count > 0 ? YES : NO;
}

#pragma mark - MWPageStateDelegate
- (void)pageStateMaker:(MWPageStateMaker *)make willSetPageState:(MWPageState)state {
    WeakSelf(self)
    
    NSString *msg = [NSString stringWithFormat:@"解锁全新语聊体验，就在%@语聊房",kAppName];
    switch (state) {
        case MWPageStateEmptyData: {
            if (self.isShowCreateBtn) {
               
                self.tableView.makePageState(MWPageStateEmptyData).backgroundColor(UIColor.clearColor).title(msg).titleColor(GCColor_Text3).font(GCFont_Regular(14)).image_space_title(0).image([GCRoomModuleService imageNamed:@"room_list_bg_empty"]).imageSize(CGSizeMake(168, 126))
                            .offset(CGPointMake(0, 0))
                            .btnImage([GCRoomModuleService imageNamed:@"room_list_createroom_btn"])
                            .title_space_btn(41)
                            .btnAction(^(MWPageState state) {
                                StrongSelf(self)
                                [self createRoom];
                    });
            }
            else{
                self.tableView.makePageState(MWPageStateEmptyData).backgroundColor(UIColor.clearColor).title(msg).titleColor(GCColor_Text3).font(GCFont_Regular(14)).image_space_title(0).image([GCRoomModuleService imageNamed:@"room_list_bg_empty"]).imageSize(CGSizeMake(168, 126))
                        .offset(CGPointMake(0, 0)).btnImage([GCRoomModuleService imageNamed:@""]).btnSize(CGSizeZero);
            }
        }
            break;
            
        default:
            break;
    }
}
#pragma mark - 接口
// 房间列表
-(void)requestRoomListWithIsLoadNextPage:(BOOL)isLoadNextPage{
    WeakSelf(self);
    self.tableView.nextPosition = isLoadNextPage ? self.tableView.nextPosition : 0;
    [[[[[GCApi new] makeHudOption:MWProgressHudOptionAll]makeDataClass:QX9_GCRoomListModel_MY7.class] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            QX9_GCRoomListModel_MY7 *listModel = (QX9_GCRoomListModel_MY7 *)response.data;
            if (!isLoadNextPage) {
                [self.dataSource removeAllObjects];
            }
            [self.dataSource addObjectsFromArray:listModel.roomList];
            [self.tableView refreshSuccessWithHasNextPage:listModel.hasNext];
            // 是否下一个页
            [self.tableView refreshSuccessWithNextPosition:listModel.hasNext ? listModel.nextPos : 0];
            self.tableView.nextPosition = listModel.nextPos;
            // 刷新列表
            [self reloadListData];
        }
        else{
            [self.tableView refreshFailure];
        }
        // 无网络/空数据页面
        [self.tableView setPageStateWithResponseCode:response.code hasData:self.dataSource.count userInfo:nil];
    }] getFamilyRoomList:self.familyId withPos:self.tableView.nextPosition size:20];
}

// 请求进入语聊房(主要是走一些进入语聊房前的 判断 和 toast 提示)
-(void)requestEnterRoomWihtRoomId:(int64_t)roomId{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            !self.enterRoomActionHandler ?: self.enterRoomActionHandler(roomId);
        }
        // 错误toast
        
    }]joinRoom:roomId mode:GCRoomModeFamily];
}

// 请求家族首页信息（判断是否需要添加按钮）
-(void)requestFamilyHomeWithDidCreateBtn:(BOOL)isDidCreateBtn{
    self.isShowCreateBtn = NO;
    WeakSelf(self);
    [[[[GCApi new]makeHudOption:MWProgressHudOptionOnlyHud] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCFamilyDetailModel *model = response.data;
            if (model.inFamily) {
                // 房间创建的权限
                switch (model.permission.createRoom) {
                        // 全员
                    case GCFamilyCreateAudioRoomPermissType_Anyone:
                    {
                        self.isShowCreateBtn = YES;
                    }
                        break;
                        // 长老以上
                    case GCFamilyCreateAudioRoomPermissType_Elder:
                    {
                        if (model.role == GCFamilyMemberRoleTypeElder || model.role == GCFamilyMemberRoleTypeDeputyLeader ||
                            model.role == GCFamilyMemberRoleTypeLeader) {
                            self.isShowCreateBtn = YES;
                        }
                    }
                        break;
                        // 副族长、族长
                    case GCFamilyCreateAudioRoomPermissType_patriarch:
                    {
                        if ( model.role == GCFamilyMemberRoleTypeDeputyLeader ||
                            model.role == GCFamilyMemberRoleTypeLeader) {
                            self.isShowCreateBtn = YES;
                        }
                    }
                        break;
                        
                    default:
                        break;
                }
            }
        }
        if (isDidCreateBtn) {
            if (!self.isShowCreateBtn) {
                MWToast.showMsg(@"当前暂无创建语聊房的权限哦");
            }
            else{
                !self.createRoomActionHandler ?: self.createRoomActionHandler();
            }
        }
        else{
            // 请求语聊房列表
            [self requestRoomListWithIsLoadNextPage:NO];
//            [self.tableView reloadPageState:MWPageStateEmptyData];
//            [self.tableView reloadData];
        }
        
        
    }] getFamilyInfoWithFamilyId:self.familyId];
}

// 当前房间信息
-(void)requestCurrentRoom{
    WeakSelf(self);
    [[[[GCApi.new makeHudOption:MWProgressHudOptionAll] makeSuccessHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCCurrentRoomInfo *model = response.data;
            if (model.ownerId == MWCache.user.userId) {
                MWToast.showMsg(@"你当前为房主，暂不可创建新的房间哦~");
                return;
            }
            else{
                // 真人/实名 认证
                if (!MWCache.user.idAuth || !MWCache.user.realAuth) {
                    UIViewController *vc = [GCIMModuleService getAuthViewControllerWithCreateAuthType:GCCreateAuthTypeAudioRoom];
                    [self.navigationController pushViewController:vc animated:YES];
                }
                else{
                    !self.createRoomActionHandler ?: self.createRoomActionHandler();
                }
            }
        }
    }]makeDataClass:GCCurrentRoomInfo.class] getCurrentAudioRoom];
}
@end
