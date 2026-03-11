//
//  GCNewMsgSettingViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCNewMsgSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "QX9_GCSettingCellItemModel_MY7.h"
#import "QX9_GCSettingCell_MY7.h"
#import "QX9_GCSettingSwitchCell_MY7.h"

#import <GCPublic/GCSettingModel.h>
#import <GCPublic/GCDataSource.h>

#import <GCPublic/QX9_GCPermission_MY7.h>
#import "QX9_GCWebViewURLHelp_MY7.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCNewMsgSettingViewController_MY7 ()<UITableViewDelegate,UITableViewDataSource>

/// 列表数据
@property (nonatomic, strong) NSMutableArray <NSArray *> * dataArr;

/// 新消息开关
//@property (nonatomic, strong) UISwitch * msgSwitch;
@property (nonatomic, strong) QX9_GCCommonSwitchView_MY7 * msgSwitch;

/// 新消息数据
@property (nonatomic, strong) QX9_GCSettingCellSwitchItemModel_MY7 *  reciverMsgItem;

@end

@implementation QX9_GCNewMsgSettingViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view, typically from a nib.
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(appBecomeFront) name:UIApplicationDidBecomeActiveNotification object:nil];
  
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

- (void)dealloc {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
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
    GCNotiSettingModel * noti = setting.nty;
    
    BOOL isPushAuthOpen = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Push];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  reciverMsgItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    reciverMsgItem.title = @"接收新消息通知";
    [reciverMsgItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        NSString *openTips = [NSString stringWithFormat:@"您已在系统中开启%@通知，请前往系统设置",kAppName];
        NSString *closeTips = [NSString stringWithFormat:@"您已在系统中关闭%@通知，请前往系统设置",kAppName];
        
        NSString * msgStr = isPushAuthOpen? openTips : closeTips;
        [MWAlerter alertTitle:@"温馨提示" msg:msgStr leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
            //switchV.on = !isOn;
            [openView setSwithOpen:!isOn];
            
        } rightTitle:@"去设置" rightAction:^(MWAlerter *alerter) {
            
            [GCModuleService openAppSetting];
            
        } hideWhenTouchOutside:NO];
        
//        [weakSelf setSwitchReqWithType:GCSettingNtyTypeNewMsg isOpen:isOn switchV:switchV];
    }];
    self.reciverMsgItem = reciverMsgItem;
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  topMsgNotiItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    topMsgNotiItem.title = @"顶部消息提醒";
    [topMsgNotiItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingNtyTypeTopMsg isOpen:isOn switchV:openView];
    }];
    
    
    reciverMsgItem.isOn = isPushAuthOpen;
    
    topMsgNotiItem.isOn = noti.topMsg;
    
    
    
    
    [self.dataArr addObject:@[reciverMsgItem,topMsgNotiItem]];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  notiShowMsgDetailItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    notiShowMsgDetailItem.title = @"通知显示消息详情";
    [notiShowMsgDetailItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingNtyTypeMsgDetail isOpen:isOn switchV:openView];
    }];
    
    notiShowMsgDetailItem.isOn = noti.msgDetail;

    [self.dataArr addObject:@[notiShowMsgDetailItem]];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  voiceItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    voiceItem.title = @"声音";
    [voiceItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        
        [weakSelf setSwitchReqWithType:GCSettingNtyTypeVoice isOpen:isOn switchV:openView];
    }];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  shakeItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    shakeItem.title = @"震动";
    [shakeItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingNtyTypeShake isOpen:isOn switchV:openView];
    }];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  gainGoldVoiceItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    gainGoldVoiceItem.title = @"获得金币声音";
    [gainGoldVoiceItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingNtyTypeCoin isOpen:isOn switchV:openView];
    }];
    
    voiceItem.isOn = noti.voice;
    shakeItem.isOn = noti.shake;
    gainGoldVoiceItem.isOn = noti.coin;
    
    [self.dataArr addObject:@[voiceItem,shakeItem,gainGoldVoiceItem]];
    
    QX9_GCSettingCellSwitchItemModel_MY7 *  notiForVoiceOrMeetItem = [[QX9_GCSettingCellSwitchItemModel_MY7 alloc] init];
    notiForVoiceOrMeetItem.title = @"语音通话提醒";
    [notiForVoiceOrMeetItem setSwitchChangeHandler:^(BOOL isOn, UIView * _Nonnull switchV) {
        QX9_GCCommonSwitchView_MY7 *openView = (QX9_GCCommonSwitchView_MY7 *)switchV;
        [weakSelf setSwitchReqWithType:GCSettingNtyTypeAudioVideo isOpen:isOn switchV:openView];
    }];
    notiForVoiceOrMeetItem.isOn = noti.audioVideo;

    [self.dataArr addObject:@[notiForVoiceOrMeetItem]];
    
    /*
    QX9_GCSettingCellItemModel_MY7 *  deviceMsgItem = [[QX9_GCSettingCellItemModel_MY7 alloc] init];
    deviceMsgItem.title = @"苹果手机及时接收消息设置";
    [deviceMsgItem setDidSelectHandler:^(QX9_GCSettingCellItemModel_MY7 * _Nonnull item) {
        UIViewController *ctl = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getWebUrlWithType:GCWebUrlTypeNotifyGuide]];
        [weakSelf.navigationController pushViewController:ctl animated:YES];
    }];
    [self.dataArr addObject:@[deviceMsgItem]];*/
    
    [self.tableView reloadData];
    
//    if (isPushAuthOpen != noti.newMsg) {
//        //设置与本地不一致，更新远程
//        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.5 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
//            [weakSelf setSwitchReqWithType:GCSettingNtyTypeNewMsg isOpen:isPushAuthOpen switchV:weakSelf.msgSwitch];
//        });
//    }
}

/// 设置接口
- (void)setSwitchReqWithType:(GCSettingNtyType)type isOpen:(BOOL)isOpen switchV:(QX9_GCCommonSwitchView_MY7 *)switchV {

    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
          //  switchV.on = isOpen;
            [switchV setSwithOpen:isOpen];
        } else {
           // switchV.on = !isOpen;
            [switchV setSwithOpen:!isOpen];
            MWToast.showMsg(response.msg);
        }
    }] setNewMsgNotiWithType:type value:isOpen];
}

#pragma mark- initUI
/// 载入UI
- (void)setupUI {
    
    [self initNavigationItemWithTitle:@"新消息通知" backgroundColor:[UIColor whiteColor] showLine:NO];
    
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
    
    _tableView.tableHeaderView = ({
        UIView * view = [UIView new];
        view.backgroundColor = [UIColor clearColor];
        view.frame = CGRectMake(0, 0, Screen_W, 10);
        view;
    });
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
        
        if (switchItem == self.reciverMsgItem) {
            self.msgSwitch = cell.openView;
        }
        
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.accessoryType = UITableViewCellAccessoryNone;
        return cell;
    }
}

#pragma mark TableView Delegate
-(CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section{
    return CGFLOAT_MIN;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return [[UIView alloc] init];
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    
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
   
    if (section == 0) {
        lab.text = @"若关闭，你将不再收到新消息通知提醒";
    }
    else if (section == 1) {
        lab.text =  [NSString stringWithFormat:@"若关闭，若收到%@消息时，通知提示将不显示发信人和内容摘要。",kAppName];
    }
    else if (section == 2) {
        lab.text = [NSString stringWithFormat:@"当%@运行时，你可以设置是否需要声音或振动提醒。",kAppName];
    } else {
        
    }
    
    
    return footerV;
}


- (void)setExtraCellLineHidden: (UITableView *)tableView{
    //隐藏多余的cell分割线
    UIView *view =[ [UIView alloc]init];
    view.backgroundColor = [UIColor clearColor];
    [tableView setTableFooterView:view];
    //    [tableView setTableHeaderView:view];
    
}

#pragma mark- Event

/// 后台到前台 刷新推送状态
- (void)appBecomeFront {
    BOOL isPushAuthOpen = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Push];
    self.reciverMsgItem.isOn = isPushAuthOpen;
    [self.tableView reloadData];
}

#pragma mark-  Getting
- (NSMutableArray *)dataArr {
    if (!_dataArr) {
        _dataArr = [[NSMutableArray alloc] init];
    }
    return _dataArr;
}

@end
