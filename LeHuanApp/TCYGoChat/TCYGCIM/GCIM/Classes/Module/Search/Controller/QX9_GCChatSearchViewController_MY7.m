//
//  GCChatSearchViewController.m
//  GCIM
//
//  Created by 轻风 on 2022/1/12.
//

#import "QX9_GCChatSearchViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCMessage.h>
#import <GCPublic/GCDataBase.h>
#import <YYCategories/UIGestureRecognizer+YYAdd.h>

#import "QX9_GCChatSearchMoreMessageVC_MY7.h"
#import "QX9_GCChatSearchCommonCell_MY7.h"

static int searchMaxCount = 4;

@interface QX9_GCChatSearchViewController_MY7 ()<UITextFieldDelegate>

@property (nonatomic, strong) UITextField *textF;
@property (nonatomic, strong) UIButton *cancelBtn;

@property (nonatomic, strong) NSMutableArray *dataSource;

@end

@implementation QX9_GCChatSearchViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    self.hidesNavigationBar = YES;

    self.view.backgroundColor = [UIColor whiteColor];
    
    [self configSearchUI];
    
    [self.tableView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.textF.mas_bottom).offset(5);
        make.left.right.bottom.equalTo(self.view);
    }];
    self.tableView.makePageState(MWPageStateEmptyData).image([GCModuleService imageNamed:@"pagestate_emptyGray"]).title(@"无相应搜索结果").titleColor(GCColor_Text4).font(GCFont_Regular(14));
    
    self.tableView.pageState = MWPageStateEmptyData;

    self.tableView.backgroundColor = UIColor.whiteColor;
    self.tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
    self.tableView.keyboardDismissMode = UIScrollViewKeyboardDismissModeOnDrag;
    [self.tableView registerClass:QX9_GCChatSearchCommonCell_MY7.class forCellReuseIdentifier:@"GCChatSearchCommonCell"];

}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];

    if (self.viewType == 0) {
        [self.textF becomeFirstResponder];
        self.tableView.pageState = MWPageStateHidden;
    } else {
        self.textF.text = self.keyword;
        [self loadData];
    }
}


- (void)configSearchUI {
    self.textF = [[UITextField alloc] initWithFrame:CGRectMake(16, StatusBar_H +4, Screen_W - 62 - 16, 36)];
    self.textF.font = GCFont_Regular(14);
    self.textF.delegate = self;
    
    switch (self.viewType) {
        case GCChatSearchViewControllerType_Nomal:
            self.textF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索消息或联系人" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
            break;
        case GCChatSearchViewControllerType_User:
            self.textF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索联系人" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
            break;
        case GCChatSearchViewControllerType_Message:
            self.textF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索消息" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
            break;
        default:
            break;
    }

    [self.textF roundCornerRadius:19.0 borderWidth:1 borderColor:UIColorHex(#DBDBDD)];
    
    UIView *vBg = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 31, 20)];
    //iOS14需要一个背景，否则宽度不能设置
    UIImageView *imageV = [[UIImageView alloc] initWithImage:[GCModuleService imageNamed:@"icon_search_gray_18"]];
    imageV.contentMode = UIViewContentModeCenter;
    imageV.frame = CGRectMake(9, 0, 18, 18);
    [vBg addSubview:imageV];
    self.textF.leftViewMode = UITextFieldViewModeAlways;
    self.textF.leftView = vBg;
    [self.textF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    self.textF.clearButtonMode = UITextFieldViewModeWhileEditing;
    [self.view addSubview:self.textF];
    
    
    self.cancelBtn = [[UIButton alloc] initWithFrame:CGRectMake(CGRectGetMaxX(self.textF.frame) + 10, CGRectGetMinY(self.textF.frame)+7, 52, 22)];
    self.cancelBtn.titleLabel.font = GCFont_Regular(16);
    [self.cancelBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
    [self.cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [self.cancelBtn addTarget:self action:@selector(cancelAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.cancelBtn];
}


- (void)loadData {
    self.dataSource = [NSMutableArray new];
    //需重新转化cell model
    if (self.viewType != GCChatSearchViewControllerType_Message) {
        NSArray *arrayUsers = [GCDatabase getUsersWithNameKeyword:self.keyword].data;
        if (arrayUsers.count) {
            NSMutableArray *sectionArray0 = [NSMutableArray new];
            for (GCUserModel *user in arrayUsers) {
                QX9_GCChatSearchModel_MY7 *model = [QX9_GCChatSearchModel_MY7 new];
                model.type = GCChatSearchTypeFriend;
                model.user = user;
                [sectionArray0 addObject:model];
            }
            [self.dataSource addObject:sectionArray0];
        }
    }
    
    if (self.viewType != GCChatSearchViewControllerType_User) {
        NSArray *messages = [GCDatabase getMessagesWithKeyword:self.keyword].data;
        if (messages.count) {
            NSMutableArray *sectionArray1 = [NSMutableArray new];
            for (GCMessage *msg in messages) {
                QX9_GCChatSearchModel_MY7 *model2 = [QX9_GCChatSearchModel_MY7 new];
                model2.type = GCChatSearchTypeMesage;
                model2.message = msg;
                [sectionArray1 addObject:model2];
            }
            [self.dataSource addObject:sectionArray1];
        }
    }
    

    if (!self.textF.text.length && self.textF.isFirstResponder) {
        self.tableView.pageState = MWPageStateHidden;
    } else {
        self.tableView.pageState = self.dataSource.count ? MWPageStateHidden : MWPageStateEmptyData;
    }
    [self.tableView reloadData];
}

#pragma mark -  textFieldDidChange

- (void)textFieldDidChange:(UITextField *)textField {
    [self.dataSource removeAllObjects];

    self.keyword = textField.text;
    if (!self.keyword.length) {
        if (!self.textF.text.length && self.textF.isFirstResponder) {
            self.tableView.pageState = MWPageStateHidden;
        } else {
            self.tableView.pageState = self.dataSource.count ? MWPageStateHidden : MWPageStateEmptyData;
        }
        [self.tableView reloadData];
    } else {
        [self loadData];
    }
}

- (void)textFieldDidBeginEditing:(UITextField *)textField {
    if (!self.textF.text.length && self.textF.isFirstResponder) {
        self.tableView.pageState = MWPageStateHidden;
    } else {
        self.tableView.pageState = self.dataSource.count ? MWPageStateHidden : MWPageStateEmptyData;
    }
}

- (void)textFieldDidEndEditing:(UITextField *)textField {
    if (!self.textF.text.length && self.textF.isFirstResponder) {
        self.tableView.pageState = MWPageStateHidden;
    } else {
        self.tableView.pageState = self.dataSource.count ? MWPageStateHidden : MWPageStateEmptyData;
    }
}

#pragma mark - tableview delegate

- (NSInteger)numberOfSectionsInTableView:(UITableView *)tableView {
    return self.dataSource.count;
}

- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    NSInteger allCount = [self.dataSource[section] count];
    return  self.viewType > 0 ? allCount : MIN(allCount, searchMaxCount-1);
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.section >= self.dataSource.count) {
        return UITableViewCell.new;
    }
    NSInteger allCount = [self.dataSource[indexPath.section] count];
    if (indexPath.row >= allCount) {
        return UITableViewCell.new;
    }

    QX9_GCChatSearchCommonCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCChatSearchFriendCell"];
    if (!cell) {
        cell = [[QX9_GCChatSearchCommonCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCChatSearchCommonCell"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    cell.keyword = self.keyword;
    
    QX9_GCChatSearchModel_MY7 *searchModel = self.dataSource[indexPath.section][indexPath.row];
    
    [cell updateWithModel:searchModel];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    NSArray *array = self.dataSource[indexPath.section];
    if (!array.count) {
        return;
    }
    QX9_GCChatSearchModel_MY7 *searchModel = array[indexPath.row];
    switch (searchModel.type) {
        case GCChatSearchTypeFriend:
            [self pushUserInfo:searchModel.user.userId];
            break;
        case GCChatSearchTypeMesage: {
            if (searchModel.message.badge > 1) {
                [self pushToMoreMessage:searchModel.user keyword:self.keyword];
            } else {
                [self pushToChatViewControllerWithUser:searchModel.user msg:searchModel.message];
            }
        }
            break;
        default:

            break;
    }

}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    NSArray *array = self.dataSource[section];
    if (!array.count) {
        return nil;
    }
    QX9_GCChatSearchModel_MY7 *searchModel = array[0];
    NSString *titleStr = @"联系人";
    switch (searchModel.type) {
        case GCChatSearchTypeFriend:
            titleStr = @"联系人";
            break;
        case GCChatSearchTypeMesage:
            titleStr = @"聊天记录";
            break;
        default:
            return nil;
            break;
    }
    UIView * header = [[[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 53)] makeBackgroundColor:UIColor.whiteColor];
    UILabel * title = [[[[[UILabel alloc]initWithFrame:CGRectMake(16, 15, Screen_W-32, 18)] makeFont:GCFont_Regular(14)] makeText:titleStr] makeTextColor:GCColor_Text4];
    UIView *line = [[[UIView alloc] initWithFrame:CGRectMake(16, 42, Screen_W, 0.5)] makeBackgroundColor:[UIColor colorWithHexString:@"#0C101B" alpha:0.05]];
    [header addSubview:line];
    [header addSubview:title];
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    NSArray *array = self.dataSource[section];
    if (!array.count) {
        return 0;
    }
    QX9_GCChatSearchModel_MY7 *searchModel = array[0];

    if (searchModel.type == GCChatSearchTypeFriend || searchModel.type == GCChatSearchTypeMesage) {
        return 53;
    }
    return 0;
}

- (UIView *)tableView:(UITableView *)tableView viewForFooterInSection:(NSInteger)section {
    
    NSArray *array = self.dataSource[section];
    if (self.viewType > 0 || array.count < searchMaxCount) {
        return nil;
    }
    QX9_GCChatSearchModel_MY7 *model = array[0];
    NSString *titleStr = model.type == GCChatSearchTypeFriend ? @"更多联系人": @"查看更多聊天记录";
    UIView * footer = [[[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 36)] makeBackgroundColor:UIColor.whiteColor];
   
    WeakSelf(self);
    UIGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithActionBlock:^(id  _Nonnull sender) {
        
        [weakself pushToMoreRecordList:model.type == GCChatSearchTypeFriend ? GCChatSearchViewControllerType_User : GCChatSearchViewControllerType_Message];
    }];
    [footer addGestureRecognizer:tap];
    
    UIImageView *imageV = [[UIImageView alloc] initWithImage:[GCModuleService imageNamed:@"icon_search_gray_18"]];
    imageV.contentMode = UIViewContentModeCenter;
    imageV.frame = CGRectMake(16, 9, 18, 18);
    UILabel * title = [[[[[UILabel alloc]initWithFrame:CGRectMake(36, 8, Screen_W-36-38, 20)] makeFont:GCFont_Regular(14)] makeText:titleStr] makeTextColor:GCColor_Text4];
    UIImageView *nextImgV = [[UIImageView alloc] initWithImage:[GCModuleService imageNamed:@"icon_arrow_right_gray"]];
    nextImgV.frame = CGRectMake(Screen_W - 16 -22 , 7, 22, 22);
    [footer addSubview:imageV];
    [footer addSubview:title];
    [footer addSubview:nextImgV];
    return footer;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    NSArray *array = self.dataSource[section];
    if (self.viewType > 0 || array.count < searchMaxCount) {
        return 0;
    }
    QX9_GCChatSearchModel_MY7 *model = array[0];
    if (model.type == GCChatSearchTypeFriend || model.type == GCChatSearchTypeMesage) {
        return 36;
    }
    return 0;
}

#pragma mark -

- (void)cancelAction:(UIButton *)sender {
    if (self.viewType == GCChatSearchViewControllerType_Nomal) {
        [self.navigationController popToRootViewControllerAnimated:YES];
    } else {
        [self.navigationController popViewControllerAnimated:YES];
    }
}

- (void)pushToMoreRecordList:(GCChatSearchViewControllerType)type {
    QX9_GCChatSearchViewController_MY7 *vc = [QX9_GCChatSearchViewController_MY7 new];
    vc.viewType = type;
    vc.keyword = self.keyword;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)pushUserInfo:(int64_t)userId {
    UIViewController *userVc = [GCMineModuleService getUserInfoViewController:userId withFromType:GCUserDetailFromTypeNone];
    [self.navigationController pushViewController:userVc animated:YES];
}

- (void)pushToMoreMessage:(GCUserModel *)user keyword:(NSString *)keyword {
    QX9_GCChatSearchMoreMessageVC_MY7 *vc = QX9_GCChatSearchMoreMessageVC_MY7.new;
    vc.keyword = keyword;
    vc.user = user;
    [self.navigationController pushViewController:vc animated:YES];
}

- (void)pushToChatViewControllerWithUser:(GCUserModel *)user msg:(GCMessage *)msg {
    UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithIndexMsg:msg ConversationId:user.userId type:GCConversationTypeChat];
    [self.navigationController pushViewController:chatVc animated:YES];
}

/*
#pragma mark - Navigation

// In a storyboard-based application, you will often want to do a little preparation before navigation
- (void)prepareForSegue:(UIStoryboardSegue *)segue sender:(id)sender {
    // Get the new view controller using [segue destinationViewController].
    // Pass the selected object to the new view controller.
}
*/

@end
