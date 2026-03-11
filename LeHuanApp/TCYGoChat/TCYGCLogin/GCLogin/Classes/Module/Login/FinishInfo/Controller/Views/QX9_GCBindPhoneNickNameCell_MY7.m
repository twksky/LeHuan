//
//  QX9_GCBindPhoneNickNameCell_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCBindPhoneNickNameCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCLoginFinishInfoModel_MY7.h"
#import "QX9_GCImproveInfoBaseView_MY7.h"
#import "UIButton+MWExtension.h"

#import "AttributedStringCommon.h"
#import "NSString+Extension.h"
#import "UIColor+Extension.h"


#define kNickNameMaxLength 10

@interface QX9_GCBindPhoneNickNameCell_MY7 ()<UITextFieldDelegate>
@property (nonatomic, strong)UIButton *refreshBtn;
@property (nonatomic ,strong)QX9_GCImproveInfoBaseView_MY7 *bgView;
@property (nonatomic, strong)UITextField *nickTF;
@property (nonatomic, strong)QX9_GCLoginFinishInfoModel_MY7 *infoModel;
@end

@implementation QX9_GCBindPhoneNickNameCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews
{
    CGFloat topOffsetY = 15;
    CGFloat infoH = 50;
    CGFloat offsetX = 32;
    [self.contentView addSubview:self.bgView];
    [self.contentView addSubview:self.refreshBtn];
    [self.contentView addSubview:self.nickTF];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topOffsetY);
        make.left.right.equalTo(self.contentView);
        make.height.equalTo(@(infoH));
    }];
    
    [self.refreshBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView.mas_centerY);
        make.right.equalTo(self.contentView).offset(-22-offsetX);
        make.width.height.equalTo(@(22));
    }];

    [self.nickTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView.mas_centerY);
        make.left.equalTo(self.contentView.mas_left).offset(offsetX + 24);
        make.right.equalTo(self.refreshBtn.mas_left);
        make.height.equalTo(@(infoH));
    }];
    

}

#pragma mark - getter

- (QX9_GCImproveInfoBaseView_MY7 *)bgView
{
    if(!_bgView){
        _bgView = QX9_GCImproveInfoBaseView_MY7.new;
        [_bgView setTitleText:@"昵称"];
    }
    return _bgView;
}

- (UIButton *)refreshBtn
{
    if(!_refreshBtn){
        _refreshBtn = UIButton.new;
        [_refreshBtn setImage:[GCLoginModuleService imageNamed:@"improve_gray_refresh"] forState:UIControlStateNormal];
        [_refreshBtn addTarget:self action:@selector(refreshActions) forControlEvents:UIControlEventTouchUpInside];
        [_refreshBtn mwui_setEnlargeEdgeWithLen:10];
        
    }
    return _refreshBtn;
}


-(UITextField *)nickTF{
    if (!_nickTF) {
        _nickTF = [UITextField new];
       // _nickTF.hidden = YES;
        _nickTF.textColor = GCColor_Text1 ;
        _nickTF.font = GCFont(16);
        _nickTF.delegate = self;
        _nickTF.tintColor = GCColor_Text1;
        [_nickTF addTarget:self action:@selector(textFieldDidChange) forControlEvents:UIControlEventEditingChanged];
        
        _nickTF.attributedPlaceholder = [AttributedStringCommon textAttributedString:@"请输入昵称" font:GCFont(16) textColor:[UIColor colorWithHexString:@"#AEADB2"] scale:NO];
    
    }
    return _nickTF;
}


- (void)updateItems:(QX9_GCLoginFinishInfoModel_MY7 *)model
{
    _infoModel = model;
    
    self.nickTF.text = model.nickname ?: @"";
    self.refreshBtn.hidden = model.gender == GCGenderTypeFemale;
}

#pragma mark - UITextFieldDelegate
- (void)textFieldDidChange
{
    if(self.textFieldHasChange){
        self.textFieldHasChange(self.nickTF.text);
    }
    
    // 昵称
    UITextRange *selectedRange = [self.nickTF markedTextRange];
    UITextPosition *position = [self.nickTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        NSInteger length = [NSString getStringLengthWithString:self.nickTF.text];
        if (length <= kNickNameMaxLength) {
            
        }else {
            // 开始裁减了
            NSString *text = self.nickTF.text;
            if ([NSString getStringLengthWithString:self.nickTF.text] > kNickNameMaxLength) {
                self.nickTF.text = [text substringToIndex:kNickNameMaxLength];
            }
        }
    }
    // 昵称
    self.infoModel.nickname = self.nickTF.text;
    
    
    
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
    UITextRange *selectedRange = [self.nickTF markedTextRange];
    UITextPosition *position = [self.nickTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        if (string.length > 0) {
            
            if ([NSString getStringLengthWithString:self.nickTF.text] >= kNickNameMaxLength) {
                return NO;
            }
        }
    }
    
    return YES;
}


#pragma mark - actions

- (void)refreshActions
{
    if(self.nickNameRefreshHandler){
        self.nickNameRefreshHandler();
    }
}

@end
