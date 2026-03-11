//
//  GCMemberListViewController.m
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCMemberListViewController_MY7.h"
#import "QX9_GCMemberListCell_MY7.h"
#import "QX9_GCMemberListModel_MY7.h"
#import <GCPublic/GCApi+IM.h>
#import <GCPublic/GCApi+Message.h>
#import <YYModel/YYModel.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCUserDetailModel.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/GCIMModuleService.h>
#import "QX9_GCFriendInfoSectionHeader_MY7.h"
#import <MWPageState/MWPageState.h>
#import <IQKeyboardManager/IQKeyboardManager.h>
#import "UITextField+AFModule.h"
#import "AFTextModule.h"

@interface QX9_GCMemberListViewController_MY7 ()<UITextFieldDelegate>
//搜索框
@property (nonatomic, strong) UITextField *searchTextField;
//右上角按钮
@property (nonatomic, strong) UIButton *rightBtn;
//数据源
@property (nonatomic, strong) NSMutableArray *dataSource;
//搜索数据源
@property (nonatomic, strong) NSMutableArray *searchDataSource;
//请求model
@property (nonatomic, strong) GCReqMemberListModel *reqModel;
//群名称
@property (nonatomic, strong) NSMutableArray<NSString *> *groupTitles;
//不同角色映射表
@property (nonatomic, strong) NSMutableDictionary *dataDict;
//自己在群的角色
@property (nonatomic, assign) GCMemberRoleType myRole;
//搜索内容
@property (nonatomic, copy) NSString *searchKey;
//是否为搜索模式
@property (nonatomic, assign) BOOL isSearchMode;
//在搜索模式下对成员进行了操作，需要重新刷新数据
@property (nonatomic, assign) BOOL dataChangeInSearchMode;
//切换搜索模式前，是可以加载更多的
@property (nonatomic, assign) BOOL hasNextBeforeSearch;
@end

@implementation QX9_GCMemberListViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self setupViews];
    [self bindData];
}

//view相关初始化
- (void)setupViews {

    self.view.backgroundColor = UIColor.whiteColor;
    self.tableView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    //nav
    UIButton *rightBtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [rightBtn setImage:[GCIMModuleService imageNamed:@"im_icon_filter"] forState:UIControlStateNormal];
    rightBtn.frame = CGRectMake(0, 0, 30, 30);
    [rightBtn addTarget:self action:@selector(navRightAction) forControlEvents:UIControlEventTouchUpInside];
    self.rightBtn = rightBtn;
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc] initWithCustomView:rightBtn];
    self.navigationItem.rightBarButtonItem = rightItem;
    
    [self.view addSubview:self.searchTextField];
    [self.searchTextField mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H + 4);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.height.mas_equalTo(36);
    }];
    self.tableView.updatePageStateWhenReload = YES;
    self.tableView.allowsSelection = NO;
    self.tableView.makePageState(MWPageStateEmptyData).font(GCFont_Regular(14)).titleColor(GCColor_Text4).title(@"未搜索到你想要找的人～").image([GCIMModuleService imageNamed:@"friend_empty"]).offset(CGPointMake(0, -80));
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.bottom.mas_equalTo(0);
        make.top.equalTo(self.searchTextField.mas_bottom).offset(14);
    }];
    [self.tableView registerClass:QX9_GCMemberListCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCMemberListCell_MY7.class)];
    [self.tableView registerClass:QX9_GCFriendInfoSectionHeader_MY7.class forHeaderFooterViewReuseIdentifier:NSStringFromClass(QX9_GCFriendInfoSectionHeader_MY7.class)];
    [self addRefreshHeader];
}

//数据相关初始化
- (void)bindData {
    self.title = @"成员列表";
    if (self.viewType == GCMemberListViewType_Transfer) {
        self.title = @"转让族长选择成员";
    }
    self.myRole = GCMemberRoleTypeNormal;
    self.reqModel = [GCReqMemberListModel new];
    self.reqModel.size = 20;
    self.reqModel.pos = 0;
    self.reqModel.gId = self.familyId;
    self.reqModel.rankType = GCMemberRankTypeDayPre;
    [self getNetData:NO];
    [IQKeyboardManager sharedManager].enableAutoToolbar = NO;
    [IQKeyboardManager sharedManager].shouldResignOnTouchOutside = YES;
}

//获取网络数据
- (void)getNetData:(BOOL)isLoadMore {
    if (!isLoadMore) {
        [self.dataDict removeAllObjects];
        self.reqModel.pos = 0;
        self.tableView.contentOffset = CGPointZero;
    }
   
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCMemberListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        QX9_GCMemberListModel_MY7 *listModel = (QX9_GCMemberListModel_MY7 *)response.data;
        [self transformItemsFromModels:listModel.members];
        self.reqModel.pos = listModel.nextPos;
        [self orderItems];
        if (listModel.hasNext) {
            [self addRefreshFooter];
        }
        self.hasNextBeforeSearch = listModel.hasNext;
        [self.tableView refreshSuccessWithHasNextPage:listModel.hasNext];
    }] makeFailureHandler:^(MWResponseModel *response) {
        @strongify(self);
        [self.tableView refreshFailure];
    }] getGroupMemberListWithParam:[self.reqModel yy_modelToJSONObject]];
}

/// 搜索群成员
- (void)searchMember {
    [NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(searchRequest) object:nil];
    [self performSelector:@selector(searchRequest) withObject:nil afterDelay:0.3];
}

- (void)searchRequest {
    NSString *reqSearchKey = [self.searchKey copy];
    @weakify(self);
    [[[[self.api makeDataClass:QX9_GCMemberListModel_MY7.class] makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        if (!self.isSearchMode || ![reqSearchKey isEqualToString:self.searchKey]) {
            return;
        }
        QX9_GCMemberListModel_MY7 *listModel = (QX9_GCMemberListModel_MY7 *)response.data;
        [self.searchDataSource removeAllObjects];
        [self transformItemsFromModels:listModel.members];
        [self.tableView reloadData];
    }] makeFailureHandler:^(MWResponseModel *response) {
    }] searchGroupMemberWithId:self.familyId keyword:self.searchKey];
}

//网络数据转化为cellItem
- (void)transformItemsFromModels:(NSArray<GCFamilyMemberModel *> *)models {
    BOOL isFamilyMember = [MWCache.user isFamilyMember:self.familyId];
    [models enumerateObjectsUsingBlock:^(GCFamilyMemberModel * _Nonnull obj, NSUInteger idx, BOOL * _Nonnull stop) {
        QX9_GCMemberListCellItem_MY7 *item = [QX9_GCMemberListCellItem_MY7 new];
        item.avatarUrl = [obj.info.avatar gc_imageUrlWithQuality:20];
        item.nickName = obj.info.disPlayName;
        item.showRedName = obj.info.getRedNameRights;
        item.age = [NSDate getAgeWithTimeStap:obj.info.birthDay];
        item.isMe = obj.info.userId == MWCache.user.userId;
        item.prestige = obj.todayExp;
        item.nobleIconUrl = obj.noble.icon;
        if (obj.info.gender == GCGenderTypeMale) {
            item.charmLevel = obj.wealth.level;
            item.isMan = YES;
        } else {
            item.charmLevel = obj.charm.level;
            item.isMan = NO;
        }
        item.showPrestige = isFamilyMember;
        if (obj.info.userId == MWCache.user.userId) {
            self.myRole = obj.role;
        }
        @weakify(self);
        item.didSelectHandler = ^{
            @strongify(self);
            if (self.viewType == GCMemberListViewType_AT && MWCache.user.userId == obj.info.userId) {
                MWToast.showMsg(@"不可@自己哦～");
                return;
            }
            if (self.isSelectMode) {
                !self.selectMemberHandler ?: self.selectMemberHandler(obj);
                return;
            }
            [self dealClickCellActionWithModel:obj];
        };
        if (self.isSearchMode) {
            [self.searchDataSource addObject:item];
        } else {
            NSString *roleName = [self getRoleNameWithRole:obj.role];
            NSMutableArray *array = [self.dataDict objectForKey:roleName];
            if (!array) {
                array = [NSMutableArray array];
                [self.dataDict setObject:array forKey:roleName];
            }
            [array addObject:item];
        }
    }];
}

/// 分组排序
- (void)orderItems {
    [self.groupTitles removeAllObjects];
    [self.dataSource removeAllObjects];
    NSArray *titles = @[@"族长", @"副族长", @"长老", @"成员"];
    for (NSString *title in titles) {
        NSArray *array = [self.dataDict objectForKey:title];
        if (!array) {
            continue;
        }
        [self.groupTitles addObject:title];
        [self.dataSource addObject:array];
    }
}

/// 获取角色对应称呼
- (NSString *)getRoleNameWithRole:(GCMemberRoleType)role {
    switch (role) {
        case GCMemberRoleTypeLeader:
            return @"族长";
        case GCMemberRoleTypeElder:
            return @"长老";
        case GCMemberRoleTypeNormal:
            return @"成员";
        case GCMemberRoleTypeDeputyLeader:
            return @"副族长";
        default:
            return @"";
    }
}

/// 处理点击事件
- (void)dealClickCellActionWithModel:(GCFamilyMemberModel *)model {
    [self.searchTextField resignFirstResponder];
    BOOL isMuted = NO;
    //暂时只根据状态判断
    if (model.muteStatus == GCMemberMuteTypeMute) {
        isMuted = YES;
    }
    NSString *muteItem = isMuted ? @"解除禁言" : @"禁言";
    switch (self.myRole) {
        case GCMemberRoleTypeLeader: {
            if (model.role == GCMemberRoleTypeLeader) {
                [self jumpToUserControllerWithUserId:model.info.userId];
                return;
            }
            NSString *item1 = @"设置为副族长";
            NSString *item2 = @"设置为长老";
            if (model.role == GCMemberRoleTypeDeputyLeader) {
                item1 = @"撤销副族长";
            }
            if (model.role == GCMemberRoleTypeElder) {
                item2 = @"撤销长老";
            }
            [MWAlerter alertSheetTitle:@"更多" items:@[item1, item2, @"踢出该成员", @"查看资料", muteItem] itemAction:^(MWAlerter *alerter, NSInteger index) {
                if (index == 0) {
                    GCMemberRoleType role = model.role == GCMemberRoleTypeDeputyLeader ? GCMemberRoleTypeNormal : GCMemberRoleTypeDeputyLeader;
                    [self setMemberRoleWithModel:model role:role];
                } else if (index == 1) {
                    GCMemberRoleType role = model.role == GCMemberRoleTypeElder ? GCMemberRoleTypeNormal : GCMemberRoleTypeElder;
                    [self setMemberRoleWithModel:model role:role];
                } else if (index == 2) {
                    [self kickOutMemberWithUserId:model.info.userId userName:model.info.disPlayName];
                } else if (index == 3) {
                    [self jumpToUserControllerWithUserId:model.info.userId];
                } else if (index == 4) {
                    [self muteMemberWithUserId:model.info.userId userName:model.info.disPlayName muteStatus:isMuted ? GCMemberMuteTypeNormal : GCMemberMuteTypeMute completion:^{
                        model.muteStatus = isMuted ? GCFamilyMemberMuteTypeNormal : GCFamilyMemberMuteTypeMute;
                    }];
                }
            }];
        }
            break;
        case GCMemberRoleTypeDeputyLeader: {
            if (model.role == GCMemberRoleTypeLeader || model.role == GCMemberRoleTypeDeputyLeader) {
                [self jumpToUserControllerWithUserId:model.info.userId];
                return;
            }
            NSString *item1 = @"设置为长老";
            if (model.role == GCMemberRoleTypeElder) {
                item1 = @"撤销长老";
            }
            [MWAlerter alertSheetTitle:@"更多" items:@[item1, @"踢出该成员", @"查看资料", muteItem] itemAction:^(MWAlerter *alerter, NSInteger index) {
                if (index == 0) {
                    GCMemberRoleType role = model.role == GCMemberRoleTypeElder ? GCMemberRoleTypeNormal : GCMemberRoleTypeElder;
                    [self setMemberRoleWithModel:model role:role];
                } else if (index == 1) {
                    [self kickOutMemberWithUserId:model.info.userId userName:model.info.disPlayName];
                } else if (index == 2) {
                    [self jumpToUserControllerWithUserId:model.info.userId];
                } else if (index == 3) {
                    [self muteMemberWithUserId:model.info.userId userName:model.info.disPlayName muteStatus:isMuted ? GCMemberMuteTypeNormal : GCMemberMuteTypeMute completion:^{
                        model.muteStatus = isMuted ? GCMemberMuteTypeNormal : GCMemberMuteTypeMute;
                    }];
                }
            }];
        }
            break;
        case GCMemberRoleTypeElder: {
            if (model.role == GCMemberRoleTypeLeader ||
                model.role == GCMemberRoleTypeDeputyLeader ||
                model.role == GCMemberRoleTypeElder) {
                [self jumpToUserControllerWithUserId:model.info.userId];
                return;
            }
            [MWAlerter alertSheetTitle:@"更多" items:@[@"查看资料", muteItem] itemAction:^(MWAlerter *alerter, NSInteger index) {
                if (index == 0) {
                    [self jumpToUserControllerWithUserId:model.info.userId];
                } else if (index == 1) {
                    [self muteMemberWithUserId:model.info.userId userName:model.info.disPlayName muteStatus:isMuted ? GCMemberMuteTypeNormal : GCMemberMuteTypeMute completion:^{
                        model.muteStatus = isMuted ? GCMemberMuteTypeNormal : GCMemberMuteTypeMute;
                    }];
                }
            }];
        }
            break;
        case GCMemberRoleTypeNormal: {
            [self jumpToUserControllerWithUserId:model.info.userId];
        }
            break;

        default:
            break;
    }
}

/// 禁言/解禁 某成员
- (void)muteMemberWithUserId:(int64_t)userId userName:(NSString *)userName muteStatus:(GCMemberMuteType)muteStatus completion:(void(^)(void))completion {
    @weakify(self);
    void(^reqMuteMemberBlock)(void) = ^{
        @strongify(self);
        GCReqMuteMemberModel *reqModel = [GCReqMuteMemberModel new];
        reqModel.familyId = self.familyId;
        reqModel.userId = userId;
        reqModel.status = muteStatus;
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            NSString *tip = @"";
            if (muteStatus == GCMemberMuteTypeNormal) {
                MWToast.showMsg(@"解除禁言成功");
                tip = [NSString stringWithFormat:@"%@已被解除禁言",userName];
            } else {
                MWToast.showMsg(@"禁言成功");
                tip = [NSString stringWithFormat:@"%@已被禁言",userName];
            }
            [GCApi createAndSendLocalNormalSystemMessageWithText:tip conversationId:self.familyId conversationType:GCConversationTypeGroupChat];

            !completion ?: completion();
        }] makeFailureHandler:^(MWResponseModel *response) {
            if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                
                if (MWCache.user.family.familyId == self.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                        
                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }
        }] muteMemberWithParam:[reqModel yy_modelToJSONObject]];
    };
    
    if (muteStatus == GCMemberMuteTypeMute) {
        [MWAlerter alertTitle:@"确定禁言对方吗？" msg:[NSString stringWithFormat:@"你将对用户%@进行1小时的聊天室禁言操作。你确定要这么做吗？", userName] leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
                
        } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
            reqMuteMemberBlock();
        } hideWhenTouchOutside:NO];
    } else {
        reqMuteMemberBlock();
    }
}

/// 设置群成员角色
- (void)setMemberRoleWithModel:(GCFamilyMemberModel *)model role:(GCMemberRoleType)role {
    
    NSString *item1 = @"已被设置为副族长";
    if (role == GCMemberRoleTypeNormal) {
        if (model.role == GCMemberRoleTypeDeputyLeader) {
            item1 = @"已被撤销副族长";
        } else if (model.role == GCMemberRoleTypeElder) {
            item1 = @"已被撤销长老";
        }
    
    } else if (role == GCMemberRoleTypeDeputyLeader) {
        item1 = @"已被设置为副族长";
    } else if (role == GCMemberRoleTypeElder) {
        item1 = @"已被设置为长老";
    }

    
    GCReqSetMemberRoleModel *reqModel = [GCReqSetMemberRoleModel new];
    reqModel.familyId = self.familyId;
    reqModel.userId = model.info.userId;
    reqModel.role = role;
    @weakify(self);
    [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
        @strongify(self);
        MWToast.show(@"操作成功");
        NSString *msgStr = [NSString stringWithFormat:@"%@%@",model.info.disPlayName,item1];
        [GCApi createAndSendLocalNormalSystemMessageWithText:msgStr conversationId:self.familyId conversationType:GCConversationTypeGroupChat];
        if (self.isSearchMode) {
            self.dataChangeInSearchMode = YES;
            model.role = role;
            return;
        }
        [self getNetData:NO];
    }] makeFailureHandler:^(MWResponseModel *response) {
        if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
            
            if (MWCache.user.family.familyId == self.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                    
                }];
            } else {
                MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
            }
        } else {
            MWToast.showMsg(response.msg);
        }
    }] setMemberRoleWithParam:[reqModel yy_modelToJSONObject]];
}

/// 移出群成员
- (void)kickOutMemberWithUserId:(int64_t)userId userName:(NSString *)userName {
    WeakSelf(self);
    [MWAlerter alertTitle:@"确定踢对方出家族吗？" msg:[NSString stringWithFormat:@"你将将用户%@踢出家族。你确定要这么做吗？", userName] leftTitle:@"取消" leftAction:^(MWAlerter *alerter) {
            
    } rightTitle:@"确定" rightAction:^(MWAlerter *alerter) {
        @weakify(self);
        [[[self.api makeSuccessHandler:^(MWResponseModel *response) {
            @strongify(self);
            MWToast.showMsg(@"操作成功");
            if (self.isSearchMode) {
                self.dataChangeInSearchMode = YES;
                [self searchMember];
                return;
            }
            [self getNetData:NO];
        }] makeFailureHandler:^(MWResponseModel *response) {
            if (response.code == GCResponseCodeFailedSendMsg_FamilyFreed) {
                
                if (MWCache.user.family.familyId == weakself.familyId && MWCache.user.family.role == GCFamilyMemberRoleTypeLeader) {
                    [GCReportModuleService requestFamilyFreedStatus:MWCache.user.family.account familyId:MWCache.user.family.familyId showAlert:YES appealStatusComplete:^(GCFamilyStatus status, id model, NSString *account) {
                        
                    }];
                } else {
                    MWToast.showMsg(@"家族暂被冻结，请联系族长申请");
                }
            } else {
                MWToast.showMsg(response.msg);
            }
        }] kickOutMemberWithFamilyId:self.familyId userId:userId];
    } hideWhenTouchOutside:NO];
}

/// 导航栏右边按钮点击事件
- (void)navRightAction {
    if (self.isSearchMode) {
        return;
    }
    [self.searchTextField resignFirstResponder];
    [MWAlerter alertSheetTitle:@"排序" items:@[@"按总威望排序", @"按今日威望排序"] itemAction:^(MWAlerter *alerter, NSInteger index) {
        self.reqModel.rankType = index == 1 ? GCMemberRankTypeDayPre : GCMemberRankTypeTotalPre;
        [self getNetData:NO];
    }];
}

/// 新增tableview refreshFooter
- (void)addRefreshFooter {
    @weakify(self);
    [self.tableView attachRefreshFooterBlock:^{
        @strongify(self);
        [self getNetData:YES];
    }];
}

- (void)addRefreshHeader {
    @weakify(self);
    [self.tableView attachRefreshHeaderBlock:^{
        @strongify(self);
        [self getNetData:NO];
    }];
}

//跳转到用户详情
- (void)jumpToUserControllerWithUserId:(int64_t)userId {
    UIViewController *ctl = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeFamilyMemberList];
    [self.navigationController pushViewController:ctl animated:YES];
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
    NSString *text = textField.text;
    if (text.length > 0) {
        self.isSearchMode = YES;
        self.rightBtn.hidden = YES;
        self.searchKey = text;
        self.tableView.mj_header = nil;
        self.tableView.mj_footer = nil;
        [self searchMember];
    } else {
        self.searchKey = @"";
        self.isSearchMode = NO;
        self.rightBtn.hidden = NO;
        [self addRefreshHeader];
        if (self.hasNextBeforeSearch) {
            [self addRefreshFooter];
        }
        if (self.dataChangeInSearchMode) {
            [self getNetData:NO];
        } else {
            [self.tableView reloadData];
            self.tableView.contentOffset = CGPointZero;
        }
    }
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    if (self.isSearchMode) {
        return 1;
    }
    return self.groupTitles.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.isSearchMode) {
        return self.searchDataSource.count;
    }
    if (section >= self.dataSource.count) {
        return 0;
    }
    NSArray *array = [self.dataSource objectAtIndex:section];
    return array.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    QX9_GCMemberListCellItem_MY7 *item = nil;
    if (self.isSearchMode) {
        if (indexPath.row >= self.searchDataSource.count) {
            return UITableViewCell.new;
        }
        item = [self.searchDataSource objectAtIndex:indexPath.row];
    } else {
        if (indexPath.section >= self.dataSource.count) {
            return UITableViewCell.new;
        }
        NSArray *array = [self.dataSource objectAtIndex:indexPath.section];
        item = [array objectAtIndex:indexPath.row];
    }
    QX9_GCMemberListCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCMemberListCell_MY7.class) forIndexPath:indexPath];
    [cell reloadWithItem:item];
    return cell;
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (self.isSearchMode) {
        return UIView.new;
    }
    if (section >= self.groupTitles.count) {
        return UIView.new;
    }
    QX9_GCFriendInfoSectionHeader_MY7 *header = [tableView dequeueReusableHeaderFooterViewWithIdentifier:NSStringFromClass(QX9_GCFriendInfoSectionHeader_MY7.class)];
    header.contentView.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
    NSString *title = [self.groupTitles objectAtIndex:section];
    [header reloadHeaderWithTitle:title];
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (self.isSearchMode) {
        return 0.0001;
    }
    return 28.f;
}

- (void)scrollViewWillBeginDragging:(UIScrollView *)scrollView {
    [self.searchTextField resignFirstResponder];
}

#pragma mark - Getter

- (NSMutableArray *)dataSource {
    if (!_dataSource) {
        _dataSource = [NSMutableArray array];
    }
    return _dataSource;
}

- (NSMutableDictionary *)dataDict {
    if (!_dataDict) {
        _dataDict = [NSMutableDictionary dictionary];
    }
    return _dataDict;
}

- (NSMutableArray<NSString *> *)groupTitles {
    if (!_groupTitles) {
        _groupTitles = [NSMutableArray array];
    }
    return _groupTitles;
}

- (NSMutableArray *)searchDataSource {
    if (!_searchDataSource) {
        _searchDataSource = [NSMutableArray array];
    }
    return _searchDataSource;
}

- (UITextField *)searchTextField {
    if (!_searchTextField) {
        _searchTextField  = [[UITextField alloc] initWithFrame:CGRectMake(16, StatusBar_H +4, Screen_W - 62 - 16, 36)];
        _searchTextField.font = GCFont_Regular(14);
        _searchTextField.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"输入家族成员昵称" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
        [_searchTextField roundCornerRadius:18.0 borderWidth:1 borderColor:[UIColor colorWithHexString:@"#DBDBDD"]];
        _searchTextField.delegate = self;
        [_searchTextField addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        
        UIView *vBg = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 31, 20)];
        //iOS14需要一个背景，否则宽度不能设置
        UIImageView *imageV = [[UIImageView alloc] initWithImage:[GCModuleService imageNamed:@"icon_search_gray_18"]];
        imageV.contentMode = UIViewContentModeCenter;
        imageV.frame = CGRectMake(9, 0, 18, 18);
        [vBg addSubview:imageV];
        _searchTextField.leftViewMode = UITextFieldViewModeAlways;
        _searchTextField.leftView = vBg;
        _searchTextField.clearButtonMode = UITextFieldViewModeWhileEditing;
        _searchTextField.module.maxLenght = 10;
    }
    return _searchTextField;
}

@end
