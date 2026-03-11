//
//  GCSettingFamilyAudioRoomVC.m
//  GCIM
//
//  Created by xqh on 2022/4/26.
//

#import "QX9_GCSettingFamilyAudioRoomVC_MY7.h"
#import <GCPublic/GCFamilyDetailModel.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCChatSettingCheckCell_MY7.h"

@interface QX9_GCSettingFamilyAudioRoomVC_MY7 ()
@property (nonatomic, strong) NSArray *dataSource;

@property (nonatomic, assign) GCFamilyCreateAudioRoomPermissType createRoom;
@end

@implementation QX9_GCSettingFamilyAudioRoomVC_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    // Do any additional setup after loading the view.
    
    self.hidesNavigationBar = YES;

    [self setNavi];
    
    [self.tableView registerClass:QX9_GCChatSettingCheckCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingCheckCell_MY7.class)];
    self.tableView.backgroundColor = GCColor_Background;
        
    [self configData];
}

- (void)setNavi {
    self.view.backgroundColor = GCColor_Background;
    
    [self initNavigationItemWithTitle:@"" backgroundColor:UIColor.whiteColor showLine:NO];
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    title.text = @"家族语聊房";
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
    }];
        
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setTitle:@"保存" forState:UIControlStateNormal];
    [rightBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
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
- (void)configData {
    
    self.createRoom = self.familyDetail.permission.createRoom;
    if (self.createRoom == GCFamilyCreateAudioRoomPermissType_None) {
        self.createRoom = GCFamilyCreateAudioRoomPermissType_Anyone;
    }
    
    GCChatSettingSwitchCellItem *leaderItem = [GCChatSettingSwitchCellItem new];
    leaderItem.cTitle = @"仅允许族长及副族长创建";
    leaderItem.isCircleBtn = YES;
    leaderItem.state = (self.createRoom == GCFamilyCreateAudioRoomPermissType_patriarch);
    leaderItem.itemId = GCFamilyCreateAudioRoomPermissType_patriarch;

    GCChatSettingSwitchCellItem *elderItem = [GCChatSettingSwitchCellItem new];
    elderItem.cTitle = @"仅允许长老及以上创建";
    elderItem.isCircleBtn = YES;
    elderItem.state = (self.createRoom == GCFamilyCreateAudioRoomPermissType_Elder);
    elderItem.itemId = GCFamilyCreateAudioRoomPermissType_Elder;

    GCChatSettingSwitchCellItem *anyoneItem = [GCChatSettingSwitchCellItem new];
    anyoneItem.cTitle = @"家族成员皆可创建";
    anyoneItem.isCircleBtn = YES;
    anyoneItem.state = (self.createRoom == GCFamilyCreateAudioRoomPermissType_Anyone);
    anyoneItem.itemId = GCFamilyCreateAudioRoomPermissType_Anyone;
    
    WeakSelf(self);
    leaderItem.switchChangeHandler = ^(BOOL state) {
        [weakself checkSelectItem:GCFamilyCreateAudioRoomPermissType_patriarch];
    };

    elderItem.switchChangeHandler = ^(BOOL state) {
        [weakself checkSelectItem:GCFamilyCreateAudioRoomPermissType_Elder];
    };

    anyoneItem.switchChangeHandler = ^(BOOL state) {
        [weakself checkSelectItem:GCFamilyCreateAudioRoomPermissType_Anyone];
    };
    
    self.dataSource = @[leaderItem,elderItem,anyoneItem];

    [self.tableView reloadData];

}

- (void)checkSelectItem:(NSInteger)itemId {
    self.createRoom = itemId;
    [self.dataSource enumerateObjectsUsingBlock:^(GCChatSettingSwitchCellItem *obj, NSUInteger idx, BOOL * _Nonnull stop) {
        if (obj.itemId == itemId) {
            obj.state = YES;
        } else {
            obj.state = NO;
        }
    }];
    [self.tableView reloadData];
}


#pragma mark - UITableViewDataSource


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
   

    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    GCChatSettingSwitchCellItem *item = self.dataSource[indexPath.row];
    if (!item) {
        return UITableViewCell.new;
    }
    UITableViewCell<QX9_GCChatSettingCellInterface_MY7> *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingCheckCell_MY7.class) forIndexPath:indexPath];

    [cell reloadCellWithItem:item];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {

    return 54;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {

    return 30.0;
}


- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    NSString *str = @"  语聊房间门槛";
    
    UIView *v = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 30)];
    UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(16, 0, Screen_W, 30)];
    lab.font = GCFont_Regular(12);
    lab.textColor = GCColor_Text4;
    lab.text = str;
    [v addSubview:lab];
    return v;
    
}


#pragma mark - action

- (void)saveAction:(UIButton *)sender {
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            MWToast.showMsg(@"操作成功");
            weakself.familyDetail.permission.createRoom = weakself.createRoom;
            [weakself.navigationController popViewControllerAnimated:YES];
        } else {
            if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {

                if (MWCache.user.family.familyId == weakself.familyDetail.info.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {

                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }
        }
    }] updateFamilyWithType:GCFamilyUpdateType_createRoom famiyId:self.familyDetail.info.familyId value:@(weakself.createRoom).stringValue];

}

- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

@end
