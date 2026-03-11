//
//  GCNicknameEditViewController.m
//  AFBrowser
//
//  Created by pst on 2022/1/29.
//

#import "QX9_GCNicknameEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "TCYGCMineEditInfoTextFieldView.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"

@interface QX9_GCNicknameEditViewController_MY7 ()<GCMineEditInfoTextFieldViewDelegate>
/** 保存按钮 */
@property (nonatomic, strong) UIButton *rightBtn;
/** 文本输入 */
@property (nonatomic, strong) GCMineEditInfoTextFieldView *editView;
@end

@implementation QX9_GCNicknameEditViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubview];
}
#pragma mark - UI

-(void)configSubview{
    self.view.backgroundColor = GCColor_Background;
    [self initNavigationItemWithTitle:@"昵称" backgroundColor:[UIColor whiteColor] showLine:NO];
    [self setNavBtn];
    [self editView];
}
#pragma mark - lazy
// 导航栏按钮
-(void)setNavBtn{
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"保存" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Main forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Regular(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;
}
// 文本输入
- (GCMineEditInfoTextFieldView *)editView {
    if (!_editView) {
        GCUserModel *userModel = MWCache.user;
        _editView = [[GCMineEditInfoTextFieldView alloc] initWithFrame:CGRectZero text:userModel.nickname placeholdString:@"请输入昵称" maxTextLength:10];
        _editView.delegate = self;
        [self.view addSubview:_editView];
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.right.equalTo(self.view);
            make.height.mas_equalTo(84);
        }];
    }
    return _editView;
}
#pragma mark - action
// 保存
-(void)rightClicked{
    [self.view endEditing:YES];
    NSString *text = [self.editView getInputString];
    if (!text.length) {
        MWToast.showMsg(@"请输入昵称");
        return;
    }
    // 请求更新昵称接口
    [self requestUpdateUserInfoWithNickname:text];
}
#pragma mark -- GCMineEditInfoTextFieldViewDelegate
-(void)mineEdit_textFieldDidChangeWithText:(NSString *)text view:(UIView *)view{
    
}
#pragma mark -- 接口
// 请求更新昵称
-(void)requestUpdateUserInfoWithNickname:(NSString *)nickname{
    WeakSelf(self);
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            // 1、更新本地用户数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:GCUpdateUserInfoType_Nickname content:nickname];
            [self.navigationController popViewControllerAnimated:YES];
        }
    }]setUpdateUserInfoWithType:GCUpdateUserInfoType_Nickname content:nickname];
}


@end
