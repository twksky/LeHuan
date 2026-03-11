//
//  GCLoginFinishInfoView.m
//  GCLogin
//
//  Created by pst on 2022/1/19.
//

#import "QX9_GCLoginFinishInfoView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>

/**
 *  高度 28 + 13 + 1
 */
@interface QX9_GCLoginFinishInfoView_MY7 ()<UITextFieldDelegate>
/** icon */
@property (nonatomic, strong) UIImageView *iconImg;
/** lineView */
@property (nonatomic, strong) UIView *lineView;
/** placeholodLab */
@property (nonatomic, strong) UILabel *placeholodLab;
/** nextBtn */
@property (nonatomic, strong) UIButton *nextBtn;

/** 页面样式 */
@property (nonatomic, assign) GCLoginFinishInfoViewType viewType;
/** 文本最长限制 */
@property (nonatomic, assign) NSInteger maxTextLength;

@end

@implementation QX9_GCLoginFinishInfoView_MY7


/**
 *  初始化
 *  viewType：页面样式
 */
-(instancetype)initWithViewType:(GCLoginFinishInfoViewType)viewType{
    if (self = [super init]) {
        self.viewType = viewType;
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    [self iconImg];
    [self lineView];
    [self nextBtn];
    [self inputTF];
    [self placeholodLab];
    // 页面样式配置
    switch (self.viewType) {
        case GCLoginFinishInfoViewTypeNick:
        {
            self.maxTextLength = 10;
            self.placeholodLab.userInteractionEnabled = NO;
            self.inputTF.hidden = NO;
            self.placeholodLab.text = @"请输入昵称";
            // 按钮
            self.nextBtn.hidden = NO;
            [self.nextBtn setTitle:@"换一个" forState:0];
            self.nextBtn.titleLabel.font = GCFont_Regular(16);
            [self.nextBtn setTitleColor:GCColor_Main forState:0];
            [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.right.mas_equalTo(-32);
                make.height.mas_equalTo(self.iconImg.mas_height);
                make.centerY.mas_equalTo(self.iconImg.mas_centerY);
//                make.width.mas_equalTo(50);
            }];
            
        }
            break;
        case GCLoginFinishInfoViewTypeSex:
        {
            self.placeholodLab.userInteractionEnabled = NO;
            self.placeholodLab.text = @"性别 男";
            self.placeholodLab.textColor = GCColor_Text1;
            self.nextBtn.hidden = NO;
            [self.nextBtn setImage:[GCLoginModuleService imageNamed:@"login_pull_icon"] forState:0];
            [self.nextBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.right.mas_equalTo(-32);
                make.size.mas_equalTo(CGSizeMake(22, 22));
                make.centerY.mas_equalTo(self.iconImg.mas_centerY);
            }];
        }
            break;
        case GCLoginFinishInfoViewTypeBirthday:
        {
            self.placeholodLab.userInteractionEnabled = YES;
            self.placeholodLab.text = @"出生日期";
        }
            break;
        case GCLoginFinishInfoViewTypeInvite:
        {
            self.maxTextLength = 8;
            self.placeholodLab.userInteractionEnabled = NO;
            self.inputTF.hidden = NO;
            self.placeholodLab.text = @"邀请码（选填）";
        }
            break;
        default:
            break;
    }
    
}

#pragma mark -- lazy

/** iconImg */
-(UIImageView *)iconImg{
    if (!_iconImg) {
        _iconImg = [UIImageView new];
        switch (self.viewType) {
            case GCLoginFinishInfoViewTypeNick:
            {
                _iconImg.image = [GCLoginModuleService imageNamed:@"login_info_icon"];
            }
                break;
            case GCLoginFinishInfoViewTypeSex:
            {
                _iconImg.image = [GCLoginModuleService imageNamed:@"login_sex_icon"];
            }
                break;
            case GCLoginFinishInfoViewTypeBirthday:
            {
                _iconImg.image = [GCLoginModuleService imageNamed:@"login_birthday_icon"];
            }
                break;
            case GCLoginFinishInfoViewTypeInvite:
            {
                _iconImg.image = [GCLoginModuleService imageNamed:@"login_invite_icon"];
            }
                break;
            default:
                break;
        }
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
        _lineView.backgroundColor = GCColor_Line;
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
/** inputTF */
-(UITextField *)inputTF{
    if (!_inputTF) {
        _inputTF = [UITextField new];
        _inputTF.hidden = YES;
        _inputTF.textColor = GCColor_Text1;
        _inputTF.font = GCFont_Regular(16);
        _inputTF.delegate = self;
        _inputTF.tintColor = GCColor_Text1;
        [_inputTF addTarget:self action:@selector(textFieldDidChange) forControlEvents:UIControlEventEditingChanged];
        [self addSubview:_inputTF];
        [_inputTF mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.iconImg.mas_right).mas_offset(14);
            make.height.equalTo(self.iconImg.mas_height);
            make.centerY.mas_equalTo(self.iconImg.mas_centerY);
            make.right.mas_equalTo(-100);
        }];
    }
    return _inputTF;
}
/** placeholodLab */
-(UILabel *)placeholodLab{
    if (!_placeholodLab) {
        _placeholodLab = [UILabel new];
        _placeholodLab.textColor = GCColor_Text4;
        _placeholodLab.font = GCFont_Regular(16);
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(palceholdTapAction)];
        [_placeholodLab addGestureRecognizer:singleTap];
        [self addSubview:_placeholodLab];
        [_placeholodLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(self.iconImg.mas_right).mas_offset(14);
            make.right.mas_equalTo(-32);
            make.height.centerY.mas_equalTo(self.iconImg);
        }];
    }
    return _placeholodLab;
}

/** nextBtn */
-(UIButton *)nextBtn{
    if (!_nextBtn) {
        _nextBtn = [UIButton new];
        _nextBtn.hidden = YES;
        [_nextBtn addTarget:self action:@selector(nextClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_nextBtn];
    }
    return _nextBtn;
}


#pragma mark -- 代理UITextFieldDelegate
- (void)textFieldDidChange
{
    // 昵称
    if (self.viewType == GCLoginFinishInfoViewTypeNick) {
        self.infoModel.nickname = self.inputTF.text;
    }
    else{
        self.infoModel.inviteCode = self.inputTF.text;
    }
    
    [self updateUI];
    if (self.viewType == GCLoginFinishInfoViewTypeNick) {
        if ([self.delegate respondsToSelector:@selector(finishInfo_textDidChangeWithText:)]) {
            [self.delegate finishInfo_textDidChangeWithText:self.inputTF.text];
        }
    }
    if (self.maxTextLength == 0) {
        return;
    }
    UITextRange *selectedRange = [self.inputTF markedTextRange];
    UITextPosition *position = [self.inputTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        NSInteger length = [NSString getStringLengthWithString:self.inputTF.text];
        if (length <= self.maxTextLength) {
            
        }
        else {
            // 开始裁减了
            NSString *text = self.inputTF.text;
            if ([NSString getStringLengthWithString:self.inputTF.text] > self.maxTextLength) {
                self.inputTF.text = [text substringToIndex:self.maxTextLength];
            }
        }
    }
    // 昵称
    if (self.viewType == GCLoginFinishInfoViewTypeNick) {
        self.infoModel.nickname = self.inputTF.text;
    }
    else{
        self.infoModel.inviteCode = self.inputTF.text;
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
            
            if ([NSString getStringLengthWithString:self.inputTF.text] >= self.maxTextLength) {
                return NO;
            }
        }
    }
    
    // 只有字母和数字可以输入[^A-Za-z0-9]+$
    if (self.viewType == GCLoginFinishInfoViewTypeInvite) {
        NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:GCALPHANUM] invertedSet];
        NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];

        if (![string isEqualToString:filtered]) {
            return NO;
        }
    }
    
    return YES;
}

#pragma mark -- action
// 点击placehold
-(void)palceholdTapAction{
    !self.didLoginFinishInfoViewActionHandle ?: self.didLoginFinishInfoViewActionHandle(self.viewType);
}

// 下一步
-(void)nextClicked:(UIButton *)button{
    !self.didLoginFinishInfoViewActionHandle ?: self.didLoginFinishInfoViewActionHandle(self.viewType);
}
// 更新UI
-(void)updateUI{
    // 有文本
    if (self.inputTF.text.length > 0) {
        self.placeholodLab.hidden = YES;
    }
    else{
        self.placeholodLab.hidden = NO;
    }
}
// 设置文本和颜色
-(void)setplaceholdTitle:(NSString *)title color:(UIColor *)color{
    if (color) self.placeholodLab.textColor = color;
    self.placeholodLab.text = title;
}
// 设置随机昵称
-(void)setRandomNickname:(NSString *)nickname{
    if (self.viewType == GCLoginFinishInfoViewTypeNick) {
        self.placeholodLab.hidden = YES;
        self.inputTF.text = nickname;
        self.infoModel.nickname = nickname;
    }
}

- (void)setInputText:(NSString *)text {
    self.inputTF.text = text;
    [self updateUI];
}


#pragma mark -public

- (UIButton *)getNextBtn
{
    return self.nextBtn;
}

@end
