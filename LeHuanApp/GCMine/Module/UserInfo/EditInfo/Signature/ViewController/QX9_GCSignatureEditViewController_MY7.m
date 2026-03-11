//
//  GCSignatureEditViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/24.
//

#import "QX9_GCSignatureEditViewController_MY7.h"
#import "GCPublic.h"

#import "GCMineEditInfoTextView.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"
#import "UIView+Gradient.h"

@interface QX9_GCSignatureEditViewController_MY7 ()
/** 保存按钮 */
@property (nonatomic, strong) UIButton *rightBtn;
/** 文本view */
@property (nonatomic, strong) GCMineEditInfoTextView *editView;
@end

@implementation QX9_GCSignatureEditViewController_MY7

#pragma mark - 生命周期
- (void)viewDidLoad {
    [super viewDidLoad];
    [self configSubview];
}


#pragma mark - UI
-(void)configSubview{
    self.view.backgroundColor = GCColor_Background;
    // 导航栏
    [self fmakeTfunc:@"个性签名"];
    // 保存按钮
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
    
   // UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
   // self.rightBtn = btn;
   // self.navigationItem.rightBarButtonItem = rightItem;

    // 输入框
    [self.editView beginEdit];
}


#pragma mark - lazy
// 文本view
-(GCMineEditInfoTextView *)editView{
    if (!_editView) {
        TAUserModel *userModel = MWCache.user;
        _editView = [[GCMineEditInfoTextView alloc] initWithFrame:CGRectZero text:userModel.signature placeholdString:@"请输入个性签名" maxTextLength:36];
        [self.view addSubview:_editView];
        CGFloat offsetX = 10;
        
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.offset(offsetX);
            make.right.offset(-offsetX);
            make.height.mas_equalTo(100);
        }];
        
        _editView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_editView, 10);
    }
    return _editView;
}


#pragma mark - action
// 保存
-(void)rightClicked{
    [self.view endEditing:YES];
    NSString *text = [self.editView getInputString];
    if (!text.length) {
        [Global_lh_Current_VC.view showmsg:(@"请输入个性签名")];
        return;
    }
    // 请求更新个性签名
    [self requestUpdateUserInfoWithSign:text];
}


#pragma mark -- 接口
// 请求更新个性签名
-(void)requestUpdateUserInfoWithSign:(NSString *)sign{
    self.rightBtn.enabled = NO;
    WeakSelf(self);
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            [Global_lh_Current_VC.view showmsg:(@"设置成功")];
            // 1、更新本地用户数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:GCUpdateUserInfoType_Signature content:sign];
            [self.navigationController popViewControllerAnimated:YES];
        }
        self.rightBtn.enabled = YES;
    }]setUpdateUserInfoWithType:GCUpdateUserInfoType_Signature content:sign];
}

@end
