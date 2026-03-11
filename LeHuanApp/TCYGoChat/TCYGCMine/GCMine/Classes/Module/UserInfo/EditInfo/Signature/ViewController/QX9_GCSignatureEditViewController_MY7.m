//
//  GCSignatureEditViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/24.
//

#import "QX9_GCSignatureEditViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "TCYGCMineEditInfoTextView.h"
#import "QX9_GCEditInfoUpdateLocalUserInfoTool_MY7.h"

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
    [self initNavigationItemWithTitle:@"个性签名" backgroundColor:[UIColor whiteColor] showLine:NO];
    // 保存按钮
    UIButton *btn = [UIButton buttonWithType:UIButtonTypeSystem];
    [btn setTitle:@"保存" forState:UIControlStateNormal];
    [btn setTitleColor:GCColor_Main forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Regular(16);
    [btn addTarget:self action:@selector(rightClicked) forControlEvents:UIControlEventTouchUpInside];
    UIBarButtonItem *rightItem = [[UIBarButtonItem alloc]initWithCustomView:btn];
    self.rightBtn = btn;
    self.navigationItem.rightBarButtonItem = rightItem;

    // 输入框
    [self.editView beginEdit];
}


#pragma mark - lazy
// 文本view
-(GCMineEditInfoTextView *)editView{
    if (!_editView) {
        GCUserModel *userModel = MWCache.user;
        _editView = [[GCMineEditInfoTextView alloc] initWithFrame:CGRectZero text:userModel.signature placeholdString:@"请输入个性签名" maxTextLength:36];
        [self.view addSubview:_editView];
        [_editView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(NaviBar_H + 10);
            make.left.right.equalTo(self.view);
            make.height.mas_equalTo(190);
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
        MWToast.showMsg(@"请输入个性签名");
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
    [[[self.api makeHudOption:MWProgressHudOptionAll] makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            StrongSelf(self);
            MWToast.showMsg(@"设置成功");
            // 1、更新本地用户数据
            [QX9_GCEditInfoUpdateLocalUserInfoTool_MY7 updateLocalUserInfoWithType:GCUpdateUserInfoType_Signature content:sign];
            [self.navigationController popViewControllerAnimated:YES];
        }
        self.rightBtn.enabled = YES;
    }]setUpdateUserInfoWithType:GCUpdateUserInfoType_Signature content:sign];
}

@end
