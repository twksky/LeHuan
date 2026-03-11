//
//  GCTextViewAlertView.m
//  GCPublic
//
//  Created by xqh on 2022/2/22.
//

#import "QX9_GCTextViewAlertView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIButton+Extension.h"
#import <AFModule/AFTextModule.h>

@interface QX9_GCTextViewAlertView_MY7 ()

@property (nonatomic, strong) UILabel *desLab;
@property (nonatomic, assign) float defaultY;
@end

@implementation QX9_GCTextViewAlertView_MY7

- (instancetype)initWithMsg:(NSString *)msg{
    self = [super init];
    if (self) {
        [self configSubviewsWithMsg:msg];
        // 移除监听统一使用 MWAlerter 监听键盘功能
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
//        [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    }
    return self;
}


- (void)configSubviewsWithMsg:(NSString *)msg {
    CGFloat bgVW = Screen_W - 2*58;
    
    WeakSelf(self);
    CGFloat msgH = ceilf([msg sizeThatFits:CGSizeMake(bgVW - 26*2, 100) font:GCFont_Regular(14) lineBreakMode:NSLineBreakByWordWrapping].height);
    
//    UIView * bgV = [[UIView alloc] initWithFrame:CGRectMake(0, 0, bgVW, 66 + msgH + 192)];
    self.frame = CGRectMake(0, 0, bgVW, 66 + msgH + 192);
    self.backgroundColor = [UIColor whiteColor];
    self.layer.cornerRadius = 16;
    self.clipsToBounds = YES;
//    [self addSubview:bgV];
    
    //按钮
    UIButton * closeBtn = [UIButton new];
    [closeBtn setBackgroundImage:[GCModuleService imageNamed:@"payClose"] forState:UIControlStateNormal];
    [self addSubview:closeBtn];
    [closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.top.offset(15);
        make.width.height.mas_equalTo(20);
    }];
    [closeBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        if (weakself.cancelhandle) weakself.cancelhandle();
        [weakself hide];
    }];
    
    UILabel * titleLab = [UILabel new];
    titleLab.textColor = GCColor_Text1;
    titleLab.font = GCFont_Semibold(22);
    titleLab.textAlignment = NSTextAlignmentCenter;
    titleLab.text = @"提示";
    [self addSubview:titleLab];
    [titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(26);
        make.height.mas_equalTo(25);
        make.left.offset(26);
        make.right.offset(-26);
    }];
    
    self.desLab = [UILabel new];
    self.desLab.numberOfLines = 0;
    self.desLab.textColor = GCColor_Text1;
    self.desLab.font = GCFont_Regular(14);
    self.desLab.text = msg;
    self.desLab.textAlignment = NSTextAlignmentCenter;
    [self addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(66);
        make.left.offset(26);
        make.right.offset(-26);
        make.bottom.offset(-192);
    }];

    UITextView *textV = [UITextView new];
    textV.textColor = GCColor_Text1;
    textV.font = GCFont_Regular(14);
    textV.module.placeholderLb.text = @"退族原因";
    textV.module.placeholderLb.textColor = GCColor_Text4;
    textV.module.maxLenght = 100;
    textV.backgroundColor = GCColorFromString(@"#F3F3F5");
    [textV roundCornerRadius:10 borderWidth:0 borderColor:nil];
    [self addSubview:textV];
    
    [textV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.desLab.mas_bottom).offset(12);
        make.left.offset(26);
        make.right.offset(-26);
        make.height.mas_equalTo(90);
    }];
    
        
    //确定按钮
    UIButton * okBtn = [UIButton new];
    [okBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
    okBtn.layer.cornerRadius = 10;
    okBtn.clipsToBounds = YES;
    [okBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    okBtn.titleLabel.font = GCFont_Regular(16);

    [okBtn setTitle:@"确定" forState:UIControlStateNormal];
    
    __weak typeof(textV) weakTextV = textV;
    [okBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        if (weakself.okHandle) weakself.okHandle(weakTextV.text);
        [weakself hide];
    }];
    [self addSubview:okBtn];
    [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(textV.mas_bottom).offset(20);
        make.left.equalTo(self.mas_centerX).offset(5);
        make.width.mas_equalTo(89);
        make.height.mas_equalTo(44);
    }];
    
    //取消按钮
    UIButton * cancelBtn = [UIButton new];
    [cancelBtn setBackgroundImage:[UIImage imageWithColor:GCColorFromString(@"#F7F7F8")] forState:UIControlStateNormal];
    cancelBtn.layer.cornerRadius = 10;
    cancelBtn.clipsToBounds = YES;
    [cancelBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    cancelBtn.titleLabel.font = GCFont_Regular(16);
    [cancelBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];

    [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
    [cancelBtn handleControlEvent:UIControlEventTouchUpInside withBlock:^{
        if (weakself.cancelhandle) weakself.cancelhandle();
        [weakself hide];
    }];
    [self addSubview:cancelBtn];
    [cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(textV.mas_bottom).offset(20);
        make.right.equalTo(okBtn.mas_left).offset(-10);
        make.width.mas_equalTo(89);
        make.height.mas_equalTo(44);
    }];

}

- (void)hide {
    [[NSNotificationCenter defaultCenter] removeObserver:self];
    [self removeFromSuperview];
}


#pragma mark - 键盘监听
//- (void)keyboardWillShow:(NSNotification *)noti {
//
//    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
////    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
//    if (self.defaultY == 0) self.defaultY = self.y;
//    self.y = keyboardFrame.origin.y - self.height - 10;
//}
//
//- (void)keyboardWillHide:(NSNotification *)noti {
//
////    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
//    self.y = self.defaultY;
//    self.defaultY = 0;
//}


@end
