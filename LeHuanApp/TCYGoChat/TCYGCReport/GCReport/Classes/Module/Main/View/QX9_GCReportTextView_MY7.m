//
//  GCReportTextView.m
//  AFBrowser
//
//  Created by pst on 2022/2/19.
//

#import "QX9_GCReportTextView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import <AFModule/AFTextModule.h>

@interface  QX9_GCReportTextView_MY7()<UITextViewDelegate>
@property (nonatomic, strong) UITextView *textV;// 文本内容
@property (nonatomic, strong) UILabel *rightBottomLab;// 剩余字数

@end

@implementation QX9_GCReportTextView_MY7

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
    [self textV];
    [self rightBottomLab];
}

- (UITextView *)textV {
    if (!_textV) {
        _textV = [[UITextView alloc] init];
        _textV.font = GCFont_Regular(16);
        _textV.textColor = GCColor_Text1;
        _textV.module.maxLenght = 200;
        _textV.delegate = self;
        _textV.module.placeholderLb.text = @"请简单描述一下对方的违规行为";
        _textV.module.placeholderLb.textColor = GCColor_Text4;
        _textV.module.placeholderLb.font = GCFont_Regular(16);
        [self addSubview:_textV];
        [_textV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(14);
            make.left.mas_equalTo(26);
            make.right.mas_equalTo(-26);
            make.bottom.mas_equalTo(-25);
        }];
        
        _textV.module.lenghtTipOption = AFLengthTipOptionDidInput;
        _textV.module.lenghtTipLb.textAlignment = NSTextAlignmentRight;
        _textV.module.lenghtTipLb.text = @"0/200";
        _textV.module.lenghtTipLb.textColor = GCColor_Text4;
        _textV.module.lenghtTipLb.font = GCFont_Regular(14);
        [self addSubview:_textV.module.lenghtTipLb];
        [_textV.module.lenghtTipLb mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-26);
            make.bottom.offset(-8);
        }];
    }
    return _textV;
}


#pragma mark - text view delegate
- (void)textViewDidChange:(UITextView *)textView {
    self.reportText = textView.text;
}

@end
