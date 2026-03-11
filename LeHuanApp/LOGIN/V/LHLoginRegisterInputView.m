//
//  LHLoginRegisterInputView.m
//  LeHuanApp
//
//  Created by twksky on 2023/12/7.
//

#import "LHLoginRegisterInputView.h"


@interface LHLoginRegisterInputView ()<UITextFieldDelegate>

@property (nonatomic, strong)UIView *containerView;


@property (nonatomic, strong) UILabel *placeholodLab;
/** textfiled */
@property (nonatomic, strong) UITextField *inputTF;
/** claerBtn */
@property (nonatomic, strong) UIButton *clearBtn;

@property (nonatomic, strong) UIButton *regonBtn;
@end

@implementation LHLoginRegisterInputView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        
        
        
        [self configSubviews];
    }
    return self;
}

- (void)regonAct:(UIButton *)button{
    if(self.delegate){
        [self.delegate regionSelert:button];
    }
}

- (void)configSubviews
{
    [self containerView];
    
    
    UIButton *regonBtn = [[UIButton alloc]init];
    [self.containerView addSubview:regonBtn];
    [regonBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.containerView.mas_left).mas_offset(0);
        make.top.offset(10);
        make.bottom.offset(-10);
        make.width.offset(68);
    }];
    [regonBtn setTitle:@"+86" forState:0];
    [regonBtn setTitleColor:[UIColor blackColor] forState:0];
    regonBtn.titleLabel.font = [UIFont systemFontOfSize:16];
    regonBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 14, 0, 12);
    [regonBtn addTarget:self action:@selector(regonAct:) forControlEvents:UIControlEventTouchUpInside];
    self.regonBtn = regonBtn;
    
    [self inputTF];
    [self placeholodLab];
    [self clearBtn];
}

- (UIView *)containerView
{
    if(!_containerView){
        _containerView = UIView.new;
        //_containerView.layer.cornerRadius = 6.0f;
        _containerView.layer.borderColor = Color(@"#EBEBEB").CGColor;
        _containerView.layer.borderWidth = 1.0f;
        [self addSubview:_containerView];
        [_containerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(40);
            make.right.offset(-40);
            make.top.offset(0);
            make.bottom.offset(0);
        }];
    }
    return _containerView;
}


/** clearBtn */
-(UIButton *)clearBtn{
    if (!_clearBtn) {
        _clearBtn = [UIButton new];
        //_clearBtn.backgroundColor = UIColor.redColor;
        _clearBtn.hidden = YES;
        [_clearBtn setImage:Img(@"login_text_clear") forState:0];
        [_clearBtn addTarget:self action:@selector(clearClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self.containerView addSubview:_clearBtn];
        //_clearBtn.frame = CGRectMake(100, 10, 22, 22);
        
        
        [_clearBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.containerView.mas_right).offset(-18);
            make.centerY.equalTo(self.containerView.mas_centerY);
            make.height.width.equalTo(@(22));
        }];
    }
    return _clearBtn;
}
/** placeholodLab */
-(UILabel *)placeholodLab{
    if (!_placeholodLab) {
        _placeholodLab = [UILabel new];
        _placeholodLab.textColor = Color(@"182,182,182");
        _placeholodLab.font = Fnt(16);
        [self.containerView addSubview:_placeholodLab];
        [_placeholodLab mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.edges.equalTo(self.containerView);
//            make.top.bottom.mas_equalTo(self.containerView).mas_offset(0);
//            make.left.mas_equalTo(self.inputTF).mas_offset(0);
//            make.right.mas_equalTo(self.inputTF).mas_offset(0);
            
            make.left.mas_equalTo(self.regonBtn.mas_right).mas_offset(0);
            make.top.bottom.mas_equalTo(self.containerView).mas_offset(0);
//            make.width.mas_equalTo(240);
            make.right.mas_equalTo(self.clearBtn.mas_left).mas_offset(0);
        }];
    }
    return _placeholodLab;
}

/** inputTF */
-(UITextField *)inputTF{
    if (!_inputTF) {
        _inputTF = [UITextField new];
        _inputTF.textColor = Color(@"47,47,47");
        _inputTF.font = Fnt(@20);
        _inputTF.delegate = self;
        _inputTF.tintColor = Color(@"47,47,47");
        _inputTF.keyboardType = UIKeyboardTypeNumberPad;
        [_inputTF addTarget:self action:@selector(textFieldDidChange) forControlEvents:UIControlEventEditingChanged];
        [self.containerView addSubview:_inputTF];
        [_inputTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.regonBtn.mas_right).mas_offset(0);
            make.top.bottom.mas_equalTo(self.containerView).mas_offset(0);
//            make.width.mas_equalTo(240);
            make.right.mas_equalTo(self.clearBtn.mas_left).mas_offset(0);
        }];
    }
    return _inputTF;
}

#pragma mark -- action

// 清空
-(void)clearClicked:(UIButton *)button{
    self.inputTF.text = @"";
    [self updateUI];
    
    if ([self.delegate respondsToSelector:@selector(input_textFieldDidChangeWithText:view:)]) {
        [self.delegate input_textFieldDidChangeWithText:self.inputTF.text view:self];
    }
    
}

#pragma mark - update

// 修改text的字间距
-(void)updateTextLineSpace{
    NSDictionary *attributes = @{NSFontAttributeName: self.inputTF.font,
                                 NSKernAttributeName:[NSNumber numberWithFloat:2.8],  //这里修改字符间距
                                };
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:self.inputTF.text attributes:attributes];
    self.inputTF.attributedText = attributedString;
}

// 更新UI
-(void)updateUI{
    // 有文本
    if (self.inputTF.text.length > 0) {
        [self updateTextLineSpace];
        self.placeholodLab.hidden = YES;
        self.clearBtn.hidden = NO;
    }
    else{
        self.placeholodLab.hidden = NO;
        self.clearBtn.hidden = YES;
    }
}


// 文本提示
-(void)setPlaceholdString:(NSString *)placeholdString{
    _placeholdString = placeholdString;
    self.placeholodLab.text = placeholdString;
}

// 文本最长限制
-(void)setMaxTextLength:(NSInteger)maxTextLength{
    _maxTextLength = maxTextLength;
}


- (void)setKeyboardType:(UIKeyboardType) keyboardType{
    self.inputTF.keyboardType = keyboardType;
}
// 密码键盘
-(void)setIsSecretKB:(BOOL)isSecretKB{
    _isSecretKB = isSecretKB;
    [self.inputTF setSecureTextEntry:isSecretKB];
    
}


// 获取输入文本数据
-(NSString *)getInputTextString{
    return self.inputTF.text;
}

#pragma mark -- 代理UITextFieldDelegate
- (void)textFieldDidChange
{
    
    if (self.maxTextLength == 0) {
        // 更新ui
        [self updateUI];
        return;
    }
    UITextRange *selectedRange = [self.inputTF markedTextRange];
    UITextPosition *position = [self.inputTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        NSInteger length = self.inputTF.text.length;
        if (length <= self.maxTextLength) {
            
        }
        else {
            // 开始裁减了
            NSString *text = self.inputTF.text;
            NSString *tobeString = [text substringToIndex:text.length - 1];
            while (tobeString.length > self.maxTextLength) {
                tobeString = [tobeString substringToIndex:self.maxTextLength - 1];
            }
            self.inputTF.text = tobeString;
        }
    }
    // 更新ui
    [self updateUI];
    
    
    if ([self.delegate respondsToSelector:@selector(input_textFieldDidChangeWithText:view:)]) {
        [self.delegate input_textFieldDidChangeWithText:self.inputTF.text view:self];
    }
    
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if (self.maxTextLength == 0) {
        return YES;
    }
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
    UITextRange *selectedRange = [self.inputTF markedTextRange];
    UITextPosition *position = [self.inputTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        if (string.length > 0) {
            if (self.inputTF.text.length >= self.maxTextLength) {
                return NO;
            }
        }
    }
    return YES;
}


@end
