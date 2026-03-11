//
//  GCCreateAudioRoomViewController.m
//  GCRoom
//
//  Created by 麦迪逊 on 2022/4/12.
//

#import "QX9_GCCreateAudioRoomViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCCreateAudioRoomImageTableViewCell_MY7.h"
#import "QX9_GCCreateAudioRoomTextTableViewCell_MY7.h"
#import "QX9_GCCreateAudioRoomModel_MY7.h"
#import "QX9_GCCreateAudioRoomProvacyView_MY7.h"
#import "QX9_GCAudioRoomBackgroundSettingView_MY7.h"
#import "QX9_GCAudioRoomNameSettingView_MY7.h"
#import <GCPublic/GCFamilyDetailModel.h>
#import "QX9_GCAudioRoomViewController_MY7.h"
#import <GCPublic/QX9_GCPermission_MY7.h>
#import <GCPublic/QX9_GCWebViewURLHelp_MY7.h>
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCCreateAudioRoomViewController_MY7 ()<QX9_GCAudioRoomNameSettingViewDelegate_MY7,QX9_GCAudioRoomBackgroundSettingViewDelegate_MY7>
/* dataSource */
@property(nonatomic,strong)NSMutableArray *dataSource;
/* 房间名（默认登录用户昵称） */
@property(nonatomic,copy)NSString *roomName;
/* 房间公开 */
@property(nonatomic,assign)BOOL isRoomPublic;
/* 房间背景图序号（0开始） */
@property(nonatomic,assign)NSInteger roomBgIndex;

/* 是否 不同意协议（默认同意） */
@property(nonatomic,assign)BOOL isDisAgreeProtocol;
/* 确定 */
@property(nonatomic,strong)UIButton *sureBtn;
/* 协议 */
@property(nonatomic,strong)QX9_GCCreateAudioRoomProvacyView_MY7 *provacyView;

@end

@implementation QX9_GCCreateAudioRoomViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    [self configSubview];
    // 请求家族权限接口
    [self requestFamilyPerssion];
}

#pragma mark - data

// 绑定数据
-(void)bindData{
    [self.dataSource removeAllObjects];
    // 房间名
    QX9_GCCreateAudioRoomModel_MY7 *nameModel = [QX9_GCCreateAudioRoomModel_MY7 new];
    nameModel.cellType = GCCreateAudioRoomCellTypeName;
    nameModel.headerTitle = @"房间名称";
    nameModel.data = self.roomName;
    NSMutableArray *nameArr = [NSMutableArray arrayWithObject:nameModel];
    [self.dataSource addObject:nameArr];
    // 房间权限
    QX9_GCCreateAudioRoomModel_MY7 *accessModel = [QX9_GCCreateAudioRoomModel_MY7 new];
    accessModel.cellType = GCCreateAudioRoomCellTypeAccess;
    accessModel.headerTitle = @"房间权限";
    accessModel.data = self.isRoomPublic ? @"房间公开" : @"仅家族可进";//
    NSMutableArray *accessArr = [NSMutableArray arrayWithObject:accessModel];
    [self.dataSource addObject:accessArr];
    // 房间背景
    QX9_GCCreateAudioRoomModel_MY7 *imageModel = [QX9_GCCreateAudioRoomModel_MY7 new];
    imageModel.cellType = GCCreateAudioRoomCellTypeImage;
    imageModel.headerTitle = @"房间背景";
    imageModel.data = [NSString stringWithFormat:@"room_bg_%ld",(long)self.roomBgIndex];
    NSMutableArray *imageArr = [NSMutableArray arrayWithObject:imageModel];
    [self.dataSource addObject:imageArr];
}

#pragma mark - UI

-(void)configSubview{
    // 初始化默认数据
    self.roomName = [NSString stringWithFormat:@"%@的房间",MWCache.user.disPlayName];
    self.isRoomPublic = NO;
    self.roomBgIndex = 0;
    // 绑定数据
    [self bindData];
    // 导航栏
    [self setupNavBar];
    
    // tableview
    [self setupTableview];
    // 确定按钮
    [self.view addSubview:self.sureBtn];
    [self.sureBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(50);
        make.right.mas_equalTo(-32);
        make.left.mas_equalTo(32);
        make.bottom.mas_equalTo(-(NaviBar_H + 16));
    }];
    // 协议
    [self.view addSubview:self.provacyView];
    [self.provacyView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.height.mas_equalTo(18);
        make.bottom.equalTo(self.sureBtn.mas_top).mas_offset(-18);
    }];
}

/// 配置导航栏按钮
- (void)setupNavBar {
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    self.hidesNavigationBar = YES;
    self.navigationView.backgroundColor = [UIColor whiteColor];
    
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
    titleLab.text = @"创建房间";
}

// 配置tableview
-(void)setupTableview{
    self.tableView.frame = CGRectMake(0, NaviBar_H, Screen_W, Screen_H - NaviBar_H);
    self.tableView.bounces = NO;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
}

#pragma mark - tableview delegate datasource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView{
    return self.dataSource.count;
}
- (NSInteger)tableView:(nonnull UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSMutableArray *tempArr = self.dataSource[section];
    return tempArr.count;
}
- (nonnull UITableViewCell *)tableView:(nonnull UITableView *)tableView cellForRowAtIndexPath:(nonnull NSIndexPath *)indexPath {
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCCreateAudioRoomModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 图片
        case GCCreateAudioRoomCellTypeImage:
        {
            QX9_GCCreateAudioRoomImageTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomImageTableViewCell_MY7.class)];
            if (!cell) {
                cell = [[QX9_GCCreateAudioRoomImageTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomImageTableViewCell_MY7.class)];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.model = model;
            return cell;
        }
            break;
            
        default:
        {
            // 文本
            QX9_GCCreateAudioRoomTextTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomTextTableViewCell_MY7.class)];
            if (!cell) {
                cell = [[QX9_GCCreateAudioRoomTextTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCCreateAudioRoomTextTableViewCell_MY7.class)];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.model = model;
            return cell;
        }
            break;
    }
}

//- (CGFloat)tableView:(UITableView *)tableView estimatedHeightForRowAtIndexPath:(NSIndexPath *)indexPath {
//    return 100;
//}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCCreateAudioRoomModel_MY7 *model = tempArr[indexPath.row];
    if (model.cellType == GCCreateAudioRoomCellTypeImage) {
        return 100;
    }
    else{
        return 26;
    }
//    return UITableViewAutomaticDimension;
}
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *view = [UIView new];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectZero];
    lab.textColor = GCColor_Text4;
    lab.font = GCFont_Regular(11);
    [view addSubview:lab];
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.mas_equalTo(16);
        make.height.mas_equalTo(22);
    }];
    NSMutableArray *tempArr = self.dataSource[section];
    QX9_GCCreateAudioRoomModel_MY7 *model = [tempArr firstObject];
    lab.text = model.headerTitle;
    return view;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 48;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCCreateAudioRoomModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 房间名
        case GCCreateAudioRoomCellTypeName:
        {
            [self showRoomNameView];
        }
            break;
            // 房间权限
        case GCCreateAudioRoomCellTypeAccess:
        {
            [self showRoomAccess];
        }
            break;
            // 房间背景
        case GCCreateAudioRoomCellTypeImage:
        {
            [self showRoomBgView];
        }
            break;
        default:
            break;
    }
}

#pragma mark - lazy
-(NSMutableArray *)dataSource{
    if (!_dataSource) {
        _dataSource = [NSMutableArray new];
    }
    return _dataSource;
}

-(UIButton *)sureBtn{
    if (!_sureBtn) {
        _sureBtn = [UIButton new];
        [_sureBtn setTitle:@"确定" forState:UIControlStateNormal];
        [_sureBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_sureBtn setBackgroundColor:GCColor_Main];
        _sureBtn.titleLabel.font = GCFont_Regular(16);
        GCViewRadius(_sureBtn, 10);
        [_sureBtn addTarget:self action:@selector(sureClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sureBtn;
}

- (QX9_GCCreateAudioRoomProvacyView_MY7 *)provacyView{
    if (!_provacyView) {
        _provacyView = [[QX9_GCCreateAudioRoomProvacyView_MY7 alloc] initWithIsPlayRoom:NO];
        WeakSelf(self);
        // 点击同意/不同意
        _provacyView.clickAgreeActionHandler = ^(BOOL isAgree) {
            StrongSelf(self);
            self.isDisAgreeProtocol = !isAgree;
        };
        // 点击协议
        _provacyView.clickProvacyActionHandler = ^{
            StrongSelf(self);
            //协议点击
            UIViewController *vc = [GCModuleService getWkWebViewControllerWihtUrl:[QX9_GCWebViewURLHelp_MY7 getProtocalUrlWithType:GCAppProtocalTypeAudioRoom]];
            [self.navigationController pushViewController:vc animated:YES];
        };
    }
    return _provacyView;
}

#pragma mark - action

// 返回
-(void)backAction:(UIButton *)button{
    [self.navigationController popViewControllerAnimated:YES];
}

// 点击确定(保存数据)
-(void)sureClicked:(UIButton *)button{
    if (self.isDisAgreeProtocol) {
        NSString *msg = [NSString stringWithFormat:@"需同意%@的语聊房使用协议才可创建语聊房哦~",kAppName];
        MWToast.showMsg(msg);
        return;
    }
    // 请求麦克风权限
    [self micAccess];
}

// 房间名称
-(void)showRoomNameView{
    QX9_GCAudioRoomNameSettingView_MY7 *roomView = [[QX9_GCAudioRoomNameSettingView_MY7 alloc] showEditRoomNameWithRooName:self.roomName withFullBackgroundColor:GCColorFromStringA(@"000000", 0.6)];
    roomView.delegate = self;
}

// 房间权限
-(void)showRoomAccess{
    WeakSelf(self);
    MWAlerterMaker *maker = [MWAlerterMaker alertSheetTitle:@"房间权限" items:@[@"房间公开", @"仅家族可进"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        StrongSelf(self);
        self.isRoomPublic = index == 0 ? YES : NO;
        // 刷新数据
        [self reloadListData];
    }];
    [MWAlerter alertMaker:maker];
}

// 房间背景
-(void)showRoomBgView{
    
    QX9_GCAudioRoomBackgroundSettingView_MY7 *roomBgSelectView = [[QX9_GCAudioRoomBackgroundSettingView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 174 + SafeArea_H))];
    roomBgSelectView.backgroundColor = UIColor.whiteColor;
    roomBgSelectView.delegate = self;
    [roomBgSelectView attachDataWithImageIndex:self.roomBgIndex];
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:roomBgSelectView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_RoomBackground;
    maker.style.cornerRadius = 16;
    [MWAlerter alertMaker:maker];
}

// 刷新列表数据
-(void)reloadListData{
    [self bindData];
    [self.tableView reloadData];
}

#pragma mark - 房间名代理 GCAudioRoomNameSettingViewDelegate

/** 点击保存 */
- (void)roomNameViewActionSaveWithView:(QX9_GCAudioRoomNameSettingView_MY7 *)view roomName:(NSString *)roomName{
    
    self.roomName = roomName;
    [self reloadListData];
}

#pragma mark - 房间背景代理 GCAudioRoomBackgroundSettingViewDelegate
/// 更新背景图片(点击保存)
- (void)backgroundSettingView:(QX9_GCAudioRoomBackgroundSettingView_MY7 *)backgroundSettingView saveBackgroundImage:(NSString *)imageUrl imageIndex:(NSInteger)imageIndex originIndex:(NSInteger)originIndex{
    [MWAlerter hideAlerterId:GCAlerterId_RoomBackground];
    self.roomBgIndex = imageIndex;
    [self reloadListData];
}

#pragma mark - 接口

// 请求家族权限接口
-(void)requestFamilyPerssion{
    WeakSelf(self);
    [[[self.api makeDataClass:[GCFamilyPermission class]] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            GCFamilyPermission * model = response.data;
            self.isRoomPublic = model.isPublic;
            [self reloadListData];

        }
    }] getFamilyPermissionWithFamilyId:self.familyId];
}

// 请求创建语聊房
-(void)requestCreateRoom{
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            if (response.data[@"id"]) {
                int64_t roomId = [response.data[@"id"] longLongValue];
                if (roomId > 0) {
                    [self enterAudioRoomWithRoomId:roomId];
                }
            }
        }
    }]createRoomWithName:self.roomName backgroundImageId:self.roomBgIndex permission:self.isRoomPublic ? GCRoomPermissionOpen : GCRoomPermissionFamily familyId:self.familyId];
}

#pragma mark - 麦克风权限
// 麦克风权限
-(void)micAccess{
    // 进入房间前，先请求系统的麦克风权限
    BOOL permissionMic = [QX9_GCPermission_MY7 authorizedWithType:GCPermissionType_Microphone];
    if (!permissionMic) {
        [QX9_GCPermission_MY7 authorizeWithType:GCPermissionType_Microphone completion:^(BOOL granted, BOOL firstTime) {
            if (!granted && !firstTime) {
                [MWAlerter alertTitle:nil msg:GCKey_MicPermissionTip leftTitle:@"忽略" leftAction:^(MWAlerter *alerter) {
                } rightTitle:@"去开启" rightAction:^(MWAlerter *alerter) {
                    [GCModuleService openAppSetting];
                } hideWhenTouchOutside:YES];
            }
        }];
        return;
    }
    [self requestCreateRoom];
}
#pragma mark - 进入语聊房
-(void)enterAudioRoomWithRoomId:(int64_t)roomId{
    WeakSelf(self);
    [GCRoomModuleService enterAudioRoom:roomId mode:GCRoomModeFamily completion:^(MWResponseModel *response) {
        StrongSelf(self);
        for (UIViewController *vc in self.navigationController.viewControllers) {
            if ([vc isKindOfClass:[QX9_GCCreateAudioRoomViewController_MY7 class]]) {
                [self.navigationController popViewControllerAnimated:NO];
            }
        }
    }];
}


@end
