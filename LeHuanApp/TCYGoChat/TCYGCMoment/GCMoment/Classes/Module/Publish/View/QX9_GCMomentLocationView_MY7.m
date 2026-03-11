//
//  GCMomentLocationView.m
//  Pods
//
//  Created by HuanZheng on 2022/2/13.
//

#import "QX9_GCMomentLocationView_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCMomentLocationView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 6;
        self.layer.borderColor = [UIColor colorWithHexString:@"#DBDBDD"].CGColor;
        self.layer.borderWidth = 0.5;
        [self addSubview:self.iconView];
        [self addSubview:self.textLabel];
        [self addSubview:self.cleanBtn];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(5);
            make.centerY.mas_equalTo(0);
            make.size.mas_equalTo(CGSizeMake(22, 22));
        }];
        [self.textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.iconView.mas_right).offset(2);
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-8);
        }];
        [self.cleanBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.textLabel.mas_right).offset(0);
            make.size.mas_equalTo(CGSizeMake(24, 24));
        }];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self addGestureRecognizer:tapGesture];
    }
    return self;
}

/// 更新数据
- (void)updateViewWithText:(NSString *)text isSelected:(BOOL)isSelected {
    self.textLabel.text = text;
    self.iconView.image = [GCMomentModuleService imageNamed:isSelected ? @"moment_icon_location_selected" : @"moment_icon_location_normal"];
    CGFloat right = isSelected ? 24 : 8;
    [self.textLabel mas_updateConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-right);
    }];
    self.cleanBtn.hidden = !isSelected;
    
}

/// 清除位置内容事件
- (void)cleanAction {
    [self updateViewWithText:@"添加位置" isSelected:NO];
    !self.didCleanHandler ?: self.didCleanHandler();
}

/// 点击事件
- (void)tapAction {
    !self.didClickHandler ?: self.didClickHandler();
}

#pragma mark - Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.image = [GCMomentModuleService imageNamed:@"moment_icon_location_normal"];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.font = GCFont_Regular(12);
        _textLabel.textColor = GCColor_Text1;
        _textLabel.text = @"添加位置";
        _textLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _textLabel;
}

- (UIButton *)cleanBtn {
    if (!_cleanBtn) {
        _cleanBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cleanBtn setImage:[GCMomentModuleService imageNamed:@"moment_icon_close_gray"] forState:UIControlStateNormal];
        [_cleanBtn setImageEdgeInsets:UIEdgeInsetsMake(6, 6, 6, 6)];
        [_cleanBtn addTarget:self action:@selector(cleanAction) forControlEvents:UIControlEventTouchUpInside];
        _cleanBtn.hidden = YES;
    }
    return _cleanBtn;
}

@end
