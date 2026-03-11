//
//  GCModifyPwdItemView.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/21.
//

#import "QX9_GCModifyPwdItemView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCModifyPwdItemView_MY7 ()<UITextFieldDelegate>

/// 标题
@property (nonatomic, strong) UILabel * titleLab;


/// 输入
@property (nonatomic, strong) UITextField * tf;

/// 明文密文显示按钮
@property (nonatomic, strong) UIButton * hideShowBtn;

@end

@implementation QX9_GCModifyPwdItemView_MY7

- (instancetype)initWithTitle:(NSString *)title placeHolder:(NSString *)placeHolder {
    if (self = [super init]) {
        self.titleLab.text = title;

        NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:placeHolder];
        [attStr addAttributes:@{NSFontAttributeName:GCFont_Regular(14),NSForegroundColorAttributeName:GCColor_Text4} range:NSMakeRange(0, attStr.length)];
        
        self.tf.attributedPlaceholder = attStr;

    }
    return self;
}


/// 获取输入内容
- (NSString *)text {
    return _tf.text;
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    //view add
    [self addSubview:self.hideShowBtn];
    [self.hideShowBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-15);
        make.width.height.mas_equalTo(22);
        make.centerY.offset(0);
    }];
    
    [self addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.width.mas_equalTo(85);
        make.centerY.offset(0);
    }];
    
    
    [self addSubview:self.tf];
    [self.tf mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.left.equalTo(self.titleLab.mas_right).offset(10);
        make.right.equalTo(self.hideShowBtn.mas_left).offset(-15);
        make.height.mas_equalTo(54);
        make.bottom.offset(0);
    }];
    
    UIView * bottomLine = [[UIView alloc] init];
    bottomLine.backgroundColor = GCColor_Line;
    [self addSubview:bottomLine];
    [bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.right.offset(-16);
        make.height.mas_equalTo(0.5);
        make.bottom.offset(-0.5);
    }];
    
    [[NSNotificationCenter defaultCenter] addObserver:self selector:@selector(textFieldDidChanged:) name:@"UITextFieldTextDidChangeNotification" object:self.tf];

}

#pragma mark- TextFieldDelegate
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string
{

 if ([[textField.textInputMode primaryLanguage] isEqualToString:@"emoji"] || ![textField.textInputMode primaryLanguage]) {
        return NO;
        }
    
        //敲删除键
        if ([string length]==0) {
            return YES;
        }

        int limitNum = 12;

        if ([textField.text length]>limitNum)
            return NO;
        //获得当前输入框内的字符串
        NSMutableString *fieldText=[NSMutableString stringWithString:textField.text];

        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:GCALPHANUM] invertedSet];
        NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];

        if (![string isEqualToString:filtered]) {
            return NO;
        }
        [fieldText replaceCharactersInRange:range withString:string];
        NSString *finalText=[fieldText copy];
        if ([finalText length]>limitNum) {
            textField.text=[finalText substringToIndex:limitNum];
            return NO;
        }
        return YES;
   
    
    return YES;

}



- (void)textFieldDidChanged:(NSNotification *)obj {
    !self.textChangeBlk?:self.textChangeBlk();
}

-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:@"UITextFieldTextDidChangeNotification" object:self.tf];
}


#pragma mark- Event
// 密码 显示隐藏
- (void)showHideAction:(UIButton *)sender {
    sender.selected = !sender.selected;
    self.tf.secureTextEntry = !sender.selected;
    
    NSString * text = self.tf.text;
    self.tf.text = @"";
    self.tf.text = text;
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Regular(16);
    }
    return _titleLab;
}
        

- (UITextField *)tf {
   if (!_tf) {
       _tf = [[UITextField alloc] init];
       _tf.secureTextEntry = YES;
       _tf.keyboardType = UIKeyboardTypeURL;
       _tf.delegate = self;
       _tf.tintColor = GCColor_Red;
       
   }
   return _tf;
}
       

- (UIButton *)hideShowBtn {
   if (!_hideShowBtn) {
       _hideShowBtn = [UIButton new];
       [_hideShowBtn addTarget:self action:@selector(showHideAction:)  forControlEvents:UIControlEventTouchUpInside];
       [_hideShowBtn setImage:[GCMineModuleService imageNamed:@"modifyPwdHide"] forState:UIControlStateNormal];
       [_hideShowBtn setImage:[GCMineModuleService imageNamed:@"modifyPwdShow"] forState:UIControlStateSelected];
   }
   return _hideShowBtn;
}
       


@end

