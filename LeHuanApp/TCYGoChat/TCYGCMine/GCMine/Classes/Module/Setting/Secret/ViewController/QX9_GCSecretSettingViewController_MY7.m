//
//  GCSecretSettingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCSecretSettingViewController_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCSettingCell_MY7.h"
#import "QX9_GCSettingSwitchCell_MY7.h"

#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCSettingModel.h>

@interface QX9_GCSecretSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

/// 隐藏自己的守护天使
@property (nonatomic, strong) QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenProtectItem;

/// 隐藏自己的守护者
@property (nonatomic, strong) QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenProtectedItem;
/// 隐藏自己的守护者 开关
//@property (nonatomic, strong) UISwitch * hiddenProtectedItemSwitchV;

@property (nonatomic, strong) QX9_GCCommonSwitchView_MY7 * hiddenProtectedItemSwitchV;

@end

@implementation QX9_GCSecretSettingViewController_MY7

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
    //获取现有配置
    [[[self.api makeDataClass:[GCSettingModel class]] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            
            GCSettingModel * setting = response.data;
            [weakSelf setCellDataWithSetting:setting];
        }
    }] getUserSetting];
  
}

- (void)setCellDataWithSetting:(GCSettingModel *)setting {
    
    __weak typeof(self) weakSelf = self;
    
    GCPrivacySettingModel * privacy = setting.privacy;
    
    
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenRichFavItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    hiddenRichFavItem.title = @"隐藏自己的土豪值、女神值";
    [hiddenRichFavItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingPrivacyTypeHideWealth isOpen:isOn switchV:openView];
    }];
    
    /*
    QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenSignItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    hiddenSignItem.title = @"隐藏自己的勋章";
    [hiddenSignItem setSwitchChangeHandler:^(BOOL isOn, UISwitch * _Nonnull switchV) {
       
        [weakSelf setSwitchReqWithType:GCSettingPrivacyTypeHideMedal isOpen:isOn switchV:switchV];
    }];*/
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenGiftItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    hiddenGiftItem.title = @"隐藏自己的礼物";
    [hiddenGiftItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingPrivacyTypeHideGift isOpen:isOn switchV:openView];
    }];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenProtectItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    hiddenProtectItem.title = @"隐藏自己的守护天使";

    [hiddenProtectItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingPrivacyTypeHideGuardAngel isOpen:isOn switchV:openView];
    }];
    
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  hiddenProtectedItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    hiddenProtectedItem.title = @"隐藏自己的守护者";
    [hiddenProtectedItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingPrivacyTypeHideGuardUser isOpen:isOn switchV:openView];
    }];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *hiddenDistanceItem = nil;
    if (MWCache.user.ut == GCUserTypeMember ||
        MWCache.user.ut == GCUserTypeLeader ||
        MWCache.user.ut == GCUserTypeSuper) {
        /*
        hiddenDistanceItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
        hiddenDistanceItem.title = @"隐藏距离及所在地";
        [hiddenDistanceItem setSwitchChangeHandler:^(BOOL isOn, UISwitch * _Nonnull switchV) {
           
            [weakSelf setSwitchReqWithType:GCSettingPrivacyTypeHideDistance isOpen:isOn switchV:switchV];
        }];
        hiddenDistanceItem.isOn = privacy.hideDistance;*/
        
    }
    

    hiddenRichFavItem.isOn = privacy.hideWealth;
   // hiddenSignItem.isOn = privacy.hideMedal;
    hiddenGiftItem.isOn = privacy.hideGift;
    
    hiddenProtectItem.isOn = privacy.hideGuardAngel;
    // 隐藏守护天使必定隐藏守护者
    hiddenProtectedItem.isOn = privacy.hideGuardUser;
    
//    self.hiddenProtectItem = hiddenProtectItem;
//    self.hiddenProtectedItem = hiddenProtectedItem;
    
//    [self.dataArr addObject:@[hiddenProtectItem,hiddenProtectedItem,hiddenRichFavItem,hiddenSignItem,hiddenGiftItem]];
    /*
    if (!hiddenDistanceItem) {
        [self.dataArr addObject:@[hiddenRichFavItem,hiddenGiftItem]];
    } else {
        [self.dataArr addObject:@[hiddenRichFavItem,hiddenGiftItem, hiddenDistanceItem]];
    }*/
    
    [self.dataArr addObject:@[hiddenRichFavItem,hiddenGiftItem,hiddenProtectItem,hiddenProtectedItem]];
    
    [self.tableView reloadData];
    
   
}

/// 设置接口
- (void)setSwitchReqWithType:(GCSettingPrivacyType)type isOpen:(BOOL)isOpen switchV:(QX9_GCCommonSwitchView_MY7 *)switchV {
    
    // 守护天使 开启时特殊处理
    if (type == GCSettingPrivacyTypeHideGuardAngel) {
        //此开关与隐藏自己的守护开关联动，若此项开启，将toast提示“隐藏守护天使会同时隐藏守护者哦”，并同时开启隐藏自己的守护开关；但若两项开启的情况下，可仅关闭隐藏自己的守护天使。
       
        if (isOpen) {
            
            //如果 守护天使开着，这个不能独立关闭
           // self.hiddenProtectedItemSwitchV.enabled = NO;
            self.hiddenProtectedItemSwitchV.canClick = NO;
            
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                
                if (response.isSuccess) {
                   // switchV.on = isOpen;
                    [switchV setSwithOpen:isOpen];
                } else {
                  //
                    //switchV.on = !isOpen;
                    [switchV setSwithOpen:!isOpen];
                    MWToast.showMsg(response.msg);
                }
            }] setPrivateWithType:type value:isOpen];
            
            if (isOpen != self.hiddenProtectedItemSwitchV.isOn) {
                
                MWToast.showMsg(@"隐藏守护天使会同时隐藏守护者哦");
                
                [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                    
                    if (response.isSuccess) {
                       // self.hiddenProtectedItemSwitchV.on = isOpen;
                        [self.hiddenProtectedItemSwitchV setSwithOpen:isOpen];
                    } else {
                        //self.hiddenProtectedItemSwitchV.on = !isOpen;
                        [self.hiddenProtectedItemSwitchV setSwithOpen:!isOpen];
                    }
                }] setPrivateWithType:GCSettingPrivacyTypeHideGuardUser value:isOpen];
            }
            
            return;
            
        } else {

            self.hiddenProtectedItemSwitchV.canClick = YES;
        }
       
        
    }
    
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        
        if (response.isSuccess) {
            //switchV.on = isOpen;
            [switchV setSwithOpen:isOpen];
        } else {
           // switchV.on = !isOpen;
            [switchV setSwithOpen:!isOpen];
            MWToast.showMsg(response.msg);
        }
    }] setPrivateWithType:type value:isOpen];
   
}

#pragma mark- initUI
/// 载入UI
- (void)setupUI {
    
    [self initNavigationItemWithTitle:@"隐私设置" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    _tableView.estimatedRowHeight = 60;
    _tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
//    GCSettingCellSwitchItemModel
//    GCSettingCellItemModel
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
    
    if ([item isMemberOfClass:[QX9_GCSettingCellItemModel_MY7 class]]) {
        //文字显示
        static NSString *CellIdentifierSetting = @"GCSettingCell";
        QX9_GCSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSetting];
        if (cell == nil) {
            
            cell = [[QX9_GCSettingCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSetting];
        }
        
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
        
        if (switchItem == self.hiddenProtectedItem) {
            self.hiddenProtectedItemSwitchV = cell.openView;
        }
        if (self.hiddenProtectItem.isOn) {
            //如果 守护天使开着，这个不能独立关闭
            self.hiddenProtectedItemSwitchV.canClick = NO;
        } else {
            self.hiddenProtectedItemSwitchV.canClick = YES;
        }
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
    
    
    
}

#pragma mark TableView Delegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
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

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end
