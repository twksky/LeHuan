//
//  GCChatSettingViewController.m
//  GCIM
//
//  Created by 桓征 on 2022/1/12.
//

#import "QX9_GCChatSettingViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCDataBase.h>
#import <GCPublic/GCFamilyDetailModel.h>
#import <YYCategories/YYCategoriesMacro.h>

#import "QX9_GCChatSettingCellItem_MY7.h"
#import "QX9_GCChatSettingCell_MY7.h"
#import "QX9_GCChatSettingSwitchCell_MY7.h"
#import "QX9_GCChatSettingUserInfoCell_MY7.h"
#import "QX9_GCChatSettingTableFooter_MY7.h"
#import "QX9_GCChatSettingViewModel_MY7.h"
#import "TCYGCApi+IM.h"
#import "TCYGCOnlineVisibaleItem.h"

@interface QX9_GCChatSettingViewController_MY7 ()

@property (nonatomic, strong) QX9_GCChatSettingViewModel_MY7 *viewModel;

@property (nonatomic, strong) QX9_GCChatSettingTableFooter_MY7 *tableFooter;

@end

@implementation QX9_GCChatSettingViewController_MY7

/// 传入id
/// @param familyId id
- (instancetype)initWithFamilyId:(int64_t)familyId {
    if (self = [super init]) {
        self.viewModel.chatVm = [GCChatViewModel modelWithConversation:[GCConversation conversationWithId:familyId type:GCConversationTypeGroupChat]];
    }
    return self;
}

- (instancetype)initWithChatViewModel:(GCChatViewModel *)chatVm {
    if (self = [super init]) {
        self.viewModel.chatVm = chatVm;
    }
    return self;
}


- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;
    [self setNavi];
    [self setupViews];
    [self binding];
    
    [self requestOnlineVisibility];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    [self requestData];
}


- (void)setNavi {
    
    [self initNavigationItemWithTitle:@"" backgroundColor:[UIColor whiteColor] showLine:NO];
    UILabel *title = [UILabel new];
    title.font = GCFont_Semibold(16);
    title.textColor = GCColor_Text1;
    title.text = @"聊天设置";
    if (self.viewModel.chatVm.conversation.type == GCConversationTypeGroupChat) {
        title.text = @"管理家族";
    }
    [self.navigationView addSubview:title];
    
    [title mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(StatusBar_H/2);
        make.centerX.offset(0);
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
/// 初始化view相关
- (void)setupViews {

//    self.tableView.allowsSelection = NO;
    [self.tableView registerClass:QX9_GCChatSettingCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingCell_MY7.class)];
    [self.tableView registerClass:QX9_GCChatSettingSwitchCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingSwitchCell_MY7.class)];
    [self.tableView registerClass:QX9_GCChatSettingUserInfoCell_MY7.class forCellReuseIdentifier:NSStringFromClass(QX9_GCChatSettingUserInfoCell_MY7.class)];

    self.tableView.contentInset = UIEdgeInsetsMake(0, 0, SafeArea_H, 0);

    if (self.viewModel.chatVm.conversation.type == GCConversationTypeChat) {
        self.tableFooter = [[QX9_GCChatSettingTableFooter_MY7 alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 130)];
        self.tableView.tableFooterView = self.tableFooter;
        [self reloadFooter];
    } else {
        self.tableView.backgroundColor = GCColor_Background;
    }

    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(NaviBar_H);
        make.left.right.bottom.mas_equalTo(0);
    }];
}

- (void)reloadFooter {
    __weak typeof(self) weakSelf = self;

    GCChatSettingTableFooterType type = GCChatSettingTableFooterTypePayAttention;
    if (self.viewModel.chatVm.conversation.user.isAttention) {
        type = GCChatSettingTableFooterTypeCancelAttention;
    }
    [self.tableFooter reloadWithType:type clickHandler:^{

        if (weakSelf.viewModel.chatVm.conversation.user.isAttention) {
            [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    weakSelf.viewModel.chatVm.conversation.user.isAttention = NO;
                    MWToast.showMsg(@"取消关注成功");
                    [weakSelf reloadFooter];
                } else {
                    MWToast.showMsg(response.msg);
                }
            }] cancelAttentionUserWithUserId:weakSelf.viewModel.chatVm.conversation.conversationId];
        } else {
            [[weakSelf.api makeCompletionHandler:^(MWResponseModel *response) {
                if (response.isSuccess) {
                    weakSelf.viewModel.chatVm.conversation.user.isAttention = YES;
                    MWToast.showMsg(@"关注成功");
                    [weakSelf reloadFooter];
                } else {
                    MWToast.showMsg(response.msg);
                }
            }]  payAttentionUserWithUserId:weakSelf.viewModel.chatVm.conversation.conversationId];
        }
    }];

}

- (void)binding {
    self.viewModel.navigationController = self.navigationController;//懒
    WeakSelf(self);
    ///监听是否需要刷新列表
    [self.KVOController observe:self.viewModel
                        keyPath:@"isNeedRefreshUI"
                        options:(NSKeyValueObservingOptionNew)
                          block:^(id  _Nullable observer, id  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        if ([change[NSKeyValueChangeNewKey] boolValue]) {
            [weakself.tableView reloadData];
        }
    }];
}

- (void)backAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}

#pragma mark - 请求数据
- (void)requestData {
    
    [self.viewModel getData];
    
}

#pragma mark - UITableViewDataSource

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.viewModel.chatVm.conversation.type == GCConversationTypeGroupChat ? self.viewModel.familyDataSource.count : 1;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    if (self.viewModel.chatVm.conversation.type == GCConversationTypeGroupChat) {
        return [self.viewModel.familyDataSource[section] count];
    }
    return  self.viewModel.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
   
    UITableViewCell<QX9_GCChatSettingCellInterface_MY7> *cell = nil;
    QX9_GCChatSettingCellItem_MY7 *item;

    if (self.viewModel.chatVm.conversation.type == GCConversationTypeGroupChat) {
        if (indexPath.section >= self.viewModel.familyDataSource.count) {
            return UITableViewCell.new;
        }
        if (indexPath.row >= [self.viewModel.familyDataSource[indexPath.section] count]) {
            return UITableViewCell.new;
        }
        item = self.viewModel.familyDataSource[indexPath.section][indexPath.row];
    } else {
        if (indexPath.row >= self.viewModel.dataSource.count) {
            return UITableViewCell.new;
        }
       item = [self.viewModel.dataSource objectAtIndex:indexPath.row];
    }
    if (!item) {
        return UITableViewCell.new;
    }
    
    if ([item isMemberOfClass:QX9_GCChatSettingCellItem_MY7.class]) {
        cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingCell_MY7.class) forIndexPath:indexPath];
    } else if ([item isMemberOfClass:GCChatSettingSwitchCellItem.class]) {
        cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingSwitchCell_MY7.class) forIndexPath:indexPath];
    } else if ([item isMemberOfClass:GCChatSettingUserInfoCellItem.class]) {
        cell = [tableView dequeueReusableCellWithIdentifier:NSStringFromClass(QX9_GCChatSettingUserInfoCell_MY7.class) forIndexPath:indexPath];
    } else {
        return UITableViewCell.new;
    }
    [cell reloadCellWithItem:item];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (self.viewModel.chatVm.conversation.type == GCConversationTypeGroupChat) {
        return 54;
    }
    if (indexPath.row == 0) {
        return 80;
    }
    return 54;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (section == 0 || self.viewModel.chatVm.conversation.type == GCConversationTypeGroupChat) {
        return 10.0;
    }
    return 0.0;
}

#pragma mark - Getter
- (QX9_GCChatSettingViewModel_MY7 *)viewModel {
    if (!_viewModel) {
        _viewModel = [QX9_GCChatSettingViewModel_MY7 new];
    }
    return _viewModel;
}


- (void)requestOnlineVisibility
{
    if(MWCache.user.isMale) return;
    
    WeakSelf(self);
    [[[self.api makeDataClass:GCOnlineVisibaleItem.class] makeCompletionHandler:^(MWResponseModel *response) {
        if(!response.isSuccess){
            return;
        }
        GCOnlineVisibaleItem *item = (GCOnlineVisibaleItem *)response.data;
        
        [weakself.viewModel updateOffLineItemStatus:item.invisibility];
        [weakself.tableView reloadData];
            
    }]queryOnlineInvisibilityWithTargetId:self.viewModel.chatVm.conversation.conversationId];
    
}



@end
