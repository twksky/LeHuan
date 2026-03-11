//
//  GCAudioPlayRoomInfoView.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCAudioPlayRoomInfoView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7.h"
#import "QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7.h"
#import "QX9_GCAudioPlayRoomInfoCellModel_MY7.h"
#import "QX9_GCAudioPlayRoomInfoModel_MY7.h"
#import "QX9_GCAudioPlayRoomInfoStyleView_MY7.h"
#import "QX9_GCAudioPlayRoomInfoNameView_MY7.h"
#import "GCAudioRoomViewModel.h"
#import "QX9_GCRoomAdminListViewController_MY7.h"
@interface QX9_GCAudioPlayRoomInfoView_MY7()<UITableViewDelegate,UITableViewDataSource,QX9_GCAudioPlayRoomInfoStyleViewDelegate_MY7,QX9_GCAudioPlayRoomInfoNameViewDelegate_MY7>
/* tableview */
@property(nonatomic,strong)UITableView *tableView;
/* 表头 */
@property(nonatomic,strong)UIView *tabHeaderView;
/* dataSource */
@property(nonatomic,strong)NSMutableArray *dataSource;
/* roomVM */
@property(nonatomic,strong)GCAudioRoomViewModel *roomVM;
@end
@implementation QX9_GCAudioPlayRoomInfoView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data{
    self.roomVM = data;
    [self resetData];
}
// 绑定数据
-(void)resetData{
    [self.dataSource removeAllObjects];
    NSMutableArray *secOneArr = NSMutableArray.new;
    NSMutableArray *secTwoArr = NSMutableArray.new;
    // 房间名
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *nameModel = QX9_GCAudioPlayRoomInfoCellModel_MY7.new;
    nameModel.cellType = GCAudioPlayRoomInfoCellTypeName;
    nameModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeTop;
    nameModel.isLine = YES;
    nameModel.isSwitch = NO;
    nameModel.title = @"房间名称";
    nameModel.desc = self.roomVM.room.name;
    if (MWCache.user.userId == self.roomVM.room.ownerId) {
        nameModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeTop;
        nameModel.isLine = YES;
    }
    else{
        nameModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeBoth;
        nameModel.isLine = NO;
    }
    // 房间类型
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *styleModel = QX9_GCAudioPlayRoomInfoCellModel_MY7.new;
    styleModel.cellType = GCAudioPlayRoomInfoCellTypeStyle;
    styleModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeBottom;
    styleModel.isLine = NO;
    styleModel.isSwitch = NO;
    styleModel.title = @"房间类型";
    NSString *styleDesc = @"";
    if (self.roomVM.mode == GCRoomModeAuction) {
        styleDesc = @"关系拍拍";
    }
    else if (self.roomVM.mode == GCRoomModeMatchMaking){
        styleDesc = @"心动交友";
    }
    styleModel.desc = styleDesc;
    // 自由上麦
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *micModel = QX9_GCAudioPlayRoomInfoCellModel_MY7.new;
    micModel.cellType = GCAudioPlayRoomInfoCellTypeMic;
    micModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeTop;
    micModel.isLine = YES;
    micModel.isSwitch = self.roomVM.room.micPermission == GCRoomMicPermissionNotFree ? NO : YES;
    micModel.title = @"自由上麦";
    micModel.desc = @"用户可自由上麦，无需经过房主和管理员同意";
    // 私密模式
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *privacyModel = QX9_GCAudioPlayRoomInfoCellModel_MY7.new;
    privacyModel.cellType = GCAudioPlayRoomInfoCellTypePrivacy;
    if (MWCache.user.userId == self.roomVM.room.ownerId) {
        privacyModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeNone;
        privacyModel.isLine = YES;
    }
    else{
        privacyModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeBottom;
        privacyModel.isLine = NO;
    }
    privacyModel.isSwitch = self.roomVM.room.permission == GCRoomPermissionOnlyLink ? YES : NO;
    privacyModel.title = @"私密模式";
    privacyModel.desc = @"房间不公开展示，只有通过房间分享链接才可进入";
    // 管理员
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *adminModel = QX9_GCAudioPlayRoomInfoCellModel_MY7.new;
    adminModel.cellType = GCAudioPlayRoomInfoCellTypeAdmin;
    adminModel.cornerType = GCAudioPlayRoomInfoCellCornerTypeBottom;
    adminModel.isLine = NO;
    adminModel.isSwitch = NO;
    adminModel.title = @"房间管理员设置";
    adminModel.desc = @"";
    
    // section
    [secOneArr addObject:nameModel];
    [secTwoArr addObject:micModel];
    [secTwoArr addObject:privacyModel];
    if (MWCache.user.userId == self.roomVM.room.ownerId) {
        [secOneArr addObject:styleModel];
        [secTwoArr addObject:adminModel];
    }
    
    [self.dataSource addObject:secOneArr];
    [self.dataSource addObject:secTwoArr];
    [self.tableView reloadData];
}
#pragma mark - UI

-(void)configSubview{
    // 列表
    [self addSubview:self.tableView];
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
}
#pragma mark - lazy
-(NSMutableArray *)dataSource{
    if (!_dataSource) {
        _dataSource = [NSMutableArray new];
    }
    return _dataSource;
}

-(UIView *)tabHeaderView{
    if (!_tabHeaderView) {
        _tabHeaderView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 40)];
        // 标题
        UILabel *titLab = [UILabel new];
        titLab.textColor = GCColor_Text1;
        titLab.font = GCFont_Semibold(16);
        titLab.text = @"房间设置";
        [_tabHeaderView addSubview:titLab];
        [titLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(12);
            make.height.mas_equalTo(22);
        }];
        // 关闭按钮
        UIButton *closeBtn = [UIButton new];
        [closeBtn addTarget:self action:@selector(closeClicked:) forControlEvents:UIControlEventTouchUpInside];
        [closeBtn setImage:[GCRoomModuleService imageNamed:@"room_info_close"] forState:0];
        // 按钮点击区域扩大
        [closeBtn mwui_setEnlargeEdgeWithLen:8];
        [_tabHeaderView addSubview:closeBtn];
        [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.right.mas_equalTo(-12);
            make.centerY.mas_equalTo(titLab.mas_centerY);
        }];
    }
    return _tabHeaderView;
}
// tableview
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectZero style:UITableViewStylePlain];
        _tableView.separatorColor = GCColor_Line;
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [UIView new];
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
        _tableView.bounces = NO;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.tableHeaderView = self.tabHeaderView;
    }
    return _tableView;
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
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 房间名、类型、管理员
        case GCAudioPlayRoomInfoCellTypeName:
        case GCAudioPlayRoomInfoCellTypeStyle:
        case GCAudioPlayRoomInfoCellTypeAdmin:
        {
            QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7.class)];
            if (!cell) {
                cell = [[QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7.class)];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.model = model;
            return cell;
        }
            break;
            
        default:
        {
            
            // switch
            QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7.class)];
            if (!cell) {
                cell = [[QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:NSStringFromClass(QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7.class)];
            }
            cell.selectionStyle = UITableViewCellSelectionStyleNone;
            cell.model = model;
            WeakSelf(self);
            cell.switchChangeHandler = ^(BOOL isOpen, QX9_GCAudioPlayRoomInfoCellModel_MY7 * _Nonnull cellModel) {
                StrongSelf(self);
                // 自由上麦
                if (cellModel.cellType == GCAudioPlayRoomInfoCellTypeMic) {
                    // 请求更新接口
                    GCRoomMicPermission micPerm = isOpen ? GCRoomMicPermissionFree : GCRoomMicPermissionNotFree;
                    [self requestUpdatePlayRoomWithOp:GCRoomInfoTypeOnMicFree value:@(micPerm).stringValue];
                }
                // 私密模式
                else if (cellModel.cellType == GCAudioPlayRoomInfoCellTypePrivacy){
                    // 请求更新接口
                    GCRoomPermission joinPerm = isOpen ? GCRoomPermissionOnlyLink : GCRoomPermissionOpen;
                    [self requestUpdatePlayRoomWithOp:GCRoomInfoTypePermission value:@(joinPerm).stringValue];
                }
            };
            return cell;
        }
            break;
    }
}
- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 房间名、类型、管理员
        case GCAudioPlayRoomInfoCellTypeName:
        case GCAudioPlayRoomInfoCellTypeStyle:
        case GCAudioPlayRoomInfoCellTypeAdmin:
        {
            return 40;
        }
            break;
            
        default:
        {
            return 58;
        }
            break;
    }
}
- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    UIView *view = [UIView new];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectZero];
    lab.textColor = GCColor_Text4;
    lab.font = GCFont_Regular(11);
    [view addSubview:lab];
    [lab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.height.mas_equalTo(22);
        make.bottom.mas_equalTo(-4);
    }];
    NSMutableArray *tempArr = self.dataSource[section];
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *model = [tempArr firstObject];
    switch (model.cellType) {
            // 房间名、类型、管理员
        case GCAudioPlayRoomInfoCellTypeName:
        case GCAudioPlayRoomInfoCellTypeStyle:
        case GCAudioPlayRoomInfoCellTypeAdmin:
        {
            lab.text = @"房间信息";
        }
            break;
            
        default:
        {
            lab.text = @"更多设置";
        }
            break;
    }
    
    return view;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 40;
}

-(void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath{
    NSMutableArray *tempArr = self.dataSource[indexPath.section];
    QX9_GCAudioPlayRoomInfoCellModel_MY7 *model = tempArr[indexPath.row];
    switch (model.cellType) {
            // 房间名
        case GCAudioPlayRoomInfoCellTypeName:
        {
            [self showRoomNameView];
        }
            break;
            // 房间类型
        case GCAudioPlayRoomInfoCellTypeStyle:
        {
            [self showRoomBgView];
        }
            break;
            // 管理员
        case GCAudioPlayRoomInfoCellTypeAdmin:
        {
            [self showAdminListVC];
        }
            break;
        default:
            break;
    }
}
#pragma mark - event
// 房间名称
-(void)showRoomNameView{
    QX9_GCAudioPlayRoomInfoNameView_MY7 *roomView = [[QX9_GCAudioPlayRoomInfoNameView_MY7 alloc] showEditRoomNameWithRooName:self.roomVM.room.name withFullBackgroundColor:GCColorFromStringA(@"000000", 0.6)];
    roomView.delegate = self;
}
// 房间类型
-(void)showRoomBgView{
    
    QX9_GCAudioPlayRoomInfoStyleView_MY7 *styleView = [[QX9_GCAudioPlayRoomInfoStyleView_MY7 alloc] initWithFrame:(CGRectMake(0, Screen_H, Screen_W, 226 + SafeArea_H))];
    styleView.backgroundColor = UIColor.whiteColor;
    styleView.delegate = self;
    styleView.selectRoomMode = self.roomVM.mode;
    MWAlerterMaker *maker = [MWAlerterMaker alertCustomView:styleView alertOption:MWAlerterOptionBottom hideWhenTouchOutside:YES];
    maker.alerterId = GCAlerterId_PlayRoomStyle;
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = GCColorFromStringA(@"000000", 0.6);
    [MWAlerter alertMaker:maker];
//    [[MWAlerter getAlerterId:GCAlerterId_PlayRoomInfoSetting] pushAlerterMaker:maker];
}
// 管理员列表view
-(void)showAdminListVC{
//    if (self.roomVM.owner.user.status == GCAccountStatusActivePartBan || self.roomVM.owner.user.status == GCAccountStatusActiveAllBan) {
//        return;
//    }
    QX9_GCRoomAdminListViewController_MY7 *vc = QX9_GCRoomAdminListViewController_MY7.new;
    vc.roomId = self.roomVM.roomId;
    MWAlerterMaker *maker = [MWAlerterMaker alertChildVc:vc cornerRadius:16 height:392 - 34 + SafeArea_H toParentVc:self.viewController];
    maker.alerterId = GCAlerterId_PlayRoomAddAdminListVC;
    maker.style.cornerRadius = 16;
    maker.style.backgroundColor = GCColorFromStringA(@"000000", 0.6);
    maker.alerterCategory = GCAlerterCategoryAudioRoom;
    [MWAlerter alertMaker:maker];
//    [[MWAlerter getAlerterId:GCAlerterId_PlayRoomInfoSetting] pushAlerterMaker:maker];
}

// 关闭弹窗
-(void)closeClicked:(UIButton *)button{
    [MWAlerter hideAlerterId:GCAlerterId_PlayRoomInfoSetting];
}
#pragma mark - 房间类型代理GCAudioPlayRoomInfoStyleViewDelegate
/** 点击确认按钮 */
- (void)didSureClickedWithSelectRoomMode:(GCRoomMode)selectRoomMode{
    [MWAlerter hideAlerterId:GCAlerterId_PlayRoomStyle];
    // 相同不更新
    if (selectRoomMode == self.roomVM.mode) {
        return;
    }
    // 请求更新接口
    [self requestUpdatePlayRoomWithOp:GCRoomInfoTypeMode value:@(selectRoomMode).stringValue];
}

/** 选中类型 */
- (void)selectStyleWithSelectRoomMode:(GCRoomMode)selectRoomMode{
    
}
#pragma mark - 房间名代理GCAudioPlayRoomInfoNameViewDelegate
/** 关闭弹窗 */
- (void)roomNameViewActionCloseWithView:(QX9_GCAudioPlayRoomInfoNameView_MY7 *)view{
    
}

/** 点击保存 */
- (void)roomNameViewActionSaveWithView:(QX9_GCAudioPlayRoomInfoNameView_MY7 *)view roomName:(NSString *)roomName{
    // 请求更新接口
    [self requestUpdatePlayRoomWithOp:GCRoomInfoTypeName value:roomName];
}

#pragma mark - 接口
// 请求更改娱乐房信息
-(void)requestUpdatePlayRoomWithOp:(GCRoomInfoType)op value:(NSString *)value{
    WeakSelf(self);
    [[[[GCApi new] makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        StrongSelf(self);
        if (response.isSuccess) {
            [self updateLocalDataWithOp:op value:value];
        }
        else{
            switch (op) {
                    // 私密模式
                case GCRoomInfoTypePermission:
                {
                    self.roomVM.room.permission = value.integerValue;
                    
                    // 请求本地数据
                    GCRoomPermission joinPerm = value.intValue == GCRoomPermissionOpen ? GCRoomPermissionOnlyLink : GCRoomPermissionOpen;
                    [self updateLocalDataWithOp:op value:@(joinPerm).stringValue];
                }
                    break;
                    // 上麦权限
                case GCRoomInfoTypeOnMicFree:
                {
                    // 请求本地数据
                    GCRoomMicPermission micPerm = value.integerValue == GCRoomMicPermissionFree ? GCRoomMicPermissionNotFree : GCRoomMicPermissionFree;
                    [self updateLocalDataWithOp:op value:@(micPerm).stringValue];
                }
                    break;
                default:
                    break;
            }
        }
    }]updatePlayRoomInfoWithRoomId:self.roomVM.roomId filedOp:op value:value];
}
// 更新本地数据
-(void)updateLocalDataWithOp:(GCRoomInfoType)op value:(NSString *)value{
    if ([self.delegate respondsToSelector:@selector(roomInfoView:didUpdateRoomInfoType:value:)]) {
        [self.delegate roomInfoView:self didUpdateRoomInfoType:op value:value];
    }
    // 刷新数据
    [self resetData];
}
@end
