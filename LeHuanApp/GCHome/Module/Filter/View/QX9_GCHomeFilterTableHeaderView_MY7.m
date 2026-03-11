//
//  GCHomeFilterTableHeaderView.m
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//
//  首页过滤表头
#import "QX9_GCHomeFilterTableHeaderView_MY7.h"
#import "GCPublic.h"


#define kMaxLength  1

//#define kMaxLength  6

@interface QX9_GCHomeFilterTableHeaderView_MY7 ()<UITextFieldDelegate>
/** textBgView */
@property (nonatomic, strong) UIView *textBgView;
/** 文本 */
@property (nonatomic, strong) UITextField *contentTF;
/** 搜索 */
@property (nonatomic, strong) UIButton *searchBtn;

//输入最大值
@property (nonatomic, assign) NSUInteger maxLength;
@end

@implementation QX9_GCHomeFilterTableHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (CGFloat)containerWidth
{
    return self.frame.size.width;
}

#pragma mark -- UI

-(void)configSubviews{
    [self textBgView];
    [self contentTF];
    [self searchBtn];
    [self.contentTF becomeFirstResponder];
}
/** textBgView */
- (UIView *)textBgView{
    if (!_textBgView) {
        CGFloat containerWidth = [self containerWidth];
        
        _textBgView = [[UIView alloc] initWithFrame:CGRectMake(16, 10, containerWidth - 16 * 2, 34)];
        _textBgView.backgroundColor = Color(@"F7F7F8");
        GCViewRadius(_textBgView, 17);
        [self addSubview:_textBgView];
    }
    return _textBgView;
}
/** contentTF */
-(UITextField *)contentTF{
    if (!_contentTF) {
        _contentTF = [[UITextField alloc] initWithFrame:CGRectMake(12, 0, self.textBgView.frame.size.width - 12 * 2, self.textBgView.frame.size.height)];
        _contentTF.keyboardType = UIKeyboardTypeDefault;
        _contentTF.tintColor = GCColor_Text1;// 光标颜色
        _contentTF.textColor = GCColor_Text1;
        _contentTF.font = Fnt(14);
        _contentTF.delegate = self;
        [_contentTF addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
        NSMutableAttributedString *placeHolder = [[NSMutableAttributedString alloc] initWithString:@"请输入用户ID/昵称搜索"];
        placeHolder.yy_color = GCColor_Text4;
        placeHolder.yy_font = Fnt(14);
        _contentTF.attributedPlaceholder = placeHolder;
        [self.textBgView addSubview:_contentTF];
    }
    return _contentTF;
}
// 完成
- (UIButton *)searchBtn {
    if (!_searchBtn) {
//        _searchBtn = [[UIButton alloc] initWithFrame:CGRectMake(Screen_W - 16 - 46, 10, 46, 34)];
        
        CGFloat containerWidth = [self containerWidth];
        _searchBtn = [[UIButton alloc] initWithFrame:CGRectMake(containerWidth, 10, 46, 34)];
        [_searchBtn setTitle:@"搜索" forState:0];
        [_searchBtn setTitleColor:[UIColor blackColor] forState:0];
        _searchBtn.titleLabel.font = Fnt(12);
       // _searchBtn.backgroundColor = GCColor_Main;
      // GCViewRadius(_searchBtn, 8);
        [_searchBtn addTarget:self action:@selector(searchClicked:)  forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_searchBtn];
    }
    return _searchBtn;
}

#pragma mark -- action
// 搜索
-(void)searchClicked:(UIButton *)button{
    !self.didSearchActionHandle ?: self.didSearchActionHandle(self.contentTF.text);
}

// 执行动画，弹出搜索
-(void)showAnimationWithTextLength:(NSInteger)textLength{
//    CGRect textBgFrame = self.textBgView.frame;
//    CGRect textTFFrame = self.contentTF.frame;
//    CGRect btnFrame = self.searchBtn.frame;
    
    CGFloat containerWidth = [self containerWidth];
    if (textLength >= kMaxLength) {
        [UIView animateWithDuration:0.15 animations:^{
            self.textBgView.frame = CGRectMake(16, 10, containerWidth - 16 - 72, 34);
            self.contentTF.frame = CGRectMake(12, 0, self.textBgView.frame.size.width - 12 * 2, self.textBgView.frame.size.height);
            self.searchBtn.frame = CGRectMake(containerWidth  - 16 - 46, 10, 46, 34);
        }];
    }
    else{
        [UIView animateWithDuration:0.15 animations:^{
            self.textBgView.frame = CGRectMake(16, 10, containerWidth - 16 * 2, 34);
            self.contentTF.frame = CGRectMake(12, 0, self.textBgView.frame.size.width - 12 * 2, self.textBgView.frame.size.height);
            self.searchBtn.frame = CGRectMake(containerWidth, 10, 46, 34);
        }];
    }
    
}
#pragma mark - UITextFieldDelegate

- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    if (_maxLength == 0) {
        return YES;
    }
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
//    UITextRange *selectedRange = [textField markedTextRange];
//    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
//    if (!position) {
//        if (string.length > 0) {
//            if (textField.text.length >= _maxLength) {
//                return NO;
//            }
//        }
//    }
    return YES;
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
//    if (selectedRange && position) {
//        return;
//    }
//    NSString *text = textField.text;
//    NSInteger existNum = text.length;
//    if (existNum > self.maxLength) {
//        textField.text = [text substringToIndex:self.maxLength];
//    }
    
    if (textField.text.length >= kMaxLength) {
        [self showAnimationWithTextLength:kMaxLength];
    }
    else{
        [self showAnimationWithTextLength:0];
    }
}
@end
