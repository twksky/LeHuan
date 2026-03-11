//
//  GCMineEditInfoTextFieldView.m
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import "GCMineEditInfoTextFieldView.h"
#import "GCPublic.h"

@interface GCMineEditInfoTextFieldView ()<UITextFieldDelegate>
/** 文本背景 */
@property (nonatomic, strong) UIView *textBgView;
/** 字数显示 */
@property (nonatomic, strong) UILabel *textNumLab;
/** textfiled */
@property (nonatomic, strong) UITextField *editTF;

/** placehold文本 */
@property (nonatomic, strong) NSString *placeholdString;
/** 默认文本 */
@property (nonatomic, strong) NSString *defText;
/** 文本最长限制 */
@property (nonatomic, assign) NSInteger maxTextLength;
@end

@implementation GCMineEditInfoTextFieldView

- (instancetype)initWithFrame:(CGRect)frame text:(NSString *)text placeholdString:(NSString *)placeholdString maxTextLength:(NSInteger)maxTextLength{
    self = [super initWithFrame:frame];
    if (self) {
        self.defText = text;
        self.placeholdString = placeholdString;
        self.maxTextLength = maxTextLength;
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    [self textBgView];
    [self textNumLab];
    [self editTF];
    /**
     *  初始化配置
     */
    // editTF
    [self.editTF becomeFirstResponder];
    self.editTF.text = self.defText;
    NSString *holderText = self.placeholdString;
    NSMutableAttributedString *placeholder = [[NSMutableAttributedString alloc] initWithString:self.placeholdString];
    [placeholder addAttribute:NSForegroundColorAttributeName
                            value:GCColor_Text4
                            range:NSMakeRange(0, holderText.length)];
    [placeholder addAttribute:NSFontAttributeName
                            value:Fnt(16)
                            range:NSMakeRange(0, holderText.length)];
    self.editTF.attributedPlaceholder = placeholder;
    // textNumLab
    if (self.editTF.text.length >= self.maxTextLength) {
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",self.maxTextLength,(long)self.maxTextLength];
    }
    else{
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",self.editTF.text.length,(long)self.maxTextLength];
    }
}
#pragma mark -- lazy
/** textBgView */
- (UIView *)textBgView{
    if (!_textBgView) {
        _textBgView = [UIView new];
        _textBgView.backgroundColor = [UIColor whiteColor];
        [self addSubview:_textBgView];
        [_textBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.equalTo(self);
            make.height.mas_equalTo(54);
        }];
    }
    return _textBgView;
}
/** editTF */
-(UITextField *)editTF{
    if (!_editTF) {
        _editTF = [UITextField new];
        _editTF.textColor = GCColor_Text1;
        _editTF.font = Fnt(16);
        _editTF.delegate = self;
        _editTF.tintColor = GCColor_Text1;// 光标颜色
        [_editTF addTarget:self action:@selector(textFieldDidChange) forControlEvents:UIControlEventEditingChanged];
        [self.textBgView addSubview:_editTF];
        [_editTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.height.mas_equalTo(26);
            make.centerY.equalTo(self.textBgView);
        }];
    }
    return _editTF;
}
/** textNumLab */
-(UILabel *)textNumLab{
    if (!_textNumLab) {
        _textNumLab = [UILabel new];
        _textNumLab.textColor = GCColor_Text3;
        _textNumLab.font = Fnt(14);
        _textNumLab.textAlignment = 2;
        [self addSubview:_textNumLab];
        [_textNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(20);
            make.top.equalTo(self.textBgView.mas_bottom).mas_offset(10);
        }];
    }
    return _textNumLab;
}
#pragma mark -- 代理UITextFieldDelegate
- (void)textFieldDidChange
{
    NSString *tempString = self.editTF.text;
    // 过滤空格
//    tempString = [tempString stringByReplacingOccurrencesOfString:@" " withString:@""];
    // 过虑换行
    tempString = [tempString stringByReplacingOccurrencesOfString:@"\r\n" withString:@""];
    tempString = [tempString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    tempString = [tempString stringByReplacingOccurrencesOfString:@"\t" withString:@""];
    self.editTF.text = tempString;
    
    UITextRange *selectedRange = [self.editTF markedTextRange];
    UITextPosition *position = [self.editTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        NSInteger length = [NSString getStringLengthWithString:self.editTF.text];
        if (length <= self.maxTextLength) {
            
        }
        else {
            // 开始裁减了
            NSString *text = self.editTF.text;
            NSString *tobeString = [text substringToIndex:self.editTF.text.length - 1];
            while ([NSString getStringLengthWithString:tobeString] > self.maxTextLength) {
//                if (tobeString.length) {
                    tobeString = [tobeString substringToIndex:self.maxTextLength - 1];
//                }
            }
            self.editTF.text = tobeString;
        }
    }
    if ([self.delegate respondsToSelector:@selector(mineEdit_textFieldDidChangeWithText:view:)]) {
        [self.delegate mineEdit_textFieldDidChangeWithText:self.editTF.text view:self];
    }
    // textNumLab
    if ([NSString getStringLengthWithString:self.editTF.text] >= self.maxTextLength) {
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",self.maxTextLength,(long)self.maxTextLength];
    }
    else{
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",[NSString getStringLengthWithString:self.editTF.text],(long)self.maxTextLength];
    }
    
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if (self.maxTextLength == 0) {
        return YES;
    }
//    if ([string isEqualToString:@" "]) {
//        return NO;
//    }
//    // 过滤空格
//    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
//    string = newText;
//    
    UITextRange *selectedRange = [self.editTF markedTextRange];
    UITextPosition *position = [self.editTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        if (string.length > 0) {
            if ([NSString getStringLengthWithString:self.editTF.text] >= self.maxTextLength) {
                return NO;
            }
        }
    }
    return YES;
}

#pragma mark -- action
// 获取输入的文本
-(NSString *)getInputString{
    return self.editTF.text;
}

- (UIView *)getTextBgView
{
    return self.textBgView;
}

@end
