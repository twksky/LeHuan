//
//  GCAuthTfView.m
//  AFBrowser-AFBrowser
//
//  Created by Yufei on 2022/2/18.
//


#import "QX9_GCAuthTfView_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCAuthTfView_MY7 ()<UITextFieldDelegate>

/// 标题
@property (nonatomic, strong) UILabel * titleLab;


/// 输入
@property (nonatomic, strong) UITextField * tf;


@end

@implementation QX9_GCAuthTfView_MY7

- (instancetype)initWithTitle:(NSString *)title placeHolder:(NSString *)placeHolder {
    if (self = [super init]) {
        self.titleLab.text = title;

        NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:placeHolder];
        [attStr addAttributes:@{NSFontAttributeName:GCFont_Regular(14),NSForegroundColorAttributeName:GCColor_Text4} range:NSMakeRange(0, attStr.length)];
        
        self.tf.attributedPlaceholder = attStr;

    }
    return self;
}

/// 成为第一响应者
- (void)beginFirstResp {
    [self.tf becomeFirstResponder];
}

/// 获取输入内容
- (NSString *)text {
    return _tf.text;
}

- (void)setText:(NSString *)text {
    _tf.text = text;
}
- (void)setType:(GCAuthTfViewInputType)type {
    _type = type;
    if (type == GCAuthTfViewInputTypeIdNum) {
        self.tf.keyboardType = UIKeyboardTypeURL; //UIKeyboardTypeNumberPad;//
    }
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
        make.right.offset(-15);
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
#pragma mark - UITextFieldDelegate
- (BOOL)textFieldShouldReturn:(UITextField *)textField{
    [textField resignFirstResponder];
    
        //只能输入 中文 / 只能输入 数字字母
    if (self.type == GCAuthTfViewInputTypeIdNum) {
        textField.text = [self filterCharactor:textField.text withRegex:@"[^A-Za-z0-9]+$"];
    }
//        textField.text = [self filterCharactor:textField.text withRegex:(self.type == GCAuthTfViewInputTypeName)?@"[^\u4e00-\u9fa5]":@"[^A-Za-z0-9]+$"];
    if (textField.text.length >= self.maxNum) {
        textField.text = [textField.text substringToIndex:self.maxNum];
        
    }
    
    return NO;
}




- (void)textFieldDidChanged:(NSNotification *)obj {
    UITextField * textField = obj.object;
    
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    
    if (!position) {  //没有高亮选择的字
        //过滤非汉字字符
        if (self.type == GCAuthTfViewInputTypeIdNum) {
            textField.text = [self filterCharactor:textField.text withRegex:@"[^A-Za-z0-9]+$"];
        }
        
        if (textField.text.length >= self.maxNum) {
            textField.text = [textField.text substringToIndex:self.maxNum];
        }
    }else { //有高亮文字
        //do nothing
    }
    
   
  
    !self.textChangeBlk?:self.textChangeBlk();
}

-(void)dealloc{
    [[NSNotificationCenter defaultCenter] removeObserver:self name:@"UITextFieldTextDidChangeNotification" object:self.tf];
}


#pragma mark- Event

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
       _tf.delegate = self;
       _tf.tintColor = GCColor_Red;
       _tf.clearButtonMode = UITextFieldViewModeWhileEditing;
       
   }
   return _tf;
}
          
#pragma mark- Other
//根据正则，过滤特殊字符
- (NSString *)filterCharactor:(NSString *)string withRegex:(NSString *)regexStr{
    NSString *searchText = string;
    NSError *error = NULL;
    NSRegularExpression *regex = [NSRegularExpression regularExpressionWithPattern:regexStr options:NSRegularExpressionCaseInsensitive error:&error];
    NSString *result = [regex stringByReplacingMatchesInString:searchText options:NSMatchingReportCompletion range:NSMakeRange(0, searchText.length) withTemplate:@""];
    return result;
}


@end


