//
//  GCRoamSettingViewController.m
//  GCMine
//
//  Created by Apple on 2023/4/26.
//

#import "QX9_GCRoamSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCSettingCell_MY7.h"
#import "QX9_GCSettingSwitchCell_MY7.h"
#import "GCSettingModel.h"
#import "TCYGCApi+Mine.h"
#import "MWCache+MemoryAndDisk.h"
#import "TCYGCUserRoamModel.h"
#import "QX9_GCRoamAlertView_MY7.h"
#import "QX9_GCSearchLoactionModel_MY7.h"
#import "QX9_GCMapSearchViewController_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCOpenVIPViewController_MY7.h"

@interface QX9_GCRoamSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

@property (nonatomic, strong)NSMutableArray *datas;
@property (nonatomic, strong)QX9_GCSettingCellSwitchItemModel_MY7 *hiddenDisItem; // 隐藏距离开关
@property (nonatomic, strong)QX9_GCSettingCellSwitchItemModel_MY7 *hiddenRoamItem; // 隐藏位置漫游开关
@property (nonatomic, strong)QX9_GCSettingCellItemModel_MY7 *currentLocationItem; // 当前位置

// 漫游位置信息
@property (nonatomic, strong)GCUserRoamModel *roamInfo;
@property (nonatomic, strong)GCSettingModel *settingModel;


@end

@implementation QX9_GCRoamSettingViewController_MY7

- (void)dealloc
{
    
}

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
   // [self setupDatas];
    [self setupViews];
    [self requestSettingsInfo];
    
}

- (void)setupViews
{
    [self initNavigationItemWithTitle:@"位置隐藏" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    _tableView.estimatedRowHeight = 60;
    _tableView.estimatedSectionFooterHeight = 60;
    _tableView.sectionFooterHeight = UITableViewAutomaticDimension;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
}

- (void)setupDatas
{
    WeakSelf(self)
    _hiddenDisItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    _hiddenDisItem.title = @"位置显示";
    _hiddenDisItem.desIsInBottom = YES;
    [_hiddenDisItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        if([MWCache.user isMale] && !MWCache.user.vip.isVip){
            [openView setSwithOpen:!isOn];
            [weakself showVipAlert];
        }else{
            [weakself setSwitchReqWithType:GCSettingPrivacyTypeHideDistance isOpen:isOn switchV:openView];
        }
    }];
    
//    _hiddenRoamItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
//    _hiddenRoamItem.title = @"漫游位置";
//    [_hiddenRoamItem setSwitchChangeHandler:^(BOOL isOn, UISwitch * _Nonnull switchV) {
//       // weakSelf.hiddenDisItem.isOn = isOn;
//        //[weakself switchRoam:isOn switchV:switchV];
//        [weakself commonOpRaom:isOn switchV:switchV];
//
//    }];
//
//    _currentLocationItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
//    _currentLocationItem.title = @"当前漫游城市";
//    [_currentLocationItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
//        [weakself showRoamAlertView:weakself.roamInfo];
//
//    }];
//    [self.datas addObjectsFromArray:@[_hiddenDisItem,_hiddenRoamItem,_currentLocationItem]];
    [self.datas addObjectsFromArray:@[_hiddenDisItem]];

}


- (void)requestSettingsInfo
{
    /// 获取当前设置
    WeakSelf(self)
    [[[self.api makeDataClass:[GCSettingModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if (response.isSuccess) {
            self.settingModel = response.data;
//            [self requestRoamInfoWithCompletion:^{
            [self setupDatas];
            self.hiddenDisItem.isOn = self.settingModel.privacy.hideDistance;
//            self.hiddenRoamItem.isOn = self.settingModel.privacy.useRoamGps;
//            [self setUpRoamSetting:self.hiddenDisItem.isOn];
//            self.currentLocationItem.content = self.roamInfo.city ?: @"";
            [self.tableView reloadData];
//            }];
        }
    }] getUserSetting];
}

// 获取漫游位置信息
- (void)requestRoamInfoWithCompletion:(void (^)(void))completion
{
    WeakSelf(self)
    [[[[self.api makeHudOption:MWProgressHudOptionAll] makeDataClass:[GCUserRoamModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if(response.isSuccess){
            self.roamInfo = response.data;
        }
        if(completion) completion();
        
    }]queryRoamInfo];
}




- (void)setUpRoamSetting:(BOOL)distanceHidden
{
    if(![MWCache.user isFemale]){
        self.hiddenRoamItem.isHidden = YES;
        [self setUpCurrentLocationSetting];
        return;
    }
    self.hiddenRoamItem.isHidden = distanceHidden;
    [self setUpCurrentLocationSetting];
}

- (void)setUpCurrentLocationSetting
{
    self.currentLocationItem.isHidden = !(!self.hiddenRoamItem.isHidden && self.hiddenRoamItem.isOn);
}

/// 设置接口
- (void)setSwitchReqWithType:(GCSettingPrivacyType)type isOpen:(BOOL)isOpen switchV:(QX9_GCCommonSwitchView_MY7 *)switchV {
    /// 判读是否有权限设置
    WeakSelf(self)
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if (response.isSuccess) {
           
            [switchV setSwithOpen:isOpen];
        } else {
           // switchV.on = !isOpen;
            [switchV setSwithOpen:isOpen];
            MWToast.showMsg(response.msg);
        }
        [self reloadTableViewWithType:type on:switchV.isOn];
    }] setPrivateWithType:type value:isOpen];
}


- (void)reloadTableViewWithType:(GCSettingPrivacyType)type on:(BOOL)isOn
{
    if(type == GCSettingPrivacyTypeHideDistance){
        self.hiddenDisItem.isOn = isOn;
//        self.hiddenRoamItem.isOn = NO;
    }else if(type == GCSettingPrivacyTypeHideRoam){
//        self.hiddenRoamItem.isOn = isOn;
    }
//    [self setUpRoamSetting:self.hiddenDisItem.isOn];
    [self.tableView reloadData];
}

#pragma mark -TableView DataSource

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.datas.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
        
    QX9_GCSettingCellItemModel_MY7 * item = self.datas[indexPath.row];
    
    if ([item isMemberOfClass:[QX9_GCSettingCellItemModel_MY7 class]]) {
        //文字显示
        static NSString *CellIdentifierSetting = @"GCSettingCell";
        QX9_GCSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSetting];
        if (cell == nil) {
            
            cell = [[QX9_GCSettingCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSetting];
        }
        cell.hidden = item.isHidden;
        [cell loadCellDate:item];
        item.cell = cell;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    } else {
        //开关
        QX9_GCSettingCellSwitchItemModel_MY7 * switchItem = (QX9_GCSettingCellSwitchItemModel_MY7 *)item;
        static NSString *CellIdentifierSettingSwitch = @"GCSettingCellSwitch";
        QX9_GCSettingSwitchCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSettingSwitch];
        if (cell == nil) {
            cell = [[QX9_GCSettingSwitchCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSettingSwitch];
        }
        cell.hidden = item.isHidden;
        [cell loadCellDate:switchItem];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    QX9_GCSettingCellItemModel_MY7 * item = self.datas[indexPath.row];
    
    return item.isHidden ? 0 : 54;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}
//
//- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
//    return CGFLOAT_MIN;
//}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}


- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    
    if([MWCache.user isFemale]){
        UIView * footerV = [UIView new];
        footerV.backgroundColor = [UIColor clearColor];
        UILabel * lab = [UILabel new];
        lab.font = GCFont_Regular(14);
        lab.textColor = GCColor_Text4;
        lab.numberOfLines = 0;
        [footerV addSubview:lab];
        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.top.offset(5);
            make.right.offset(-16);
            make.bottom.offset(-10);
        }];
        
        NSString *txt = @"1. 开启隐藏距离开关---隐藏所有位置\n2.关闭隐藏距离开关，但开启了漫游位置---显示漫游位置\n3.关闭隐藏距离开关，但没开启漫游位置---显示真实位置";
        
        lab.text = @"";
    
        return footerV;
    }else{
        return [[UIView alloc] init];
    }
    
}


- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view = [[UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
}

#pragma mark - Getter
- (NSMutableArray *)datas
{
    if(!_datas){
        _datas = [[NSMutableArray alloc] init];
    }
    return _datas;
}


#pragma mark - 男性用户逻辑

- (void)showVipAlert
{
    WeakSelf(self)
    MWAlerterMaker *alertMaker = [MWAlerterMaker alertTitle:@"VIP才能隐藏位置哦" msg:nil leftTitle:@"取消" leftAction:nil rightTitle:@"开通VIP" rightAction:^(MWAlerter *alerter) {
        QX9_GCOpenVIPViewController_MY7 *vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
        [weakself.navigationController pushViewController:vc animated:YES];
    } hideWhenTouchOutside:NO];

    [MWAlerter alertMaker:alertMaker];
}

#pragma mark - 弹框

- (void)showRoamAlertView:(GCUserRoamModel *)roam
{
    QX9_GCRoamAlertView_MY7 * alertV = [[QX9_GCRoamAlertView_MY7 alloc] init];
    [alertV uploadRoamView:roam];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:alertV alertOption:(MWAlerterOptionCenter) hideWhenTouchOutside:NO];
    //    maker.style.backgroundColor = UIColor.clearColor;
    MWAlerter * alert = [MWAlerter alertMaker:maker];
    WeakSelf(self)
    alertV.closeAction = ^(NSInteger index) {
        StrongSelf(self)
        [alert hide];
        if(index == 1){
            [self gotoMapSearchVc];
        }
    };
}

- (void)gotoMapSearchVc
{
    BOOL permission = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Location];
    if (!permission) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Location completion:^(BOOL granted, BOOL firstTime) {
            if (!granted) {
                // 定位弹窗
                [MWAlerter alertLocation];
            }else{
                [self jumpToMapSearchVc];
            }
        }];
        return;
    }
    
    [self jumpToMapSearchVc];

}

- (void)jumpToMapSearchVc
{
    QX9_GCMapSearchViewController_MY7 *vc = [[QX9_GCMapSearchViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
    
    WeakSelf(self)
    vc.selectLocationBlock = ^(QX9_GCSearchLoactionModel_MY7 * _Nonnull location) {
        [weakself uploadRoamInfo:location];
    };
}


// 更新慢游位置信息
- (void)uploadRoamInfo:(QX9_GCSearchLoactionModel_MY7 *)model
{
    NSDictionary *param = @{@"longitude":@(model.longitude),
                            @"latitude":@(model.latitude),
                            @"province":model.province ?: @"",
                            @"city":model.city ?: @""
    };
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeParameters:param] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(response.isSuccess){
            self.roamInfo.dayCount += 1;
            if(self.roamInfo.dayCount <= 0){
                self.roamInfo.dayCount = 0;
            }
            self.roamInfo.sumCount -= 1;
            if(self.roamInfo.sumCount <= 0){
                self.roamInfo.sumCount = 0;
            }
            self.currentLocationItem.content = model.city ?: @"";
            self.currentLocationItem.isHidden = NO;
            self.hiddenRoamItem.isOn = YES;
            [self.tableView reloadData];
        }
        
    }] updateRoamInfo];
}

#pragma mark - 漫游位置切换

- (void)switchRoam:(BOOL)isOn switchV:(UISwitch *)switchV
{
    if(self.roamInfo == nil){
        WeakSelf(self)
        [self requestRoamInfoWithCompletion:^{
            [weakself commonOpRaom:isOn switchV:switchV];
        }];
        return;
    }
    [self commonOpRaom:isOn switchV:switchV];
}

- (void)commonOpRaom:(BOOL)isOn switchV:(UISwitch *)switchV
{
    if(![self.roamInfo hasRoamInfo]){
        switchV.on = !isOn;
        [self showRoamAlertView:self.roamInfo];
    }else{
        [self setSwitchReqWithType:GCSettingPrivacyTypeHideRoam isOpen:isOn switchV:switchV];
    }
}

@end
