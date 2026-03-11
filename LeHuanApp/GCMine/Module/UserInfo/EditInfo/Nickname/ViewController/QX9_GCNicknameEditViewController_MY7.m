//
//  GCNicknameEditViewController.m
//  AFBrowser
//
//  Created by pst on 2022/1/29.
//

#import "QX9_GCNicknameEditViewController_MY7.h"
#import "GCPublic.h"

#import "GCMineEditInfoTextFieldView.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import "UIView+Gradient.h"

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
    [self fmakeTfunc:@"昵称"];
    [self setNavBtn];
    [self editView];
}
#pragma mark - lazy
// 导航栏按钮
-(void)setNavBtn{
    /*
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"保存" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Main forState:UIControlStateNormal];
    btn.titleLabel.font = Fnt(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;*/
    
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
       [btn setTitle:@"立即保存" forState:UIControlStateNormal];
       [btn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
       btn.titleLabel.font = Fnt(16);
       [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
       
       [self.view addSubview:btn];
       
       [btn mas_makeConstraints:^(MASConstraintMaker *make) {
           make.bottom.offset(-SafeArea_H-50);
           make.left.offset(30);
           make.right.offset(-30);
           make.height.equalTo(@(54));
       }];
       GCViewRadius(btn, 27);
       UIColor *color1 = Color(@"#FF4868");
       UIColor *color2 = Color(@"#FE53B0");
       [btn setupGradientViewUpDownWithColors:@[KMainColor,KMainColor]];
}
// 文本输入
- (GCMineEditInfoTextFieldView *)editView {
    if (!_editView) {
        TAUserModel *userModel = MWCache.user;
        _editView = [[GCMineEditInfoTextFieldView alloc] initWithFrame:CGRectZero text:userModel.nickname placeholdString:@"请输入昵称" maxTextLength:10];
        _editView.delegate = self;
        [self.view addSubview:_editView];
        CGFloat offsetX = 10;
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.height.mas_equalTo(84);
        }];
       
        GCViewRadius(_editView.getTextBgView, 6);
    }
    return _editView;
}
#pragma mark - action
// 保存
-(void)rightClicked{
    [self.view endEditing:YES];
    NSString *text = [self.editView getInputString];
    if (!text.length) {
        [Global_lh_Current_VC.view showmsg:(@"请输入昵称")];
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
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            // 1、更新本地用户数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:GCUpdateUserInfoType_Nickname content:nickname];
            [self.navigationController popViewControllerAnimated:YES];
        }
    }]setUpdateUserInfoWithType:GCUpdateUserInfoType_Nickname content:nickname];
}


@end
