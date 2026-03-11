//
//  GCModifyPwdViewController.m
//  GCMine
//
//  Created by Yufei on 2022/1/20.
//

#import "QX9_GCModifyPwdViewController_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <YYText/YYText.h>
#import "QX9_GCModifyPwdItemView_MY7.h"
#import <GCPublic/GCDataSource.h>

@interface QX9_GCModifyPwdViewController_MY7 ()

@property (nonatomic, strong) QX9_GCModifyPwdItemView_MY7 * oldPwdTf; //旧密码
@property (nonatomic, strong) QX9_GCModifyPwdItemView_MY7 * newPwdTf; //新密码
@property (nonatomic, strong) QX9_GCModifyPwdItemView_MY7 * verNewPwdTf; //确认新密码

@property (nonatomic, strong) UIButton * verBtn;  //提交按钮


/// 文本编辑内容改变，用于处理 发送是否可点击
@property (nonatomic, copy) void(^textFieldChangeBlk)(void);
        

@end

@implementation QX9_GCModifyPwdViewController_MY7

#pragma mark- cycle life
- (void)viewDidLoad {
    [super viewDidLoad];
    
    //监听tf内容变化
//    [self textFieldChangeEvent];
    [self setupView];
}

- (void)viewWillAppear:(BOOL)animated {
    [super viewWillAppear:animated];
}

- (void)didReceiveMemoryWarning {
    [super didReceiveMemoryWarning];
    // Dispose of any resources that can be recreated.
}
#pragma mark- initUI
// ui布局初始化
- (void)setupView {
    
    self.title = @"修改密码";
    [self.view addSubview:self.oldPwdTf];
    [self.oldPwdTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(NaviBar_H);
        make.left.right.offset(0);
    }];
    
    [self.view addSubview:self.newPwdTf];
    [self.newPwdTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.oldPwdTf.mas_bottom);
        make.left.right.offset(0);
    }];
    
    [self.view addSubview:self.verNewPwdTf];
    [self.verNewPwdTf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.newPwdTf.mas_bottom);
        make.left.right.offset(0);
    }];
    
    [self.view addSubview:self.verBtn];
    [self.verBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.top.equalTo(self.verNewPwdTf.mas_bottom).offset(40);
        make.height.mas_equalTo(50);;
    }];

}


#pragma mark- Event
//- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
//    [self.view endEditing:YES];
//}

//输入内容改变时调用
- (void)textFieldChangeEvent {
    __weak typeof(self) weakSelf = self;
    [self setTextFieldChangeBlk:^{
         
        if (!weakSelf.oldPwdTf.text.length) {
            weakSelf.verBtn.enabled = NO;
            return;
        }
        if (!weakSelf.newPwdTf.text.length) {
            weakSelf.verBtn.enabled = NO;
            return;
        }
        if (!weakSelf.verNewPwdTf.text.length) {
            weakSelf.verBtn.enabled = NO;
            return;
        }
        weakSelf.verBtn.enabled = YES;
    }];
}

/// 提交
- (void)submitAction {
    if (!self.oldPwdTf.text.length) {
        MWToast.showMsg(@"请输入旧密码");
        return;
    }
    
    if (!self.newPwdTf.text.length) {
        MWToast.showMsg(@"请输入新密码");
        return;
    }
    if (!self.verNewPwdTf.text.length) {
        MWToast.showMsg(@"请输入确认新密码");
        return;
    }
    if (![self.newPwdTf.text isEqualToString:self.verNewPwdTf.text]) {
        MWToast.showMsg(@"两次输入密码不一致，请重新输入");
        return;
    }
    
    if (!self.newPwdTf.text.length) {
        MWToast.showMsg(@"请输入新密码");
        return;
    }
    if (self.oldPwdTf.text.length < 6 || self.newPwdTf.text.length < 6 || self.verNewPwdTf.text.length < 6) {
        MWToast.showMsg(@"请输入6-12位密码");
        return;
    }
    
    
    __weak typeof(self) weakSelf = self;
    [[self.api makeCompletionHandler:^(MWResponseModel *response) {
        if (response.isSuccess) {
            MWToast.showMsg(@"修改密码成功");
            [weakSelf.navigationController popViewControllerAnimated:YES];
        } else {
            MWToast.showMsg(response.msg);
        }
    }] resetPwdWithType:GCSetPasswordType_Update oldPwd:self.oldPwdTf.text newPwd:self.newPwdTf.text phone:MWCache.user.phone code:nil];
    
}

#pragma mark- Getting

- (QX9_GCModifyPwdItemView_MY7 *)oldPwdTf {
   if (!_oldPwdTf) {
       _oldPwdTf = [[QX9_GCModifyPwdItemView_MY7 alloc] initWithTitle:@"旧密码" placeHolder:@"请区分大小写"];
       _oldPwdTf.textChangeBlk = self.textFieldChangeBlk;
   }
   return _oldPwdTf;
}
       

- (QX9_GCModifyPwdItemView_MY7 *)newPwdTf {
   if (!_newPwdTf) {
       _newPwdTf = [[QX9_GCModifyPwdItemView_MY7 alloc] initWithTitle:@"新密码" placeHolder:@"6-12位数字或字母"];
       _newPwdTf.textChangeBlk = self.textFieldChangeBlk;
   }
   return _newPwdTf;
}
       

- (QX9_GCModifyPwdItemView_MY7 *)verNewPwdTf {
   if (!_verNewPwdTf) {
       _verNewPwdTf = [[QX9_GCModifyPwdItemView_MY7 alloc] initWithTitle:@"确认新密码" placeHolder:@"再次填写确认"];
       _verNewPwdTf.textChangeBlk = self.textFieldChangeBlk;
   }
   return _verNewPwdTf;
}

- (UIButton *)verBtn {
    if (!_verBtn) {
        _verBtn = [UIButton new];
        [_verBtn addTarget:self action:@selector(submitAction)  forControlEvents:UIControlEventTouchUpInside];
        [_verBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        [_verBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red_Disable] forState:UIControlStateDisabled];
        _verBtn.titleLabel.font = GCFont_Medium(16);
        [_verBtn setTitle:@"提交" forState:UIControlStateNormal];
        _verBtn.layer.cornerRadius = 10;
        _verBtn.clipsToBounds = YES;
        _verBtn.enabled = YES;
    }
    return _verBtn;
}

@end
