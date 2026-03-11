//
//  GCAssistantNormalMessageCell.m
//  GCIM
//
//  Created by xqh on 2022/6/8.
//

#import "QX9_GCAssistantNormalMessageCell_MY7.h"

@implementation QX9_GCAssistantNormalMessageCell_MY7


#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.titleLab = [UILabel new];
        self.titleLab.font = GCFont_Regular(14);
        self.titleLab.textColor = GCColor_Text1;
        self.titleLab.numberOfLines = 0;
        [self.boxView addSubview:self.titleLab];
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.offset(10);
            make.right.offset(-10);
        }];
        [self.boxView removeGestureRecognizer:self.boxTap];
    }
    return self;
}


- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    
    [super attachData:data atIndexPath:indexPath];
    GCAssistantMessageContent *content = data.content;
    self.titleLab.text = content.content;
    if (content.btnText.length) {
        [self.btn setTitle:content.btnText forState:UIControlStateNormal];
        self.btn.hidden = NO;
    } else {
        _btn.hidden = YES;
    }

}

- (UIButton *)btn {
    if (!_btn) {
        _btn = [UIButton new];
        [_btn setTitleColor:GCColorFromString(@"#2C7AEF") forState:UIControlStateNormal];
        _btn.titleLabel.font = GCFont_Regular(14);
        [_btn addTarget:self action:@selector(btnAction:) forControlEvents:UIControlEventTouchUpInside];
        [self.boxView addSubview:_btn];
        
        UIView *line = [UIView new];
        line.backgroundColor = GCColorFromString(@"#EEEEEF");
        [_btn addSubview:line];
        
        [_btn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.left.right.equalTo(self.boxView);
            make.height.mas_equalTo(41);
        }];
        
        [line mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.left.right.equalTo(_btn);
            make.height.mas_equalTo(0.5);
        }];
        
    }
    return _btn;
}

#pragma mark -

- (void)btnAction:(UIButton *)sender {
    if ([self.delegate respondsToSelector:@selector(didSelectedBoxViewOnMessageCell:)]) {
        [self.delegate didSelectedBoxViewOnMessageCell:self];
    }
}

@end
