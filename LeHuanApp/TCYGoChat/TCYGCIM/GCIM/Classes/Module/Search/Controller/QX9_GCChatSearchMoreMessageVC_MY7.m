//
//  GCChatSearchMoreMessageVC.m
//  GCIM
//
//  Created by xqh on 2022/2/16.
//

#import "QX9_GCChatSearchMoreMessageVC_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataBase.h>


#import "QX9_GCChatSearchMoreMsgCell_MY7.h"

@interface QX9_GCChatSearchMoreMessageVC_MY7 ()<UITextFieldDelegate>

@property (nonatomic, strong) UITextField *textF;
@property (nonatomic, strong) UIButton *cancelBtn;

@property (nonatomic, strong) NSMutableArray *dataSource;
@end

@implementation QX9_GCChatSearchMoreMessageVC_MY7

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
    [self.tableView registerClass:QX9_GCChatSearchMoreMsgCell_MY7.class forCellReuseIdentifier:@"GCChatSearchMoreMsgCell"];

}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
    self.textF.text = self.keyword;
    
    [self loadData];
}

- (void)configSearchUI {
    self.textF  = [[UITextField alloc] initWithFrame:CGRectMake(16, StatusBar_H +4, Screen_W - 62 - 16, 36)];
    self.textF.font = GCFont_Regular(14);
    self.textF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"搜索消息" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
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
    self.textF.delegate = self;
    [self.view addSubview:self.textF];
    
    
    self.cancelBtn = [[UIButton alloc] initWithFrame:CGRectMake(CGRectGetMaxX(self.textF.frame) + 10, CGRectGetMinY(self.textF.frame)+7, 52, 22)];
    self.cancelBtn.titleLabel.font = GCFont_Regular(16);
    [self.cancelBtn setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
    [self.cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [self.cancelBtn addTarget:self action:@selector(cancelAction:) forControlEvents:UIControlEventTouchUpInside];
    [self.view addSubview:self.cancelBtn];
}

#pragma mark - data


- (void)loadData {
    self.dataSource = [NSMutableArray new];

    WeakSelf(self);
    [GCDatabase getMessagesWithKeyword:self.keyword conversationId:self.user.userId conversationType:GCConversationTypeChat completion:^(MWResponseModel *response) {
        
        weakself.dataSource = response.data;
        if (!weakself.textF.text.length && weakself.textF.isFirstResponder) {
            weakself.tableView.pageState = MWPageStateHidden;
        } else {
            weakself.tableView.pageState = weakself.dataSource.count ? MWPageStateHidden : MWPageStateEmptyData;
        }
        [weakself.tableView reloadData];
    }];
}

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


- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return  self.dataSource.count;
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    if (indexPath.row >= self.dataSource.count) {
        return UITableViewCell.new;
    }

    QX9_GCChatSearchMoreMsgCell_MY7 *cell = [tableView dequeueReusableCellWithIdentifier:@"GCChatSearchFriendCell"];
    if (!cell) {
        cell = [[QX9_GCChatSearchMoreMsgCell_MY7 alloc] initWithStyle:UITableViewCellStyleDefault reuseIdentifier:@"GCChatSearchMoreMsgCell"];
    }
    cell.selectionStyle = UITableViewCellSelectionStyleNone;

    cell.keyword = self.keyword;
    cell.user = self.user;
    
    [cell updateWithMessageModel:self.dataSource[indexPath.row]];
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if (!self.dataSource.count) {
        return;
    }
    GCMessage *msg = self.dataSource[indexPath.row];
    UIViewController *chatVc = [GCIMModuleService getChatViewControllerWithIndexMsg:msg ConversationId:self.user.userId type:GCConversationTypeChat];
    [self.navigationController pushViewController:chatVc animated:YES];

}


- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return 68;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    if (!self.dataSource.count) {
        return nil;
    }

    UIView * header = [[[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, 53)] makeBackgroundColor:UIColor.whiteColor];
    UILabel * title = [[[[[UILabel alloc]initWithFrame:CGRectMake(64, 25, Screen_W-32, 18)] makeFont:GCFont_Regular(14)] makeText:[NSString stringWithFormat:@"与%@的聊天记录",self.user.disPlayName]] makeTextColor:GCColor_Text4];
    UIView *line = [[[UIView alloc] initWithFrame:CGRectMake(16, 67, Screen_W, 0.5)] makeBackgroundColor:[UIColor colorWithHexString:@"#0C101B" alpha:0.05]];
    UIImageView *imgV = [[UIImageView alloc] initWithFrame:CGRectMake(16, 16, 36, 36)];
    [imgV sd_setImageWithURL:[NSURL URLWithString:[self.user.avatar gc_imageUrlWithQuality:20]]];
    imgV.contentMode = UIViewContentModeScaleAspectFill;
    imgV.layer.masksToBounds = YES;
    imgV.clipsToBounds = YES;
    imgV.layer.cornerRadius = 8;
    [header addSubview:imgV];
    
    [header addSubview:line];
    [header addSubview:title];
    return header;
}

- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    if (!self.dataSource.count) {
        return 0;
    }

    return 68;
}


#pragma mark -

- (void)cancelAction:(UIButton *)sender {
    [self.navigationController popViewControllerAnimated:YES];
}


@end
