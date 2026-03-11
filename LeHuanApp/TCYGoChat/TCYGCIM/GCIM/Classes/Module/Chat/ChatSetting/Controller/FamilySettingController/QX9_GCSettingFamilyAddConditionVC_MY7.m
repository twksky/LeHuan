//
//  GCSettingFamilyAddConditionVC.m
//  GCIM
//
//  Created by xqh on 2022/2/22.
//

#import "QX9_GCSettingFamilyAddConditionVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCChatSettingCellItem_MY7.h"
#import "QX9_GCChatSettingCell_MY7.h"
#import "QX9_GCChatSettingSwitchCell_MY7.h"
#import "QX9_GCChatSettingCheckCell_MY7.h"
#import <GCReport/GCUserAppealModel.h>
#import <GCPublic/GCFamilyDetailModel.h>

@interface QX9_GCSettingFamilyAddConditionVC_MY7 ()
@property (nonatomic, strong) NSMutableArray *dataSource;

@property (nonatomic, strong) GCFamilyPermission *defaultPermisstion;
@end

@implementation QX9_GCSettingFamilyAddConditionVC_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    [self setNavi];
    
    [self.tableView registerClass:QX9_GCChatSettingCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingCell_MY7.class)];
    [self.tableView registerClass:QX9_GCChatSettingSwitchCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingSwitchCell_MY7.class)];
    [self.tableView registerClass:QX9_GCChatSettingCheckCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingCheckCell_MY7.class)];
    self.tableView.backgroundColor = GCColor_Background;
    
    self.defaultPermisstion = [GCFamilyPermission new];
    self.defaultPermisstion.anyone = self.familyDetail.permission.anyone;
    self.defaultPermisstion.audit = self.familyDetail.permission.audit;
    GCFamilyJoinCondition *joinCond = GCFamilyJoinCondition.new;
    joinCond.maleLevel = self.familyDetail.permission.joinCondition.maleLevel;
    joinCond.femaleLevel = self.familyDetail.permission.joinCondition.femaleLevel;
    self.defaultPermisstion.joinCondition = joinCond;

    [self loadData];
}

- (void)setNavi {
    self.view.backgroundColor = GCColor_Background;
    
    [self initNavigationItemWithTitle:@"" backgroundColor:UIColor.whiteColor showLine:NO];
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    title.text = @"家族加入条件";
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
        
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setTitle:@"保存" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
    rightBtn.titleLabel.font = GCFont_Regular(16);
    [rightBtn addTarget:self action:@selector(saveAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:rightBtn];
    [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.right.offset(-20);
    }];

    UIButton *backBtn = [UIButton new];
    [backBtn setImage:[GCModuleService imageNamed:@"icon_arrow_left_black"] forState:UIControlStateNormal];
    [backBtn addTarget:self action:@selector(backAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.navigationView addSubview:backBtn];
    [backBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.left.offset(0);
        make.width.mas_equalTo(62);
        make.height.mas_equalTo(22);
    }];

}


- (void)loadData {
    WeakSelf(self);
    self.dataSource = [NSMutableArray new];
    GCChatSettingSwitchCellItem *checkItem = [GCChatSettingSwitchCellItem new];
    checkItem.cTitle = @"是否需要审核";
    checkItem.state = self.familyDetail.permission.audit;
    checkItem.desc = self.familyDetail.permission.audit ? @"需要审核":@"不需要审核";
    __weak typeof(checkItem) weakcheckItem = checkItem;
    checkItem.switchChangeHandler = ^(BOOL state) {
        weakself.familyDetail.permission.audit = state;
        weakcheckItem.state = state;
        weakcheckItem.desc = weakself.familyDetail.permission.audit ? @"需要审核":@"不需要审核";
        NSIndexPath *indexPath = [NSIndexPath indexPathForRow:0 inSection:0];
        @try {
            [weakself.tableView beginUpdates];
            [weakself.tableView reloadRowsAtIndexPaths:@[indexPath] withRowAnimation:UITableViewRowAnimationAutomatic];
            [weakself.tableView endUpdates];
        } @catch (NSException *exception) {
            [self.tableView reloadData];
        } @finally {
            
        }
    };
    [self.dataSource addObject:@[checkItem]];;
    
    GCChatSettingSwitchCellItem *anyoneItem = [GCChatSettingSwitchCellItem new];
    anyoneItem.cTitle = @"允许任何人申请加入";
    anyoneItem.isCircleBtn = YES;
    anyoneItem.state = self.familyDetail.permission.anyone;

    GCChatSettingSwitchCellItem *customItem = [GCChatSettingSwitchCellItem new];
    customItem.cTitle = @"自定义";
    customItem.isCircleBtn = YES;
    customItem.state = !self.familyDetail.permission.anyone;
    
    
    __weak typeof(anyoneItem) weakanyoneItem = anyoneItem;
    __weak typeof(customItem) weakcustomItem = customItem;

    anyoneItem.switchChangeHandler = ^(BOOL state) {
        weakself.familyDetail.permission.anyone = state;
        weakanyoneItem.state = state;
        weakcustomItem.state = !state;
        [weakself.tableView reloadData];
    };

    customItem.switchChangeHandler = ^(BOOL state) {
        weakself.familyDetail.permission.anyone = !state;
        weakanyoneItem.state = !state;
        weakcustomItem.state = state;
        [weakself.tableView reloadData];
    };
    QX9_GCChatSettingCellItem_MY7 *manItem = [QX9_GCChatSettingCellItem_MY7 new];
    manItem.cTitle = @"男性土豪等级大于";
    manItem.desc = self.familyDetail.permission.joinCondition.maleLevel <= 0 ? @"" :  @(self.familyDetail.permission.joinCondition.maleLevel).stringValue;
    manItem.didSelectHandler = ^(id  _Nonnull item) {
        [weakself showAlertWithType:NO item:item];
    };
    QX9_GCChatSettingCellItem_MY7 *womanItem = [QX9_GCChatSettingCellItem_MY7 new];
    womanItem.cTitle = @"女性魅力等级大于";
    womanItem.desc = self.familyDetail.permission.joinCondition.femaleLevel <= 0 ? @"": @(self.familyDetail.permission.joinCondition.femaleLevel).stringValue;
    womanItem.didSelectHandler = ^(id  _Nonnull item) {
        [weakself showAlertWithType:YES item:item];
    };


    [self.dataSource addObject:@[anyoneItem,customItem,manItem,womanItem]];

    [self.tableView reloadData];
}

- (void)showAlertWithType:(BOOL)isWoman item:(QX9_GCChatSettingCellItem_MY7 *)item {
    NSMutableArray *numArray = [NSMutableArray new];
    for (int i = 1; i < 100; i++) {
        [numArray addObject:[NSString stringWithFormat:@"%d",i]];
    }
    NSString *selectStr = isWoman ? @(self.familyDetail.permission.joinCondition.femaleLevel).stringValue : @(self.familyDetail.permission.joinCondition.maleLevel).stringValue;
    
    NSString *title = isWoman ? @"女性魅力等级大于" : @"男性土豪等级大于";
    
    if (selectStr.integerValue == 0) {
        selectStr = nil;
    }
    
    WeakSelf(self);
    __weak typeof(item) weakitem = item;
    [MWAlerter alertHomeFilterSinglePickerTitle:title dataSourceArr:numArray selectString:selectStr selectedAction:^(MWAlerter *alerter, NSString *selectString) {
        weakitem.desc = selectString;
        if (isWoman) {
            weakself.familyDetail.permission.joinCondition.femaleLevel = selectString.longLongValue;
        } else {
            weakself.familyDetail.permission.joinCondition.maleLevel = selectString.longLongValue;
        }
        [weakself.tableView reloadData];
    }];

}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataSource.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (!self.dataSource.count) return 0;
    return  [self.dataSource[section] count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
   
    UITableViewCell<QX9_GCChatSettingCellInterface_MY7> *cell = nil;
    if (indexPath.section >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    if (indexPath.row >= [self.dataSource[indexPath.section] count]) {
        return UITableViewCell.new;
    }
    QX9_GCChatSettingCellItem_MY7 *item = self.dataSource[indexPath.section][indexPath.row];
    if (!item) {
        return UITableViewCell.new;
    }

    if ([item isMemberOfClass:QX9_GCChatSettingCellItem_MY7.class]) {
        cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingCell_MY7.class) forIndexPath:indexPath];
        cell.clipsToBounds = YES;
    } else if ([item isMemberOfClass:GCChatSettingSwitchCellItem.class]) {
        GCChatSettingSwitchCellItem *switchItem = (GCChatSettingSwitchCellItem *)item;
        if (switchItem.isCircleBtn) {
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingCheckCell_MY7.class) forIndexPath:indexPath];
        } else {
            cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingSwitchCell_MY7.class) forIndexPath:indexPath];
        }
    }  else {
        return UITableViewCell.new;
    }
    [cell reloadCellWithItem:item];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section == 1 && indexPath.row > 1) {
        return self.familyDetail.permission.anyone ? 0 : 54;
    }

    return 54;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {

    return 28.0;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    NSString *str = @"  加入条件";
    if (section == 1) {
        str = @"  加入门槛";
    }
    
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 28)];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, Screen_W, 28)];
    lab.font = GCFont_Regular(12);
    lab.textColor = GCColor_Text4;
    lab.text = str;
    [v addSubview:lab];
    return v;
    
}


#pragma mark - action

- (void)saveAction:(UIButton *)sender {

    if (!self.familyDetail.permission.anyone && (self.familyDetail.permission.joinCondition.maleLevel <= 0 && self.familyDetail.permission.joinCondition.femaleLevel <= 0)) {
        MWToast.show(@"自定义请输入1~99的数字");
        return;
    }
    
    dispatch_group_t aGroup = dispatch_group_create();
    dispatch_queue_t aQueue = dispatch_get_global_queue(DISPATCH_QUEUE_PRIORITY_DEFAULT, 0);
    
    MWToast *toast = MWToast.showHud();
    __block MWResponseModel *finalResp;
    __weak typeof(self) weakSelf = self;
    if (self.defaultPermisstion.audit != self.familyDetail.permission.audit) {
        ///审核状态有变化 - 请求
        dispatch_group_enter(aGroup);
        dispatch_group_async(aGroup, aQueue, ^{
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (!response.isSuccess) {
                    finalResp = response;
                }
                dispatch_group_leave(aGroup);
            }] updateFamilyWithType:GCFamilyUpdateType_audit famiyId:self.familyDetail.info.familyId value:@(self.familyDetail.permission.audit).stringValue];
        });
    }
    
    BOOL levelChange = NO;
    if (self.defaultPermisstion.anyone != self.familyDetail.permission.anyone) {
        //加入门槛有变化- 请求
        dispatch_group_enter(aGroup);
        dispatch_group_async(aGroup, aQueue, ^{
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (!response.isSuccess) {
                    finalResp = response;
                }
                dispatch_group_leave(aGroup);
            }] updateFamilyWithType:GCFamilyUpdateType_anyone famiyId:self.familyDetail.info.familyId value:@(self.familyDetail.permission.anyone).stringValue];
        });
        if (!self.familyDetail.permission.anyone) {
            levelChange = YES;
        }
    } else {
        if (!self.familyDetail.permission.anyone &&
            (self.familyDetail.permission.joinCondition.maleLevel != self.defaultPermisstion.joinCondition.maleLevel ||
             self.familyDetail.permission.joinCondition.femaleLevel !=
             self.defaultPermisstion.joinCondition.femaleLevel)) {
            levelChange = YES;
        }
    }
    if (levelChange) {
        dispatch_group_enter(aGroup);
        dispatch_group_async(aGroup, aQueue, ^{
            [[self.api makeCompletionHandler:^(MWResponseModel *response) {
                if (!response.isSuccess) {
                    finalResp = response;
                }
                dispatch_group_leave(aGroup);
            }] updateFamilyWithType:GCFamilyUpdateType_joinCondition famiyId:self.familyDetail.info.familyId value:self.familyDetail.permission.joinCondition.yy_modelToJSONString];
        });

    }

    
    dispatch_group_notify(aGroup, dispatch_get_main_queue(), ^{
        [toast hide];
        if (!finalResp) {
            MWToast.showMsg(@"操作成功");
            [self.navigationController popViewControllerAnimated:YES];
        } else {
            if (finalResp.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                if (self.familyDetail.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:self.familyDetail.info.account familyId:self.familyDetail.info.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(finalResp.msg);
            }
        }
    });
    
}

- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}



@end
