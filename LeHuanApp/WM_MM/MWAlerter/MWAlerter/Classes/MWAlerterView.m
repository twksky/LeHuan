//
//  MWAlerterView.m
//  MWAlerter
//
//  Created by apple on 2022/4/22.
//

#import "MWAlerterView.h"

@implementation MWAlerterView

/// 初始化
- (instancetype)initWithStyle:(MWAlerterStyle *)style {
    if (self = [super init]) {
        _style = style;
    }
    return self;
}

- (instancetype)initWithMaker:(MWAlerterMaker *)maker {
    if (self = [super init]) {
        _maker = maker;
        _style = maker.style;
    }
    return self;
}

/// 更新
- (void)update {
    
    // 标题
    if (_titleLb) {
        if ([_style.title isKindOfClass:NSString.class]) {
            self.titleLb.text = _style.title;
        } else if ([_style.title isKindOfClass:NSAttributedString.class]) {
            self.titleLb.attributedText = _style.title;
        } else if ([_style.title isKindOfClass:UIView.class]) {
            self.titleLb = _style.title;
            [self addSubview:self.titleLb];
        }
    }

    // 副标题
    if (_msgLb) {
        if ([_style.msg isKindOfClass:NSString.class]) {
            self.msgLb.text = _style.msg;
        } else if ([_style.msg isKindOfClass:NSAttributedString.class]) {
            self.msgLb.attributedText = _style.msg;
        } else if ([_style.msg isKindOfClass:UIView.class]) {
            self.msgLb = _style.msg;
            [self addSubview:self.msgLb];
        }
    }

    // 左边按钮
    if (_leftBtn) {
        if ([_style.leftTitle isKindOfClass:NSString.class]) {
            [self.leftBtn setTitle:_style.leftTitle forState:(UIControlStateNormal)];
        } else if ([_style.leftTitle isKindOfClass:NSAttributedString.class]) {
            [self.leftBtn setTitle:@"" forState:(UIControlStateNormal)];
            self.leftBtn.titleLabel.attributedText = _style.leftTitle;
        } else if ([_style.leftTitle isKindOfClass:UIImage.class]) {
            UIImage *image = _style.leftTitle;
            [self.leftBtn setImage:image forState:(UIControlStateNormal)];
        }
    }
    
    // 右边按钮
    if (_rightBtn) {
        if ([_style.rightTitle isKindOfClass:NSString.class]) {
            [self.rightBtn setTitle:_style.rightTitle forState:(UIControlStateNormal)];
        } else if ([_style.rightTitle isKindOfClass:NSAttributedString.class]) {
            [self.rightBtn setTitle:@"" forState:(UIControlStateNormal)];
            self.rightBtn.titleLabel.attributedText = _style.rightTitle;
        } else if ([_style.rightTitle isKindOfClass:UIImage.class]) {
            UIImage *image = _style.rightTitle;
            [self.rightBtn setImage:image forState:(UIControlStateNormal)];
        }
    }
    
    // 图片
    if (_imageView) {
        self.imageView.image = _style.image;
    }
}


#pragma mark - Getter
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = UIImageView.new;
        [self addSubview:_imageView];
    }
    return _imageView;
}

- (UILabel *)titleLb {
    if (!_titleLb) {
        _titleLb = UILabel.new;
        [_titleLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisVertical)];
        _titleLb.textAlignment = _style.titleAlignment;
        _titleLb.numberOfLines = 0;
        _titleLb.textColor = _style.titleColor;
        _titleLb.font = _style.titleFont;
        [self addSubview:_titleLb];
    }
    return _titleLb;
}

- (UILabel *)msgLb {
    if (!_msgLb) {
        _msgLb = UILabel.new;
        [_msgLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisVertical)];
        _msgLb.textAlignment = _style.msgAlignment;
        _msgLb.numberOfLines = 0;
        _msgLb.textColor = _style.msgColor;
        _msgLb.font = _style.msgFont;
        [self addSubview:_msgLb];
    }
    return _msgLb;
}

- (UIButton *)leftBtn {
    if (!_leftBtn) {
        _leftBtn = [UIButton new];
        [_leftBtn setTitleColor:_style.leftTitleColor forState:(UIControlStateNormal)];
        _leftBtn.titleLabel.font = _style.leftTitleFont;
        _leftBtn.backgroundColor = _style.leftBackgroundColor;
        [_leftBtn addTarget:self action:@selector(leftBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_leftBtn];
    }
    return _leftBtn;
}

- (UIButton *)rightBtn {
    if (!_rightBtn) {
        _rightBtn = [UIButton new];
        [_rightBtn setTitleColor:_style.rightTitleColor forState:(UIControlStateNormal)];
        _rightBtn.titleLabel.font = _style.rightTitleFont;
        _rightBtn.backgroundColor = _style.rightBackgroundColor;
        [_rightBtn addTarget:self action:@selector(rightBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_rightBtn];
    }
    return _rightBtn;
}

/// 计算自定义视图的frame
- (CGRect)frameForSupplement:(MWAlerterSupplementItem *)item y:(CGFloat)y width:(CGFloat)width {
    UIView *view = item.content;
    CGRect frame = view.frame;
    switch (item.position) {
            // 左上角
        case MWAlerterSupplementPositionLeftTop:
            frame.origin.x = item.margin.left + item.offset.x;
            frame.origin.y = item.margin.top + item.offset.y;
            break;
            
            // 右上角
        case MWAlerterSupplementPositionRightTop:
            frame.origin.x = width - frame.size.width - item.margin.right + item.offset.x;
            frame.origin.y = item.margin.top + item.offset.y;
            break;
            
        default:
            frame.origin.x = (width - frame.size.width)/2 + item.margin.left + item.offset.x;
            frame.origin.y = y + item.margin.top + item.offset.y;
            break;
    }
    return frame;
}

#pragma mark - 按钮事件
- (void)leftBtnAction {}
- (void)rightBtnAction {}

@end
