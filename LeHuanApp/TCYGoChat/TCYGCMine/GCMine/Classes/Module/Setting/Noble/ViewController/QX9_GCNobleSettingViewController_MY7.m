//
//  GCNobleSettingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCNobleSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCSettingCell_MY7.h"
#import "QX9_GCSettingSwitchCell_MY7.h"

#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCSettingModel.h>

#import "QX9_GCOpenVIPViewController_MY7.h"
#import "QX9_GCRoamAlertView_MY7.h"
#import "QX9_GCMapSearchViewController_MY7.h"
#import "QX9_GCSearchLoactionModel_MY7.h"


@interface QX9_GCNobleSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
//@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

/// 贵族按钮
@property (nonatomic, strong) UIButton * payNobleBtn;
@property (nonatomic, strong)NSMutableArray *dataArr;

@property (nonatomic, strong)QX9_GCSettingCellItemModel_MY7 *roamSettingItem;
@property (nonatomic, strong)QX9_GCSettingCellSwitchItemModel_MY7 *hiddenDisItem; // 隐藏距离

@property (nonatomic, strong)QX9_GCSettingCellSwitchItemModel_MY7 *hiddenVisitItem; // 访问隐身
@property (nonatomic, strong)QX9_GCSettingCellSwitchItemModel_MY7 *hiddenInRankItem; // 排行隐身



@end

@implementation QX9_GCNobleSettingViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    [self setupUI];
    [self setupData];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}

#pragma mark- setupData

/// 载入数据
- (void)setupData {
    
    __weak typeof(self) weakSelf = self;
    /// 获取当前设置
    [[[self.api makeDataClass:[GCSettingModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            GCSettingModel * setting = response.data;
            [weakSelf setCellDataWithSetting:setting];
            [weakSelf getRoamInfo:NO];
            
        }
    }] getUserSetting];
    

}

- (void)getRoamInfo:(BOOL)showAlert
{
    if(![MWCache.user isFemale]){
        return;
    }
    
    MWProgressHudOption hudOp = MWProgressHudOptionOnlyMessage;//不需要loading
    if (showAlert) {
        hudOp = MWProgressHudOptionAll;
    }
    WeakSelf(self)
    [[[[self.api makeHudOption:hudOp] makeDataClass:[GCUserRoamModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if(response.isSuccess){
            GCUserRoamModel * roam = response.data;
            
            if(showAlert){
                [self showRoamAlertView:roam];
            }else{
                self.roamSettingItem.content = @"河南洛阳";
            }
        }
    }]queryRoamInfo];
    
   
}


- (void)configRoamSetting:(BOOL)distanceHidden
{
    if(![MWCache.user isFemale]){
        self.roamSettingItem.isHidden = YES;
        return;
    }
    
    self.roamSettingItem.isHidden = distanceHidden;
}

- (void)setCellDataWithSetting:(GCSettingModel *)setting {

    GCNobleSettingModel * noble = setting.noble;

    __weak typeof(self) weakSelf = self;
    _hiddenDisItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
   
    _hiddenDisItem.title = @"隐藏距离";
    _hiddenDisItem.des = @"对方看不到他与我的距离";
    _hiddenDisItem.isOn = noble.hideDistance;

    [_hiddenDisItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
       // weakSelf.hiddenDisItem.isOn = isOn;
        
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingNobleTypeHideDistance isOpen:isOn switchV:openView];
    }];
    
    _roamSettingItem =  [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    _roamSettingItem.title = @"漫游位置";
    [_roamSettingItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
        
        [weakSelf getRoamInfo:YES];
    }];
    [self configRoamSetting:!noble.hideDistance];
    
    //roamSettingItem.

    _hiddenVisitItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    _hiddenVisitItem.title = @"隐身访问";
    _hiddenVisitItem.des = @"访问他人时不留足迹";
    _hiddenVisitItem.isOn = noble.hideVisit;
    [_hiddenVisitItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
       // weakSelf.hiddenVisitItem.isOn = isOn;
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingNobleTypeHideVisit isOpen:isOn switchV:openView];
    }];
  
    
    _hiddenInRankItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    _hiddenInRankItem.title = @"排行榜隐身";
    _hiddenInRankItem.des = @"除活动榜单外不上榜";
    _hiddenInRankItem.isOn = noble.hideRank;
    [_hiddenInRankItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
       // weakSelf.hiddenInRankItem.isOn = isOn;
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingNobleTypeHideRank isOpen:isOn switchV:openView];
    }];
  
    
    
    [self.dataArr addObjectsFromArray:@[_hiddenDisItem,_roamSettingItem,_hiddenVisitItem,_hiddenInRankItem]];

    _tableView.tableFooterView.hidden = NO;
    [self.tableView reloadData];
}

/// 设置接口
- (void)setSwitchReqWithType:(GCSettingNobleType)type isOpen:(BOOL)isOpen switchV:(UISwitch *)switchV {
    /// 判读是否有权限设置
    WeakSelf(self)
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self)
        if (response.isSuccess) {
            switchV.on = isOpen;
        } else {
            switchV.on = !isOpen;
            MWToast.showMsg(response.msg);
        }
        [self reloadTableViewWithType:type on:switchV.on];
    }] setNobleWithType:type value:isOpen];
}

- (void)reloadTableViewWithType:(GCSettingNobleType)type on:(BOOL)isOn
{
    if(type == GCSettingNobleTypeHideDistance){
        self.hiddenDisItem.isOn = isOn;
        [self configRoamSetting:!isOn];
    }else if(type == GCSettingNobleTypeHideVisit){
        self.hiddenVisitItem.isOn = isOn;
    }else if (type == GCSettingNobleTypeHideRank){
        self.hiddenInRankItem.isOn = isOn;
    }
    [self.tableView reloadData];
}

#pragma mark- initUI

/// 载入UI
- (void)setupUI {

    [self initNavigationItemWithTitle:@"VIP特权设置" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    _tableView.backgroundColor = [UIColor whiteColor];
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
    
    //tableViewFooter
    UIView * footerView = [UIView new];
    footerView.backgroundColor = [UIColor clearColor];
    
    //按钮
    UIButton * payNobleBtn = [UIButton new];
    [payNobleBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    [payNobleBtn setTitle:@"开通VIP" forState:UIControlStateNormal];
    [payNobleBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [payNobleBtn addTarget:self action:@selector(payNobleAction) forControlEvents:UIControlEventTouchUpInside];
    payNobleBtn.titleLabel.font = GCFont_Medium(16);
    payNobleBtn.layer.cornerRadius = 7;
    payNobleBtn.clipsToBounds = YES;
    [footerView addSubview:payNobleBtn];
    [payNobleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(50);
        make.top.mas_equalTo(40);
        make.bottom.offset(-40);
    }];
    self.payNobleBtn = payNobleBtn;
    [payNobleBtn setTitle:@"开通VIP" forState:UIControlStateNormal];
    
    CGFloat height = [footerView systemLayoutSizeFittingSize:UILayoutFittingCompressedSize].height;
    CGFloat width = Screen_W;
    CGRect frame = footerView.frame;
    frame.size.height = height;
    frame.size.width = width;
    footerView.frame = frame;
    
    _tableView.tableFooterView = footerView;
    _tableView.tableFooterView.hidden = YES;
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    //return self.dataArr.count;
    return 1;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
        
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.row];
    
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
        
        [cell loadCellDate:switchItem];
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

#pragma mark TableView Delegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if(self.roamSettingItem.isHidden && indexPath.row == 1){
        return 0;
    }
    return 54;
}

-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return 10;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return CGFLOAT_MIN;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    return [[UIView alloc] init];
}


- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
}



#pragma mark- Event


// 开通VIP
- (void)payNobleAction {
    
    QX9_GCOpenVIPViewController_MY7 *vc = [[QX9_GCOpenVIPViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
}

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

#pragma mark - 漫游位置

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
    QX9_GCMapSearchViewController_MY7 *vc = [[QX9_GCMapSearchViewController_MY7 alloc] init];
    [self.navigationController pushViewController:vc animated:YES];
    
    WeakSelf(self)
    vc.selectLocationBlock = ^(QX9_GCSearchLoactionModel_MY7 * _Nonnull location) {
        [weakself uploadRoamInfo:location];
    };

}


- (void)uploadRoamInfo:(QX9_GCSearchLoactionModel_MY7 *)model
{
    NSDictionary *param = @{@"longitude":@(model.longitude),
                            @"latitude":@(model.latitude),
                            @"province":model.province ?: @"",
                            @"city":model.city ?: @""
    };
    
    [[[[self.api makeHudOption:MWProgressHudOptionOnlyMessage] makeParameters:param] makeCompletionHandler:^(MWResponseModel *response) {
        
        if(response.isSuccess){
            
        }
        
    }] updateRoamInfo];
}


@end
