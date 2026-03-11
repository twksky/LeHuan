//
//  GCRoomAddAdminView.m
//  AFBrowser-AFBrowser
//
//  Created by pst on 2022/6/24.
//

#import "QX9_GCRoomAddAdminView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UITextField+AFModule.h"
#import "AFTextModule.h"
#import "QX9_GCPlistInfo_MY7.h"

@interface QX9_GCRoomAddAdminView_MY7()

@property (nonatomic, strong) UIButton *okBtn;
@property (nonatomic, strong) UITextField *textfield;

@end

@implementation QX9_GCRoomAddAdminView_MY7
- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = UIColor.whiteColor;
        
        UILabel *titleLabel = [[UILabel alloc] init];
        titleLabel.font = GCFont_Semibold(22);
        titleLabel.textColor = GCColor_Text1;
        titleLabel.textAlignment = NSTextAlignmentCenter;
        titleLabel.text = @"新增管理员";
        [self addSubview:titleLabel];
        [titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(30);
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
        }];
        
        UILabel *descLabel = [[UILabel alloc] init];
        descLabel.font = GCFont_Regular(12);
        descLabel.textColor = GCColor_Text4;
        descLabel.textAlignment = NSTextAlignmentCenter;
        descLabel.text = [NSString stringWithFormat:@"请输入%@号",kAppName];
        descLabel.numberOfLines = 0;
        [self addSubview:descLabel];
        [descLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(64);
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
        }];
        
        UITextField *field = [[UITextField alloc] init];
        field.backgroundColor = GCColorFromString(@"#F7F7F8");
        field.layer.masksToBounds = YES;
        field.layer.cornerRadius = 10;
        
        NSString *placeHolder = [NSString stringWithFormat:@"请输入%@号",kAppName];
        field.attributedPlaceholder = [[NSAttributedString alloc] initWithString:placeHolder attributes:@{NSFontAttributeName: GCFont_Regular(14), NSForegroundColorAttributeName: GCColor_Text5}];
        field.leftView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 12, 44)];
        field.leftViewMode = UITextFieldViewModeAlways;
        field.font = GCFont_Regular(14);
        field.textColor = GCColor_Text1;
        field.keyboardType = UIKeyboardTypeNumberPad;
//        field.module.maxLenght = 8;
        [field addTarget:self action:@selector(textFieldDidChange:) forControlEvents:UIControlEventEditingChanged];
//        field.module.restrictOption = AFInputRestrictionOptionNotSpecialChar | AFInputRestrictionOptionNotChinese;
        [self addSubview:field];
        [field mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(104);
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.height.mas_equalTo(44);
        }];
        self.textfield = field;
        
        UIButton *cancelBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
        cancelBtn.layer.masksToBounds = YES;
        cancelBtn.layer.cornerRadius = 10.f;
        cancelBtn.backgroundColor = GCColorFromString(@"#F7F7F8");
        [cancelBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        cancelBtn.titleLabel.font = GCFont_Regular(16);
        [cancelBtn addTarget:self action:@selector(cancelAction) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:cancelBtn];
        [cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(-26);
            make.left.mas_equalTo(26);
            make.size.mas_equalTo(CGSizeMake(89, 44));
        }];
        
        UIButton *okBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [okBtn setTitle:@"添加" forState:UIControlStateNormal];
        okBtn.layer.masksToBounds = YES;
        okBtn.layer.cornerRadius = 10.f;
        okBtn.backgroundColor = GCColorFromString(@"#F53A67");
        [okBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        okBtn.titleLabel.font = GCFont_Regular(16);
//        okBtn.alpha = 0.3;
//        okBtn.enabled = NO;
        [okBtn addTarget:self action:@selector(doneAction) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:okBtn];
        [okBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(-26);
            make.right.mas_equalTo(-26);
            make.size.mas_equalTo(CGSizeMake(89, 44));
        }];
        self.okBtn = okBtn;
    }
    return self;
}

#pragma mark - Action

- (void)cancelAction {
    !self.cancelHandler ?: self.cancelHandler();
}

- (void)doneAction {
    !self.doneHandler ?: self.doneHandler(self.textfield.text);
}

- (void)textFieldDidChange:(UITextField *)textField {
    UITextRange *selectedRange = textField.markedTextRange;
    UITextPosition *position = [textField positionFromPosition:selectedRange.start offset:0];
    if (selectedRange && position) {
        return;
    }
//    NSString *text = textField.text;
//    self.okBtn.enabled = text.length > 0;
//    self.okBtn.alpha = text.length > 0 ? 1 : 0.3;
}
@end
