//
//  QX9_GCBindPhoneInviteCodeCell_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCBindPhoneInviteCodeCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCLoginFinishInfoModel_MY7.h"
#import "QX9_GCImproveInfoBaseView_MY7.h"
#import "AttributedStringCommon.h"
#import "NSString+Extension.h"
#import "UIColor+Extension.h"


#define kInviteCodeLength 8
@interface QX9_GCBindPhoneInviteCodeCell_MY7 ()<UITextFieldDelegate>
@property (nonatomic ,strong)QX9_GCImproveInfoBaseView_MY7 *bgView;
@property (nonatomic, strong)UITextField *inviteTF;
@property (nonatomic, strong)QX9_GCLoginFinishInfoModel_MY7 *infoModel;
@property (nonatomic, strong)UILabel *tipsLabel;
@end

@implementation QX9_GCBindPhoneInviteCodeCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews
{
    CGFloat topOffsetY = 0;
    CGFloat infoH = 50;
    CGFloat offsetX = 32;
    CGFloat tipsH = 30;
    
    [self.contentView addSubview:self.bgView];
    [self.contentView addSubview:self.inviteTF];
    [self.contentView addSubview:self.tipsLabel];
    
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topOffsetY);
        make.left.right.equalTo(self.contentView);
        make.height.equalTo(@(infoH));
    }];
    
    [self.inviteTF mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.bgView.mas_centerY);
        make.left.equalTo(self.contentView.mas_left).offset(offsetX + 24);
        make.right.equalTo(self.contentView.mas_right).offset(-offsetX-40);
        make.height.equalTo(@(infoH));
    }];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgView.mas_bottom);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(30));
    }];
}

#pragma mark - getter

- (QX9_GCImproveInfoBaseView_MY7 *)bgView
{
    if(!_bgView){
        _bgView = QX9_GCImproveInfoBaseView_MY7.new;
        [_bgView setTitleText:@"邀请码"];
    }
    return _bgView;
}

-(UITextField *)inviteTF{
    if (!_inviteTF) {
        _inviteTF = [UITextField new];
       // _inviteTF.hidden = YES;
        _inviteTF.textColor = GCColor_Text1 ;
        _inviteTF.font = GCFont(16);
        _inviteTF.delegate = self;
        _inviteTF.tintColor = GCColor_Text1;
        [_inviteTF addTarget:self action:@selector(textFieldDidChange) forControlEvents:UIControlEventEditingChanged];
        _inviteTF.attributedPlaceholder = [AttributedStringCommon textAttributedString:@"邀请码（选填）" font:GCFont(16) textColor:[UIColor colorWithHexString:@"#AEADB2"] scale:NO];
    }
    return _inviteTF;
}


- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.text = @"*无人邀请可以不填";
        _tipsLabel.textAlignment = NSTextAlignmentCenter;
        _tipsLabel.font = GCFont(10);
        
        _tipsLabel.textColor = [UIColor colorWithHexString:@"#AEADB2"];
    }
    return _tipsLabel;
}


- (void)updateItems:(QX9_GCLoginFinishInfoModel_MY7 *)model
{
    _infoModel = model;
    self.inviteTF.text = model.inviteCode ?: @"";
    
}

#pragma mark - UITextFieldDelegate
- (void)textFieldDidChange
{
    // 昵称
    UITextRange *selectedRange = [self.inviteTF markedTextRange];
    UITextPosition *position = [self.inviteTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        NSInteger length = [NSString getStringLengthWithString:self.inviteTF.text];
        if (length <= kInviteCodeLength) {
            
        }else {
            // 开始裁减了
            NSString *text = self.inviteTF.text;
            if ([NSString getStringLengthWithString:self.inviteTF.text] > kInviteCodeLength) {
                self.inviteTF.text = [text substringToIndex:kInviteCodeLength];
            }
        }
    }
    // 昵称
   // self.infoModel.invitatioCode = self.inviteTF.text;
    self.infoModel.inviteCode = self.inviteTF.text;
    
}
- (BOOL)textField:(UITextField *)textField shouldChangeCharactersInRange:(NSRange)range replacementString:(NSString *)string {
    
    if ([string isEqualToString:@" "]) {
        return NO;
    }
    // 过滤空格
    NSString *newText = [[string componentsSeparatedByCharactersInSet:[NSCharacterSet whitespaceCharacterSet]] componentsJoinedByString:@""];
    string = newText;
    
    UITextRange *selectedRange = [self.inviteTF markedTextRange];
    UITextPosition *position = [self.inviteTF positionFromPosition:selectedRange.start offset:0];
    if (!position) {
        if (string.length > 0) {
            
            if ([NSString getStringLengthWithString:self.inviteTF.text] >= kInviteCodeLength) {
                return NO;
            }
        }
    }
    
    // 只有只有字母和数字可以输入
    NSString *regular = @"ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
    NSCharacterSet *cs = [[NSCharacterSet characterSetWithCharactersInString:regular] invertedSet];
    NSString *filtered = [[string componentsSeparatedByCharactersInSet:cs] componentsJoinedByString:@""];
    if (![string isEqualToString:filtered]) {
        return NO;
    }
    
    return YES;
}

@end
