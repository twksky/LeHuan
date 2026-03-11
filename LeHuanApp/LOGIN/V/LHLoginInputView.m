//
//  LeHuanAppInputView.m
//  LeHuanApp
//
//  Created by twksky on 2025/1/19.
//

#import "LHLoginInputView.h"

/**
 *  高度 28 + 13 + 1
 */
@interface LHLoginInputView ()<UITextFieldDelegate>
/** icon */
@property (nonatomic, strong) UIImageView *iconImg;
/** lineView */
@property (nonatomic, strong) UIView *lineView;
/** placeholodLab */
@property (nonatomic, strong) UILabel *placeholodLab;
/** textfiled */
@property (nonatomic, strong) UITextField *inputTF;
/** claerBtn */
@property (nonatomic, strong) UIButton *clearBtn;
/** nextLab */
@property (nonatomic, strong) UILabel *nextLab;

@property (nonatomic, strong) UIButton *regionBtn;
@end

@implementation LHLoginInputView

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    [self iconImg];
    [self lineView];
    [self nextLab];
    [self clearBtn];
    [self regionBtn];
    [self inputTF];
    [self placeholodLab];
}

#pragma mark -- 数据区

// icon图片
-(void)setIconImgName:(NSString *)iconImgName{
    _iconImgName = iconImgName;
    self.iconImg.image = Img(iconImgName);
}
// 文本提示
-(void)setPlaceholdString:(NSString *)placeholdString{
    _placeholdString = placeholdString;
    self.placeholodLab.text = placeholdString;
}
// 下一步按钮标题
-(void)setNextBtnTitle:(NSString *)nextBtnTitle{
    _nextBtnTitle = nextBtnTitle;
    self.nextLab.text = nextBtnTitle;
}
// 设置键盘样式
-(void)setIsNumberKB:(BOOL)isNumberKB{
    _isNumberKB = isNumberKB;
    if (isNumberKB) {
        self.inputTF.keyboardType = UIKeyboardTypeNumberPad;
    }
}
// 显示键盘
-(void)setIsShowKB:(BOOL)isShowKB{
    if (isShowKB) {
        [self.inputTF becomeFirstResponder];
    }
}
// 文本最长限制
-(void)setMaxTextLength:(NSInteger)maxTextLength{
    _maxTextLength = maxTextLength;
}

// 文本大于等于多少，激活 按钮
-(void)setEnableBtnLength:(NSInteger)enableBtnLength{
    _enableBtnLength = enableBtnLength;
}

// 密码键盘
-(void)setIsSecretKB:(BOOL)isSecretKB{
    _isSecretKB = isSecretKB;
    [self.inputTF setSecureTextEntry:isSecretKB];
    
}
// 设置输入文本字体
-(void)setInputFont:(UIFont *)inputFont{
    self.inputTF.font = inputFont;
}

// 是否隐藏下一步按钮
-(void)setIsHideNextBtn:(BOOL)isHideNextBtn{
    self.nextLab.hidden = isHideNextBtn;
}
// 清空按钮距离屏幕右边位置
-(void)setClearBtnMarginRight:(CGFloat)clearBtnMarginRight{
    [self.clearBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(self).mas_offset(-clearBtnMarginRight);
    }];
    [self.inputTF mas_updateConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(self.clearBtn.mas_left).mas_offset(-(6));
    }];
}

-(void)setIsShowRegion:(BOOL)isShowRegion{
    _isShowRegion = isShowRegion;
    self.regionBtn.hidden = !isShowRegion;
    [self.inputTF mas_remakeConstraints:^(MASConstraintMaker *make) {
        if(isShowRegion){
            make.left.mas_equalTo(self.regionBtn.mas_right).mas_offset(2);
        }else{
            make.left.mas_equalTo(self.iconImg.mas_right).mas_offset(14);
        }
        make.height.equalTo(self.iconImg.mas_height);
        make.centerY.mas_equalTo(self.iconImg.mas_centerY);
        make.width.mas_equalTo(200);
    }];
}

- (void)getRegionAct:(UIButton *)button{
    if(self.getRegionActBack){
        self.getRegionActBack(button);
    }
}

/** iconImg */
-(UIImageView *)iconImg{
    if (!_iconImg) {
        _iconImg = [UIImageView new];
//        _iconImg.image = Img(zz]
        [self addSubview:_iconImg];
        [_iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.top.equalTo(self);
            make.width.height.mas_equalTo(28);
        }];
    }
    return _iconImg;
}
/** lineView */
- (UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = Color(@"EEEEEF");
        [self addSubview:_lineView];
        [_lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.height.mas_equalTo(2);
            make.bottom.equalTo(self);
        }];
    }
    return _lineView;
}

-(UIButton *)regionBtn{
    if(!_regionBtn){
        _regionBtn = [[UIButton alloc]init];
        [self addSubview:_regionBtn];
        [_regionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.iconImg.mas_right);
            make.height.equalTo(self.iconImg.mas_height);
            make.centerY.mas_equalTo(self.iconImg.mas_centerY);
        }];
        [_regionBtn setTitle:@"+86" forState:0];
        [_regionBtn setTitleColor:[UIColor blackColor] forState:0];
        _regionBtn.titleLabel.font = [UIFont systemFontOfSize:16];
        [_regionBtn addTarget:self action:@selector(getRegionAct:) forControlEvents:UIControlEventTouchUpInside];
        _regionBtn.hidden = YES;
        _regionBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 14, 0, 12);
    }
    return _regionBtn;
}

/** inputTF */
-(UITextField *)inputTF{
    if (!_inputTF) {
        _inputTF = [UITextField new];
        _inputTF.textColor = Color(@"47,47,47");
        _inputTF.font = Fnt(@20);
        _inputTF.delegate = self;
        _inputTF.tintColor = Color(@"47,47,47");
        [_inputTF addTarget:self action:@selector(textFieldDidChange) forControlEvents:UIControlEventEditingChanged];
        [self addSubview:_inputTF];
        [_inputTF mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.iconImg.mas_right).mas_offset(14);
            make.height.equalTo(self.iconImg.mas_height);
            make.centerY.mas_equalTo(self.iconImg.mas_centerY);
            make.width.mas_equalTo(200);
//            make.right.mas_equalTo(self.nextLab.mas_left).mas_offset(-(6 + 22 + 18));
//            make.right.mas_equalTo(-110);
        }];
    }
    return _inputTF;
}
/** nextLab */
-(UILabel *)nextLab{
    if (!_nextLab) {
        _nextLab = [UILabel new];
        _nextLab.textAlignment = 2;
        _nextLab.textColor = Color(@"111,111,111");
        _nextLab.font = Fnt(16);
        [_nextLab setContentHuggingPriority:UILayoutPriorityRequired
                                  forAxis:UILayoutConstraintAxisHorizontal];
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(singleTapAction)];
        [_nextLab addGestureRecognizer:singleTap];
        [self addSubview:_nextLab];
        [_nextLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-32);
            make.centerY.mas_equalTo(self.iconImg.mas_centerY);
            make.height.mas_equalTo(self.iconImg.mas_height);
        }];
    }
    return _nextLab;
}
/** clearBtn */
-(UIButton *)clearBtn{
    if (!_clearBtn) {
        _clearBtn = [UIButton new];
        _clearBtn.hidden = YES;
        [_clearBtn setImage:Img(@"AppLogo") forState:0];
        [_clearBtn addTarget:self action:@selector(clearClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_clearBtn];
        [_clearBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(self.nextLab.mas_left).mas_offset(-18);
            make.size.mas_equalTo(CGSizeMake(22, 22));
            make.centerY.mas_equalTo(self.iconImg.mas_centerY);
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
        [self addSubview:_placeholodLab];
        [_placeholodLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.inputTF);
        }];
    }
    return _placeholodLab;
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

// 下一步
-(void)singleTapAction{
    !self.didLoginInputViewActionHandle ?: self.didLoginInputViewActionHandle();
}

// 更新UI
-(void)updateUI{
    // 有文本
    if (self.inputTF.text.length > 0) {
        [self updateTextLineSpace];
        self.lineView.backgroundColor = Color(@"#15b4ff");
        self.placeholodLab.hidden = YES;
        self.clearBtn.hidden = NO;
        if (!self.isNoCareInput) {
            if (self.enableBtnLength > 0 && self.inputTF.text.length >= self.enableBtnLength) {
                self.nextLab.textColor = Color(@"#15b4ff");
                self.nextLab.userInteractionEnabled = YES;
            }
            else{
                self.nextLab.textColor = Color(@"111,111,111");
                self.nextLab.userInteractionEnabled = NO;
            }
        }
    }
    else{
        self.placeholodLab.hidden = NO;
        self.lineView.backgroundColor = Color(@"EEEEEF");
        if (!self.isNoCareInput) {
            self.nextLab.textColor = Color(@"111,111,111");
            self.nextLab.userInteractionEnabled = NO;
        }
        self.clearBtn.hidden = YES;
    }
}

// 修改text的字间距
-(void)updateTextLineSpace{
    NSDictionary *attributes = @{NSFontAttributeName: self.inputTF.font,
                                 NSKernAttributeName:[NSNumber numberWithFloat:2.8],  //这里修改字符间距
                                };
    NSMutableAttributedString *attributedString = [[NSMutableAttributedString alloc] initWithString:self.inputTF.text attributes:attributes];
    self.inputTF.attributedText = attributedString;
}

// 获取输入文本数据
-(NSString *)getInputTextString{
    return self.inputTF.text;
}
// 设置下一步按钮的可点击状态
-(void)setNextBtnEnable:(BOOL)enable{
    self.nextLab.userInteractionEnabled = enable;
    self.nextLab.textColor = enable ? Color(@"#15b4ff") : Color(@"111,111,111");
}

// 设置下一步按钮的颜色和激活状态不受 input文本输入字数影响,默认,NO
-(void)setIsNoCareInput:(BOOL)isNoCareInput{
    _isNoCareInput = isNoCareInput;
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
