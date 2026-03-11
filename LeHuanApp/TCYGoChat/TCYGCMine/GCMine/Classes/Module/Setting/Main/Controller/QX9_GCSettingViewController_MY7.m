//
//  GCSettingViewController.m
//  GCMine
//
//  Created by 与非 on 2022/1/12.
//

#import "QX9_GCSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>

#import "QX9_GCSettingCell_MY7.h"

#import "QX9_GCAboutViewController_MY7.h"
#import "QX9_GCModifyPwdViewController_MY7.h"
#import "QX9_GCNobleSettingViewController_MY7.h"
#import "QX9_GCCallConvertSettingViewController_MY7.h"
#import "QX9_GCNewMsgSettingViewController_MY7.h"
#import "QX9_GCNormalSettingViewController_MY7.h"
#import "QX9_GCChargeSetingViewController_MY7.h"
#import "QX9_GCSecretSettingViewController_MY7.h"
#import "QX9_GCShieldSettingViewController_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/QX9_GCCacheManager_MY7.h>
#import "QX9_GCWriteOffViewController_MY7.h"
#import "QX9_GCSetPwdViewController_MY7.h"
#import <GCPublic/GCApi+Home.h>
#import "TCYGCAccostViewController.h"
#import "UIView+Gradient.h"

@interface QX9_GCSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;


@end

@implementation QX9_GCSettingViewController_MY7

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
    
    NSDictionary* infoDict =[[NSBundle mainBundle] infoDictionary];
    NSString*appName =[infoDict objectForKey:@"CFBundleDisplayName"];
    
    __weak typeof(self) weakSelf = self;
    
    QX9_GCSettingCellItemModel_MY7 *  chargeItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    chargeItem.title = @"收费设置";
    [chargeItem setDidSelectHandler:^(id  _Nonnull item) {
        
        if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
            [weakSelf.navigationController pushViewController:QX9_GCChargeSetingViewController_MY7.new animated:YES];
        }
        
    }];
    
    QX9_GCSettingCellItemModel_MY7 *  covPhoneItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    covPhoneItem.title = @"呼叫不通转手机";
#warning ghx TODO 判断
    covPhoneItem.content = @"未开启";
    covPhoneItem.titleShowRedPoint = YES;
    [covPhoneItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCCallConvertSettingViewController_MY7 * vc = [[QX9_GCCallConvertSettingViewController_MY7 alloc] init];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
    }];
    
//    [self.dataArr addObject:@[chargeItem,covPhoneItem]];
    if (MWCache.user.gender == GCGenderTypeFemale) {
        [self.dataArr addObject:@[chargeItem]];
    }
    
    QX9_GCSettingCellItemModel_MY7 *  beautyItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    beautyItem.title = @"美颜设置";
    [beautyItem setDidSelectHandler:^(id  _Nonnull item) {
        
        if (![GCRtcModuleService tipRtcIfHasCall:YES])  {
            [[[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
                [weakSelf.navigationController pushViewController:GCRtcModuleService.getBeautySettingViewController animated:YES];
            }] makeHudOption:(MWProgressHudOptionAll)] getUserSetting];
        }
    }];
    
    // 自定义搭讪语
    QX9_GCSettingCellItemModel_MY7 *accostItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    accostItem.title = @"自定义搭讪语";
    [accostItem setDidSelectHandler:^(id  _Nonnull item) {
        GCAccostViewController *accostVC = [GCAccostViewController new];
        [weakSelf.navigationController pushViewController:accostVC animated:YES];
    }];
    
//    GCSettingCellItemModel *  nobleItem = [[GCSettingCellItemModel alloc] init];
//    nobleItem.title = @"VIP特权设置";
//    [nobleItem setDidSelectHandler:^(id  _Nonnull item) {
//
//        GCNobleSettingViewController * vc = [[GCNobleSettingViewController alloc] init];
//        [weakSelf.navigationController pushViewController:vc animated:YES];
//
//    }];
    
    QX9_GCSettingCellItemModel_MY7 *  secretItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    secretItem.title = @"隐私设置";
    [secretItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCSecretSettingViewController_MY7 * vc = [[QX9_GCSecretSettingViewController_MY7 alloc] init];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
    }];
   
    QX9_GCSettingCellItemModel_MY7 *  normalItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    normalItem.title = @"通用设置";
    [normalItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCNormalSettingViewController_MY7 * vc = [[QX9_GCNormalSettingViewController_MY7 alloc] init];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
    }];
    
    QX9_GCSettingCellItemModel_MY7 *  newMsgItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    newMsgItem.title = @"新消息通知";
    [newMsgItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCNewMsgSettingViewController_MY7 * vc = [[QX9_GCNewMsgSettingViewController_MY7 alloc] init];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
    }];
    
    QX9_GCSettingCellItemModel_MY7 *  shieldItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    shieldItem.title = @"屏蔽管理";
    [shieldItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCShieldSettingViewController_MY7 * vc = [[QX9_GCShieldSettingViewController_MY7 alloc] init];
        [weakSelf.navigationController setHidesNavigationBar:YES];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
    }];
    
//    // 青少年模式
//    
//    
//    QX9_GCSettingCellItemModel_MY7 *  teenageItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
//    teenageItem.title = @"青少年模式";
//    [teenageItem setDidSelectHandler:^(id  _Nonnull item) {
//        
//        /*QX9_GCShieldSettingViewController_MY7 * vc = [[QX9_GCShieldSettingViewController_MY7 alloc] init];
//        [weakSelf.navigationController setHidesNavigationBar:YES];
//        [weakSelf.navigationController pushViewController:vc animated:YES];*/
//        UIViewController *vc  = [GCMineModuleService getTeenageMainViewControllerFromVc:1];
//        [weakSelf.navigationController setHidesNavigationBar:YES];
//        [weakSelf.navigationController pushViewController:vc animated:YES];
//        
//    }];
    
    
    QX9_GCSettingCellItemModel_MY7 *  cleanItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    cleanItem.title = @"清除缓存";
    cleanItem.content =  [NSString stringWithFormat:@"%.2fM",[[QX9_GCCacheManager_MY7 shareInstance] fileCacheSize]];
    __weak typeof(cleanItem) weakCleanItem = cleanItem;
    [cleanItem setDidSelectHandler:^(id  _Nonnull item) {
       //清除缓存
        [MWAlerter alertTitle:@"温馨提示" msg:@"清除缓存不会删除聊天记录,请放心使用~" leftTitle:@"取消" leftAction:nil rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
            
            [[QX9_GCCacheManager_MY7 shareInstance] cleanCache:^{
                MWToast.showMsg(@"清除缓存成功");
                weakCleanItem.content = @"0.00M";
                [weakSelf.tableView reloadData];
            }];
            
        } hideWhenTouchOutside:NO];
        
    }];
    
//    [self.dataArr addObject:@[beautyItem,accostItem,secretItem,normalItem,newMsgItem,shieldItem,teenageItem,cleanItem]];
    [self.dataArr addObject:@[beautyItem,accostItem,secretItem,normalItem,newMsgItem,shieldItem,cleanItem]];
    
    
    QX9_GCSettingCellItemModel_MY7 *  abountItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    abountItem.title = [NSString stringWithFormat:@"关于%@",appName];
    [abountItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCAboutViewController_MY7 * vc = [[QX9_GCAboutViewController_MY7 alloc] init];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
        
    }];
    
    QX9_GCSettingCellItemModel_MY7 *  modPwdItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    modPwdItem.title = @"修改密码";
    [modPwdItem setDidSelectHandler:^(id  _Nonnull item) {
        
        QX9_GCModifyPwdViewController_MY7 * vc = [[QX9_GCModifyPwdViewController_MY7 alloc] init];
        [weakSelf.navigationController pushViewController:vc animated:YES];
        
    }];
    // 注销
    QX9_GCSettingCellItemModel_MY7 *  writeOffItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    writeOffItem.title = @"账号注销";
    [writeOffItem setDidSelectHandler:^(id  _Nonnull item) {
        QX9_GCWriteOffViewController_MY7 *vc = [QX9_GCWriteOffViewController_MY7 new];
        [weakSelf.navigationController pushViewController:vc animated:YES];
    }];
    
    if (MWCache.user.setPwd) {
        [self.dataArr addObject:@[abountItem,modPwdItem,writeOffItem]];
    } else {
        [self.dataArr addObject:@[abountItem,writeOffItem]];
    }
   
    /*
    QX9_GCSettingCellItemModel_MY7 *  logoutItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    logoutItem.title = @"退出登录";
    [logoutItem setDidSelectHandler:^(id  _Nonnull item) {
        
       
        [weakSelf loginOut];

       
        
    }];
    [self.dataArr addObject:@[logoutItem]];
    */
    
   
}

#pragma mark- initUI

/// 载入UI
- (void)setupUI {
    
    [self initNavigationItemWithTitle:@"设置" backgroundColor:[UIColor whiteColor] showLine:NO];
    
    _tableView.backgroundColor = GCColor_Background;
    [_tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
        make.height.mas_equalTo(Screen_H - NaviBar_H);
    }];
    [self setExtraCellLineHidden:_tableView];
    //_tableView.estimatedRowHeight = 60;
    //_tableView.rowHeight = UITableViewAutomaticDimension;
    _tableView.contentInset = UIEdgeInsetsMake(0, 0, NaviBar_H, 0);
    _tableView.tableFooterView = [self tableFooterView];
}

- (UIView *)tableFooterView
{
    UIView *view = UIView.new;
    view.backgroundColor = [UIColor clearColor];
    view.frame = CGRectMake(0, 0, Screen_W, 40+ 50);
    
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"退出登录" forState:UIControlStateNormal];
    [btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Bold(16);
    [btn addTarget:self action:@selector(loginOut) forControlEvents:UIControlEventTouchUpInside];
    
    [view addSubview:btn];
    
    [btn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.offset(0);
        make.left.offset(30);
        make.right.offset(-30);
        make.height.equalTo(@(54));
    }];
    GCViewRadius(btn, 27);
    UIColor *color1 = GCColor_Main;
    UIColor *color2 = GCColor_Main;
    [btn setupGradientViewUpDownWithColors:@[color1,color2]];
    
    return view;
}

#pragma mark -TableView DataSource
- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataArr.count;
}
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataArr[section].count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    static NSString *CellIdentifierSetting = @"GCSettingCell";
    
    QX9_GCSettingCellItemModel_MY7 * item = self.dataArr[indexPath.section][indexPath.row];
    
   
    
    QX9_GCSettingCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:CellIdentifierSetting];
    if (cell == nil) {
        
        cell = [[QX9_GCSettingCell_MY7 alloc] initWithStyle:UITableViewCellStyleValue1 reuseIdentifier:CellIdentifierSetting];
    }
    [cell loadCellDate:item];
    
    if (indexPath.section== 0 && indexPath.row == 0) {
        [cell updateFirstCell];
    }
 
    cell.selectionStyle = UITableViewCellSelectionStyleNone;
    cell.accessoryType = UITableViewCellAccessoryNone;
    return cell;
    
}

#pragma mark TableView Delegate
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    
    if (indexPath.section == 0 && indexPath.row == 0) {
        return 70;
    }
    
    return 50;
}


-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    if (section == 0) {
        return 10;
    }
    return CGFLOAT_MIN;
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


#pragma mark - actions
- (void)loginOut
{
    WeakSelf(self);
    if (MWCache.usePhoneTypeLoginKey) {
        //判断是否设置过密码
        if (MWCache.user.setPwd) {
            [MWAlerter alertTitle:@"确定要退出吗" msg:@"退出后，不会删除历史数据，下次登录需要手动输入账号和密码" leftTitle:@"取消" leftAction:nil rightTitle:@"退出" rightAction:^(MWAlerter *alerter) {
                //退出登录
                [GCModuleService logout];
                
                
            } hideWhenTouchOutside:YES];
        } else {
            //设置密码界面
            QX9_GCSetPwdViewController_MY7 * vc = [QX9_GCSetPwdViewController_MY7 new];
            [vc setCompleteBlk:^{
                //退出登录
                [GCModuleService logout];
            }];
            [weakself.navigationController pushViewController:vc animated:YES];
        }
    }
    else{
        [MWAlerter alertTitle:@"确定要退出吗" msg:@"退出后，不会删除历史数据，下次登录需要手动输入账号和密码" leftTitle:@"取消" leftAction:nil rightTitle:@"退出" rightAction:^(MWAlerter *alerter) {
            //退出登录
            [GCModuleService logout];
        } hideWhenTouchOutside:YES];
    }
}

@end

