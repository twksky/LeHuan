//
//  GCHomeFilterViewController.m
//  GCHome
//
//  Created by 麦迪逊 on 2022/1/12.
//

#import "QX9_GCHomeFilterViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCHomeFilterTableHeaderView_MY7.h"
#import "QX9_GCHomeFilterTableViewCell_MY7.h"
#import <GCPublic/GCApi+Home.h>
#import "QX9_GCHomeFilterDataTool_MY7.h"
#import <GCPublic/GCHomeFilterModel.h>
#import <GCPublic/GCUserDetailModel.h>
#import <GCPublic/QX9_GCPickerView_MY7.h>
#import <GCPublic/QX9_GCPermission_MY7.h>

@interface QX9_GCHomeFilterViewController_MY7 ()
/** 数据源 */
@property (nonatomic, strong) NSMutableArray *datasourceArr;
/** 重置 */
@property (nonatomic, strong) UIButton *resetBtn;
/** 完成 */
@property (nonatomic, strong) UIButton *finishBtn;
/** 表头 */
@property (nonatomic, strong) QX9_GCHomeFilterTableHeaderView_MY7 *tableHeaderview;
/** 过筛model */
@property (nonatomic, strong) GCHomeFilterModel *filterModel;
@end

@implementation QX9_GCHomeFilterViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self configSubviews];
}


#pragma mark -- UI

-(void)configSubviews{
    self.view.backgroundColor = [UIColor whiteColor];
    [self setupNavBar];
    [self setupTableview];
    [self resetBtn];
    [self finishBtn];
    [self reloadList];
    
    [self requestGetFilter];// 请求接口
}


/// 配置导航栏按钮
- (void)setupNavBar {

    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.navigationView.backgroundColor = [UIColor clearColor];
    
    UIButton * navLeftBtn = [UIButton new];
    [navLeftBtn setImage:[GCModuleService imageNamed:@"icon_nav_close_black"] forState:UIControlStateNormal];
    [navLeftBtn addTarget:self action:@selector(leftClicked:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:navLeftBtn];
    [navLeftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.height.mas_equalTo(30);
        make.centerY.offset(StatusBar_H/2);
    }];
    
//    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
//    [btn setImage:[GCModuleService imageNamed:@"icon_nav_close_black"] forState:0];
//    [btn addTarget:self action:@selector(leftClicked:) forControlEvents:UIControlEventTouchUpInside];
//    UIBarButtonItem *leftItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
//    self.navigationItem.leftBarButtonItem = leftItem;
}
// 配置tableview
-(void)setupTableview{
    self.tableView.frame = CGRectMake(0, NaviBar_H, Screen_W, Screen_H - NaviBar_H - (46 + 44 + 6 + SafeArea_H));
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.tableHeaderView = self.tableHeaderview;
}
// 表头
- (QX9_GCHomeFilterTableHeaderView_MY7 *)tableHeaderview {
    if (!_tableHeaderview) {
        _tableHeaderview = [[QX9_GCHomeFilterTableHeaderView_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 54)];
        WeakSelf(self);
        _tableHeaderview.didSearchActionHandle = ^(NSString * _Nonnull account) {
            StrongSelf(self);
            GCLog(@"搜索账号:%@",account);
            [self requestSearchAccountWithAccount:account];
        };
    }
    return _tableHeaderview;
}
// 重置
- (UIButton *)resetBtn {
    if (!_resetBtn) {
        _resetBtn = [UIButton new];
        [_resetBtn setTitle:@"重置" forState:0];
        [_resetBtn setTitleColor:GCColor_Text3 forState:0];
        _resetBtn.titleLabel.font = GCFont_Regular(16);
        _resetBtn.backgroundColor = GCColorFromString(@"F7F7F8");
       GCViewRadius(_resetBtn, 10);
        [_resetBtn addTarget:self action:@selector(resetClicked:)  forControlEvents:UIControlEventTouchUpInside];
        CGFloat w = (Screen_W - 16 * 2 - 9)/2.0;
        [self.view addSubview:_resetBtn];
        [_resetBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.height.mas_equalTo(44);
            make.bottom.mas_equalTo(-(6 + SafeArea_H));
            make.width.mas_equalTo(w);
        }];
    }
    return _resetBtn;
}
// 完成
- (UIButton *)finishBtn {
    if (!_finishBtn) {
        _finishBtn = [UIButton new];
        [_finishBtn setTitle:@"完成" forState:0];
        [_finishBtn setTitleColor:[UIColor whiteColor] forState:0];
        _finishBtn.titleLabel.font = GCFont_Regular(16);
        _finishBtn.backgroundColor = GCColor_Main;
       GCViewRadius(_finishBtn, 10);
        [_finishBtn addTarget:self action:@selector(finishClicked:)  forControlEvents:UIControlEventTouchUpInside];
        CGFloat w = (Screen_W - 16 * 2 - 9)/2.0;
        [self.view addSubview:_finishBtn];
        [_finishBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(44);
            make.bottom.mas_equalTo(-(6 + SafeArea_H));
            make.width.mas_equalTo(w);
        }];
    }
    return _finishBtn;
}
- (NSMutableArray *)datasourceArr {
    if (!_datasourceArr) {
        _datasourceArr = [[NSMutableArray alloc] init];
    }
    return _datasourceArr;
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return 1;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.datasourceArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    static NSString *cellIdentifier = @"GCHomeFilterTableViewCell";
    QX9_GCHomeFilterTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:cellIdentifier];
    if (!cell) {
        cell = [[QX9_GCHomeFilterTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:cellIdentifier];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    QX9_GCHomeFilterItemModel_MY7 *itemModel = self.datasourceArr[indexPath.row];
    cell.itemModel = itemModel;
    return cell;
}
#pragma mark TableView Delegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 54;
}
-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    [self.view endEditing:YES];
    QX9_GCHomeFilterItemModel_MY7 *itemModel = self.datasourceArr[indexPath.row];
    switch (itemModel.itemType) {
            // 性别
        case GCHomeFilterItemTypeSex:
        {
            [self showSexPickerview];
        }
            break;
            // 认证状态
        case GCHomeFilterItemTypeCertify:
        {
            [self showCertifyPickerview];
        }
            break;
            // 所在地
        case GCHomeFilterItemTypeLocation:
        {
            [self showLocationPickerview];
        }
            break;
            // 年龄
        case GCHomeFilterItemTypeAge:
        {
            [self showAgePickerview];
        }
            break;
            // 身高
        case GCHomeFilterItemTypeHeight:
        {
            [self showHeightPickeview]; 
        }
            break;
            // 学历
        case GCHomeFilterItemTypeEducation:
        {
            [self showEducationPickerview];
        }
            break;
            // 年收入
        case GCHomeFilterItemTypeIncome:
        {
            [self showIncomePickerview];
        }
            break;
            // 家乡
        case GCHomeFilterItemTypeHometown:
        {
            [self showHometownPickerview];
        }
            break;
            // 车辆
        case GCHomeFilterItemTypeCar:
        {
            [self showCarPickerview];
        }
            break;
            // 房产
        case GCHomeFilterItemTypeHousing:
        {
            [self showHousingPickerview];
        }
            break;
        default:
            break;
    }
}
#pragma mark -- action
// 返回
-(void)leftClicked:(UIButton *)button{
    [self.navigationController gc_customPopAnimation];
}
// 重置
-(void)resetClicked:(UIButton *)button{
    [QX9_GCHomeFilterDataTool_MY7 resetFilterModelWithFilterModel:self.filterModel];
    [self reloadList];
    [self requestSetFilterWithOpType:GCHomeFilterViewControllerTypeReset];
}
// 完成
-(void)finishClicked:(UIButton *)button{
    [self requestSetFilterWithOpType:GCHomeFilterViewControllerTypeFinish];
}
// 刷新列表
-(void)reloadList{
    self.datasourceArr = [QX9_GCHomeFilterDataTool_MY7 getHomeFilterListArrWithFilterModel:self.filterModel];
    [self.tableView reloadData];
}
// 性别选择器
-(void)showSexPickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterDataTool_MY7 getSexModelWithFilterModel:self.filterModel];
    [MWAlerter alertHomeFilterSinglePickerTitle:@"性别" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
       // 更新数据
        self.filterModel = [QX9_GCHomeFilterDataTool_MY7 updateFilterModelWithItemType:GCHomeFilterItemTypeSex filterModel:self.filterModel selectString:selectString];
        [self reloadList];
    }];
}
// 真人认证选择器
-(void)showCertifyPickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterDataTool_MY7 getCertifyModelWithFilterModel:self.filterModel];
    [MWAlerter alertHomeFilterSinglePickerTitle:@"认证状态" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
        // 更新数据
        self.filterModel = [QX9_GCHomeFilterDataTool_MY7 updateFilterModelWithItemType:GCHomeFilterItemTypeCertify filterModel:self.filterModel selectString:selectString];;
        [self reloadList];
    }];
}
// 学历选择器
-(void)showEducationPickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterDataTool_MY7 getEducationModelWithFilterModel:self.filterModel];
    [MWAlerter alertHomeFilterSinglePickerTitle:@"学历" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
       
        self.filterModel = [QX9_GCHomeFilterDataTool_MY7 updateFilterModelWithItemType:GCHomeFilterItemTypeEducation filterModel:self.filterModel selectString:selectString];
        [self reloadList];
    }];
}
// 年收入选择器
-(void)showIncomePickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterDataTool_MY7 getIncomeModelWithFilterModel:self.filterModel];
    [MWAlerter alertHomeFilterSinglePickerTitle:@"年收入" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
       
        self.filterModel = [QX9_GCHomeFilterDataTool_MY7 updateFilterModelWithItemType:GCHomeFilterItemTypeIncome filterModel:self.filterModel selectString:selectString];
        [self reloadList];
    }];
}
// 车辆选择器
-(void)showCarPickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterDataTool_MY7 getCarModelWithFilterModel:self.filterModel];
    [MWAlerter alertHomeFilterSinglePickerTitle:@"车辆" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
       
        self.filterModel = [QX9_GCHomeFilterDataTool_MY7 updateFilterModelWithItemType:GCHomeFilterItemTypeCar filterModel:self.filterModel selectString:selectString];
        [self reloadList];
    }];
}
// 房产选择器
-(void)showHousingPickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    QX9_GCHomeFilterPickerviewModel_MY7 *model = [QX9_GCHomeFilterDataTool_MY7 getHousingModelWithFilterModel:self.filterModel];
    [MWAlerter alertHomeFilterSinglePickerTitle:@"房产" dataSourceArr:model.dataSourceArr selectString:model.selectString selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        StrongSelf(self);
       
        self.filterModel = [QX9_GCHomeFilterDataTool_MY7 updateFilterModelWithItemType:GCHomeFilterItemTypeHousing filterModel:self.filterModel selectString:selectString];
        [self reloadList];
    }];
}

// 年龄选择器
-(void)showAgePickerview{
    if([self femaleToast]) return;
    int minAge = self.filterModel.minAge;
    int maxAge = self.filterModel.maxAge;
    WeakSelf(self);
    [MWAlerter alertHomeFilterAgePickerTitle:@"年龄" minAge:minAge maxAge:maxAge selectedAction:^(int minAge, int maxAge) {
        StrongSelf(self);
        self.filterModel.minAge = minAge;
        self.filterModel.maxAge = maxAge;
        [self reloadList];
    }];
}

// 身高选择器
-(void)showHeightPickeview{
    if([self femaleToast]) return;
    WeakSelf(self);
    [MWAlerter alertHomeFilterHeightPickerTitle:@"身高" minHeight:self.filterModel.minHeight maxHeight:self.filterModel.maxHeight selectedAction:^(int minHeight, int maxHeight) {
        StrongSelf(self);
        self.filterModel.minHeight = minHeight;
        self.filterModel.maxHeight = maxHeight;
        [self reloadList];
    }];
}
// 家乡选择器
-(void)showHometownPickerview{
    if([self femaleToast]) return;
    WeakSelf(self);
    NSString *province = self.filterModel.hometownProvince;
    NSString *city = self.filterModel.hometownCity;
    if (province.length <= 0) {
        province = @"不限";
        city = @"不限";
    }
    else{
        if (city.length <= 0) {
            city = @"不限";
        }
    }
    [MWAlerter alertHomeFilterHometownPickerTitle:@"家乡" province:province city:city selectedAction:^(NSString *province, NSString *city) {
        StrongSelf(self);
        self.filterModel.hometownProvince = [province isEqualToString:@"不限"] ? @"" : province;
        self.filterModel.hometownCity = [city isEqualToString:@"不限"] ? @"" : city;
        [self reloadList];
    }];
}
// 所在地选择器 （规则：优先取接口数据，在取定位数据，在拿用户loc字段）
//（规则：优先取接口数据，否则不限，V1.0.2需求）
-(void)showLocationPickerview{
    
    if([self femaleToast]) return;
    
    WeakSelf(self);
    /*
    NSString *province = self.filterModel.province;
    NSString *city = self.filterModel.city;
    BOOL permission = [GCPermission authorizedWithType:GCPermissionType_Location];
    // 没有省份
    if (province.length <= 0) {
        // 有开启定位
        if (permission && MWCache.province.length) {
            province = [NSString gc_subStringWithFullString:MWCache.province LastString:@"省"];
            city = [NSString gc_subStringWithFullString:MWCache.city LastString:@"市"].length ? [NSString gc_subStringWithFullString:MWCache.city LastString:@"市"] : @"不限";
        }
        // 取user中的定位
        else{
            province = MWCache.user.loc.province;
            city = MWCache.user.loc.city;
        }
    }
    else{
        if (city.length <= 0) {
            city = @"不限";
        }
        
    }
     */
    NSString *province = self.filterModel.province.length > 0 ? [NSString gc_subStringWithFullString:self.filterModel.province LastString:@"省"] : @"不限";
    NSString *city = self.filterModel.city.length > 0 ? [NSString gc_subStringWithFullString:self.filterModel.city LastString:@"市"] : @"不限";;
    [MWAlerter alertHomeFilterLocationPickerTitle:@"所在地" province:province city:city selectedAction:^(NSString *province, NSString *city) {
        StrongSelf(self);
        self.filterModel.province = [province isEqualToString:@"不限"] ? @"" : province;;
        self.filterModel.city = [city isEqualToString:@"不限"] ? @"" : city;
        [self reloadList];
    }];
}
#pragma mark -- 接口

// 请求获取过筛接口
-(void)requestGetFilter{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCHomeFilterModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            self.filterModel = response.data;
            [self reloadList];
        }
    }]getHomeFilterList];
}
// 请求设置过筛条件接口
-(void)requestSetFilterWithOpType:(GCHomeFilterViewControllerType)opType{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCHomeFilterModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            [self.navigationController gc_customPopAnimation];
            !self.didActionHomeFilterVCHandle ?: self.didActionHomeFilterVCHandle(opType);
        }
    }]setHomeFilterListWithModel:self.filterModel];
}
// 请求搜索账号接口
-(void)requestSearchAccountWithAccount:(NSString *)account{
    WeakSelf(self);
    [[[[self.api makeHudOption:MWProgressHudOptionAll]makeDataClass:GCUserDetailModel.class] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            GCUserDetailModel *model = response.data;
            if (model.user.userId > 0) {
                // 跳转用户详情
                UIViewController *ctl = [GCMineModuleService getUserInfoViewController:model.user.userId  withFromType:GCUserDetailFromTypeNone];
                [self.navigationController pushViewController:ctl animated:YES];
            }
            else{
                MWToast.showMsg(@"用户不存在");
            }
        }
    }]setHomeFilterWithAccount:account];
}


/***
 女性用户不让筛选
 */
- (BOOL)femaleToast
{
//    if(MWCache.user.gender == GCGenderTypeFemale){
//        MWToast.showMsg(@"功能正在开发中");
//        return YES;
//    }
    return NO;
    
}

@end
