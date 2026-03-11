//
//  GCAudioPlayRoomInfoNameView.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCAudioPlayRoomInfoNameView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <AFModule/AFTextModule.h>
@interface QX9_GCAudioPlayRoomInfoNameView_MY7()<UITextFieldDelegate>
/* 全屏背景按钮 */
@property(nonatomic,strong)UIButton *fullScreenBgBtn;
/* 内容背景 */
@property(nonatomic,strong)UIView *contentBgView;
/* 房间名称tf */
@property(nonatomic,strong)UITextField *roomNameTF;
/* 保存 */
@property(nonatomic,strong)UIButton *saveBtn;
/* 键盘高度 */
@property(nonatomic,assign)CGFloat keyboardH;
@end
@implementation QX9_GCAudioPlayRoomInfoNameView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        // 注册键盘通知
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
        
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    // 全频按钮
    [self addSubview:self.fullScreenBgBtn];
    
    // 文本背景
    [self.fullScreenBgBtn addSubview:self.contentBgView];
    self.contentBgView.frame = CGRectMake(0, Screen_H - 49, Screen_W, 49);
    
    // 房间名
    [self.contentBgView addSubview:self.roomNameTF];
    [self.roomNameTF becomeFirstResponder];
    [self.roomNameTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(22);
        make.height.mas_equalTo(22);
        make.top.offset(13.5);
        make.right.mas_equalTo(-(56 + 8));
    }];
    // 保存按钮
    [self.contentBgView addSubview:self.saveBtn];
    [self.saveBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(44, 30));
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.contentBgView);
    }];
}

#pragma mark - lazy

-(UIButton *)fullScreenBgBtn{
    if (!_fullScreenBgBtn) {
        _fullScreenBgBtn = [[UIButton alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
//        [_fullScreenBgBtn setBackgroundColor:GCColorFromStringA(@"000000", 0.6)];
        [_fullScreenBgBtn addTarget:self action:@selector(fullscreenBgClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _fullScreenBgBtn;
}

-(UIView *)contentBgView{
    if (!_contentBgView) {
        _contentBgView = [UIView new];
        _contentBgView.backgroundColor = [UIColor whiteColor];
    }
    return _contentBgView;
}

/** roomNameTF */
-(UITextField *)roomNameTF{
    if (!_roomNameTF) {
        _roomNameTF = [UITextField new];
        _roomNameTF.attributedPlaceholder = [[NSAttributedString alloc] initWithString:@"请输入房间名" attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text4}];
        _roomNameTF.textColor = GCColor_Text1;
        _roomNameTF.font = GCFont_Regular(14);
        _roomNameTF.delegate = self;
        _roomNameTF.tintColor = GCColor_Text1;
        _roomNameTF.module.maxLenght = 13;
        [_roomNameTF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
    }
    return _roomNameTF;
}

-(UIButton *)saveBtn{
    if (!_saveBtn) {
        _saveBtn = [UIButton new];
        [_saveBtn setTitle:@"保存" forState:UIControlStateNormal];
        [_saveBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_saveBtn setBackgroundColor:GCColorFromStringA(@"F53A67", 1)];
        _saveBtn.titleLabel.font = GCFont_Regular(14);
        GCViewRadius(_saveBtn, 8);
        [_saveBtn addTarget:self action:@selector(saveClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _saveBtn;
}

#pragma mark - action

// 保存
-(void)saveClicked:(UIButton *)button{
    if ([self.delegate respondsToSelector:@selector(roomNameViewActionSaveWithView:roomName:)]) {
        [self.delegate roomNameViewActionSaveWithView:self roomName:self.roomNameTF.text];
    }
    [self closeView];
}

// 按钮是否可点击
-(void)setSaveBtnWithEnable:(BOOL)enable{
    self.saveBtn.enabled = enable;
    if (enable) {
        self.saveBtn.backgroundColor = GCColorFromStringA(@"F53A67", 1);
    }
    else{
        self.saveBtn.backgroundColor = GCColorFromStringA(@"F53A67", 0.3);
    }
}

// 展示页面
-(instancetype)showEditRoomNameWithRooName:(NSString *)roomName withFullBackgroundColor:(UIColor *)color{
    QX9_GCAudioPlayRoomInfoNameView_MY7 *roomView = [[QX9_GCAudioPlayRoomInfoNameView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, Screen_H))];
    UIWindow *window = [GCModuleService getKeyWindow];
    [window addSubview:roomView];
    roomView.roomNameTF.text = roomName;
    [roomView.fullScreenBgBtn setBackgroundColor:color];
    return roomView;
}

// 关闭页面
-(void)closeView{
    if (self) {
        [self removeFromSuperview];
    }
}

// 点击背景
-(void)fullscreenBgClicked:(UIButton *)button{
    if ([self.delegate respondsToSelector:@selector(roomNameViewActionCloseWithView:)]) {
        [self.delegate roomNameViewActionCloseWithView:self];
    }
    [self closeView];
}

#pragma mark -- 代理UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
    return YES;
}

- (void)textFieldDidChange:(UITextField *)textField {
    [self setSaveBtnWithEnable:textField.text.length];
}

#pragma mark - 键盘

- (void)keyboardWillShow:(NSNotification *)noti {
    if (!self.roomNameTF.isFirstResponder) {
        return;
    }
    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    self.keyboardH = keyboardFrame.size.height;
    [self updateFrameWithAnimationDuration:duration isShow:YES];
}

- (void)keyboardWillHide:(NSNotification *)noti {
    if ([self.delegate respondsToSelector:@selector(roomNameViewActionCloseWithView:)]) {
        [self.delegate roomNameViewActionCloseWithView:self];
    }
    [self closeView];
}
#pragma mark - Frame更新
/// 更新Frame
- (void)updateFrameWithAnimationDuration:(NSTimeInterval)duration isShow:(BOOL)isShow{
    [UIView animateWithDuration:duration animations:^{
        if (isShow) {
            self.contentBgView.frame = CGRectMake(0,Screen_H - (self.keyboardH + 49), Screen_W, 49);
        }
    }];
    
}

@end
