//
//  GCWriteOffViewController.m
//  AFBrowser
//
//  Created by pst on 2022/3/2.
//

#import "QX9_GCWriteOffViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCWriteOffListTableViewCell_MY7.h"
#import "QX9_GCWriteOffEnterTableViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCApi+Mine.h>
#import "QX9_GCWriteOffListModel_MY7.h"
#import "QX9_GCWriteOffBottomView_MY7.h"
#import "QX9_GCIncomeViewController_MY7.h"
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/GCWallet.h>

@interface QX9_GCWriteOffViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>
/* 底部固定view */
@property(nonatomic,strong)QX9_GCWriteOffBottomView_MY7 *bottomView;
/* loading */
@property(nonatomic,strong)MOAnimationView *loadingView;
/// 数据源
@property (nonatomic, strong) NSMutableArray * dataArr;
/* 家族信息 */
@property(nonatomic,strong)GCFamilyDetailModel *familyDetailModel;
/* 钱包信息 */
@property(nonatomic,strong)GCWallet *walletModel;
@end

@implementation QX9_GCWriteOffViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    [self configSubview];
}

- (void)viewWillAppear:(BOOL)animated{
    [super viewWillAppear:animated];
    [self requestList];
}
#pragma mark - UI

-(void)configSubview{
    [self initNavigationItemWithTitle:@"注销账号" backgroundColor:GCColor_Background showLine:NO];
    self.view.backgroundColor = GCColor_Background;
    [self setupTablview];
    [self bottomView];
    [self.tableView reloadData];
}

#pragma mark - lazy
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [NSMutableArray new];
    }
    return _dataArr;
}
/// 配置tableview
-(void)setupTablview{
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.view);
        make.top.mas_equalTo(NaviBar_H + 10);
        make.bottom.mas_equalTo(-(SafeArea_H + 92));
    }];
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.backgroundColor = GCColor_Background;
}
-(QX9_GCWriteOffBottomView_MY7 *)bottomView{
    if (!_bottomView) {
        _bottomView = [[QX9_GCWriteOffBottomView_MY7 alloc] init];
        [self.view addSubview:_bottomView];
        [_bottomView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.bottom.equalTo(self.view);
            make.height.mas_equalTo(SafeArea_H + 92);
        }];
        WeakSelf(self);
        // 注销按钮
        _bottomView.writeOffClickActionHandler = ^{
            StrongSelf(self);
            [self writeOffClicked];
        };
    }
    return _bottomView;
}
-(MOAnimationView *)loadingView{
    if (!_loadingView) {
        _loadingView = [[MOAnimationView alloc] initWithFrame:CGRectMake(0, 0, 80, 80)];
        _loadingView.userInteractionEnabled = NO;
        [_loadingView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_loadingView makeContentModel:UIViewContentModeScaleAspectFill];
        [_loadingView makeAnimationWithName:@"loading" subdirectory:@"Assets" bundle:GCModuleService.assetsBundle];
        [self.view addSubview:_loadingView];
        _loadingView.center = self.view.center;
    }
    return _loadingView;
}
#pragma mark -TableView DataSource Delegate

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count + 1;
}
- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.dataArr.count == indexPath.row) {
        static NSString *CellIdentifier = @"GCWriteOffListTableViewCell";
        QX9_GCWriteOffListTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[QX9_GCWriteOffListTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }
        cell.contentView.backgroundColor = GCColor_Background;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
    else{
        static NSString *CellIdentifier = @"GCWriteOffEnterTableViewCell";
        QX9_GCWriteOffEnterTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifier];
        if (cell == nil) {
            cell = [[QX9_GCWriteOffEnterTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifier];
        }
        if (indexPath.row < self.dataArr.count) {
            cell.itemModel = self.dataArr[indexPath.row];
        }
        cell.contentView.backgroundColor = GCColor_Background;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return UITableViewAutomaticDimension;
}

- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 72 + 16;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    if (indexPath.row < self.dataArr.count) {
        QX9_GCWriteOffListModel_MY7 *model = self.dataArr[indexPath.row];
        switch (model.type) {
                // 积分
            case GCWriteOffListEnterTypeIntegral:
            {
                QX9_GCIncomeViewController_MY7 *vc = QX9_GCIncomeViewController_MY7.new;
                [self.navigationController pushViewController:vc animated:YES];
            }
                break;
                // 金币
            case GCWriteOffListEnterTypeCoin:
            {
                // 通知选中第一个tab
                [NSNotificationCenter.defaultCenter postNotificationName:GCNotification_SelectMessageTabFirstTab object:nil];
                [self.tabBarController setSelectedIndex:GCTabBarItemTypeChat];
                [self.navigationController popToRootViewControllerAnimated:YES];
            }
                break;
                // 家族
            case GCWriteOffListEnterTypeFamily:
            {
                // 管理家族页面
                UIViewController *vc = [GCIMModuleService getFamilySettingViewControllerWithFamilyId:self.familyDetailModel.info.familyId];
                [self.navigationController pushViewController:vc animated:YES];
            }
                break;
            default:
                break;
        }
    }
}
#pragma mark - action

// 点击注销
-(void)writeOffClicked{
    GCUserModel *userModel = MWCache.user;
    if (userModel.revoked == GCAccountRevokedStatusRevoking || userModel.revoked == GCAccountRevokedStatusRevoked) {
        [self writeOffSuccessAlert];
    }
    else{
        // 请求注销
        [self requestWriteOffAccount];
    }
   
}

// 注销成功
-(void)writeOffSuccessAlert{
    [MWAlerter alertTitle:@"申请注销" msg:@"您的账号已申请注销现无法正常使用，自申请之时起72小时内若未撤销注销申请，则账号注销成功。" leftTitle:nil leftAction:nil rightTitle:@"我知道了" rightAction:^(MWAlerter *alerter) {
        //退出登录
        [GCModuleService logout];
    } hideWhenTouchOutside:NO];
}

// 设置数据源
-(void)resetData{
    [self.dataArr removeAllObjects];
    if (self.walletModel) {
        // 审核环境
        if (!GoChat.isAppReviewing) {
            if ([self.walletModel.showPoint doubleValue] > 0) {
                GCLog(@"%lf",[self.walletModel.showPoint doubleValue]);
                GCLog(@"%@",self.walletModel.showPoint);
                // 积分
                QX9_GCWriteOffListModel_MY7 *integralModel = [QX9_GCWriteOffListModel_MY7 new];
                integralModel.type = GCWriteOffListEnterTypeIntegral;
                integralModel.title = @"你还有积分余额未提现";
                integralModel.desc = self.walletModel.showPoint;
                integralModel.enter = @"去提现";
                integralModel.icon = @"incomePointIcon";
                [self.dataArr addObject:integralModel];
            }
           
        }
        if (self.walletModel.coin/100 > 0) {
            // 金币
            QX9_GCWriteOffListModel_MY7 *coinModel = [QX9_GCWriteOffListModel_MY7 new];
            coinModel.type = GCWriteOffListEnterTypeCoin;
            coinModel.title = @"你还有金币未花费";
            coinModel.desc = [NSString stringWithFormat:@"%lld",self.walletModel.coin/100];
            coinModel.enter = @"去使用";
            coinModel.icon = @"incomeInviteIcon";
            [self.dataArr addObject:coinModel];
        }
        
    }
    if (self.familyDetailModel) {
        // 家族
        QX9_GCWriteOffListModel_MY7 *familyModel = [QX9_GCWriteOffListModel_MY7 new];
        familyModel.type = GCWriteOffListEnterTypeFamily;
        familyModel.title = @"你当前是家族长";
        familyModel.desc = self.familyDetailModel.info.name;
        familyModel.enter = @"去转让族长";
        familyModel.icon = @"mine_family_icon";
        [self.dataArr addObject:familyModel];
    }
    [self.tableView reloadData];
    
}

#pragma mark - 接口
// 请求注销账号接口
-(void)requestWriteOffAccount{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            // 更新本地user
            GCUserModel *userModel = MWCache.user;
            userModel.revoked = GCAccountRevokedStatusRevoking;
            MWCache.user = userModel;
            [self writeOffSuccessAlert];
            [GCModuleService logoutWithIsRoveked:YES];
        }
    }]setWirteOffAccount];
}
// 获取列表信息
- (void)requestList{
    // loading
    self.loadingView.hidden = NO;
    [self.loadingView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
    // 清空数据
    self.familyDetailModel = nil;
    self.walletModel = nil;
    WeakSelf(self);
    dispatch_group_t group = dispatch_group_create();
    // 家族信息接口
    dispatch_group_enter(group);
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyHud] makeDataClass:[GCFamilyDetailModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        GCFamilyDetailModel *model = response.data;
        // 在家族里 且 是族长
        if (model.inFamily && model.leader.info.userId == MWCache.user.userId) {
            self.familyDetailModel = model;
        }
        dispatch_group_leave(group);
    }] getMyFamilyInfo];
    
    // 钱包余额接口
    dispatch_group_enter(group);
    [[[self.api makeHudOption:MWProgressHudOptionOnlyHud] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCWallet * wallet = (GCWallet *)response.data;
            self.walletModel = wallet;
        }
        dispatch_group_leave(group);
    }] getWalletBalance];
    
    // 刷新UI
    dispatch_group_notify(group, dispatch_get_main_queue(), ^{
        [self resetData];
        // loading
        self.loadingView.hidden = YES;
        [self.loadingView stop];
    });
}

@end
