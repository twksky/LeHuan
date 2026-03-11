//
//  GCMineEditInfoTextView.m
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import "GCMineEditInfoTextView.h"
#import "GCPublic.h"

@interface GCMineEditInfoTextView ()<UITextViewDelegate>

/** 文本背景 */
@property (nonatomic, strong) UIView *textBgView;
/** 字数显示 */
@property (nonatomic, strong) UILabel *textNumLab;
/** textview */
@property (nonatomic, strong) UITextView *editTextview;

/** placehold文本 */
@property (nonatomic, strong) NSString *placeholdString;
/** 默认文本 */
@property (nonatomic, strong) NSString *defText;
/** 文本最长限制 */
@property (nonatomic, assign) NSInteger maxTextLength;
@end

@implementation GCMineEditInfoTextView

/**
 *  自定义初始化
 *  text：默认文本
 *  placeholdString：placehold文本
 *  maxTextLength：文本最长限制
 */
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
    [self editTextview];
    /**
     *  初始化配置
     */
    // editTF
    self.editTextview.text = self.defText;
    self.editTextview.placeholder = self.placeholdString;
    // textNumLab
    if (self.defText.length > self.maxTextLength) {
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",self.maxTextLength,(long)self.maxTextLength];
    }
    else{
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",self.defText.length,(long)self.maxTextLength];
    }
}


#pragma mark -- lazy
/** textBgView */
- (UIView *)textBgView{
    if (!_textBgView) {
        _textBgView = [UIView new];
        _textBgView.backgroundColor = [UIColor whiteColor];
       // _textBgView.backgroundColor = [UIColor redColor];
        [self addSubview:_textBgView];
        [_textBgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.equalTo(self);
           // make.height.mas_equalTo(160);
            make.bottom.offset(-30);
        }];
    }
    return _textBgView;
}
- (UITextView *)editTextview {
    if (!_editTextview) {
        _editTextview = [UITextView new];
        _editTextview.font = Fnt(10);
        _editTextview.textColor = GCColor_Text1;
//        _editTextview.textContainerInset = UIEdgeInsetsMake(16, 20,16, 20);
        _editTextview.delegate = self;
        _editTextview.gc_placeHolderColor = Color(@"#999999");
        [self.textBgView addSubview:_editTextview];
        [_editTextview mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.top.mas_equalTo(14);
            make.bottom.mas_equalTo(-14);
        }];
    }
    return _editTextview;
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
#pragma mark - textview delegate

- (void)textViewDidChange:(UITextView *)textView {
    NSString *nowString = textView.text;
    if (nowString.length > self.maxTextLength) {
        NSRange range = [nowString rangeOfComposedCharacterSequencesForRange:NSMakeRange(0, self.maxTextLength)];
        NSString * result = [nowString substringWithRange:range];
        textView.text = result;
    }
    nowString = [nowString stringByReplacingOccurrencesOfString:@"\r\n" withString:@""];
    nowString = [nowString stringByReplacingOccurrencesOfString:@"\n" withString:@""];
    nowString = [nowString stringByReplacingOccurrencesOfString:@"\t" withString:@""];
//    textView.text = nowString;
//    NSInteger len = [[nowString stringByTrimmingCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] length];
    
    // textNumLab
    if (nowString.length > self.maxTextLength) {
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",self.maxTextLength,(long)self.maxTextLength];
    }
    else{
        self.textNumLab.text = [NSString stringWithFormat:@"%lu/%ld",nowString.length,(long)self.maxTextLength];
    }
    
    
}
-(BOOL)textView:(UITextView *)textView shouldChangeTextInRange:(NSRange)range replacementText:(NSString *)text
{
    // 禁止换行
    if ([text isEqualToString:@"\n"]) {
        return NO;
    }
    return YES;
}
#pragma mark -- action
// 获取输入的文本
-(NSString *)getInputString{
    return self.editTextview.text;
}

/// 弹出键盘
- (void)beginEdit {
    [self.editTextview becomeFirstResponder];
}

@end
