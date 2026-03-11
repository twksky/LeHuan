//
//  MWAlerterSheetNormalView.m
//  MWAlerter
//
//  Created by apple on 2022/4/21.
//

#import "MWAlerterSheetNormalView.h"
#import "MWAlerterStyle.h"
#import <Masonry/Masonry.h>

@implementation MWAlerterSheetNormalView

#pragma mark - 生命周期
- (instancetype)initWithMaker:(MWAlerterMaker *)maker {
    MWAlerterStyle *style = maker.style;
    CGFloat width = UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right;
    CGRect frame = CGRectMake(style.margin.left, UIScreen.mainScreen.bounds.size.height, width, 188);
    if (self = [super initWithFrame:frame]) {
        
        _style = style;
        self.backgroundColor = style.contentBackgroundColor;
        CGFloat title_W = width - style.contentMargin.left - style.contentMargin.right;
        CGFloat msg_W = width - style.contentMargin.left - style.contentMargin.right;
        CGFloat title_H, msg_H, leftBtn_W, rightBtn_W;
        title_H = msg_H = leftBtn_W = rightBtn_W = 0;
        
        // 图片
        if (style.image) {
            self.imageView.image = style.image;
        }
        
        // 标题
        if ([style.title isKindOfClass:NSString.class]) {
            if ([style.title length]) {
                self.titleLb.text = style.title;
                title_H = [self.titleLb.text boundingRectWithSize:(CGSizeMake(title_W, MAXFLOAT)) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : style.titleFont} context:nil].size.height;
            }
        } else if ([style.title isKindOfClass:NSAttributedString.class]) {
            if ([style.title length]) {
                self.titleLb.attributedText = style.title;
                title_H = [self.titleLb.attributedText boundingRectWithSize:CGSizeMake(title_W, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size.height;
            }
        } else if ([style.title isKindOfClass:UIView.class]) {
            _titleLb = style.title;
            [self addSubview:_titleLb];
            // 如果是自定义Label
            Class class = NSClassFromString(@"YYLabel");
            if ([style.title isKindOfClass:UILabel.class] || (class && [style.title isKindOfClass:class])) {
                NSString *title = [style.title performSelector:@selector(text)];
                if ([title length]) {
                    self.titleLb.text = title;
                    title_H = [self.titleLb.text boundingRectWithSize:(CGSizeMake(title_W, MAXFLOAT)) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : style.titleFont} context:nil].size.height;
                } else {
                    NSAttributedString *attributeTitle = [style.title performSelector:@selector(attributedText)];
                    if ([attributeTitle length]) {
                        self.titleLb.attributedText = attributeTitle;
                        title_H = [self.titleLb.attributedText boundingRectWithSize:CGSizeMake(title_W, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size.height;
                    }
                }
            } else {
                title_H = _titleLb.frame.size.height;
            }
        }

        // 副标题
        if ([style.msg isKindOfClass:NSString.class]) {
            if ([style.msg length]) {
                self.msgLb.text = style.msg;
                msg_H = [self.msgLb.text boundingRectWithSize:(CGSizeMake(msg_W, MAXFLOAT)) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : style.msgFont} context:nil].size.height;
            }
        } else if ([style.msg isKindOfClass:NSAttributedString.class]) {
            if ([style.msg length]) {
                self.msgLb.attributedText = style.msg;
                msg_H = [self.msgLb.attributedText boundingRectWithSize:CGSizeMake(msg_W, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size.height;
            }
        } else if ([style.msg isKindOfClass:UIView.class]) {
            _msgLb = style.msg;
            [self addSubview:_msgLb];
            // 如果是自定义Label
            Class class = NSClassFromString(@"YYLabel");
            if ([style.msg isKindOfClass:UILabel.class] || (class && [style.msg isKindOfClass:class])) {
                NSString *title = [style.msg performSelector:@selector(text)];
                if ([title length]) {
                    self.msgLb.text = title;
                    msg_H = [self.msgLb.text boundingRectWithSize:(CGSizeMake(msg_W, MAXFLOAT)) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : style.msgFont} context:nil].size.height;
                } else {
                    NSAttributedString *attributeTitle = [style.msg performSelector:@selector(attributedText)];
                    if ([attributeTitle length]) {
                        self.msgLb.attributedText = attributeTitle;
                        msg_H = [self.msgLb.attributedText boundingRectWithSize:CGSizeMake(msg_W, MAXFLOAT) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size.height;
                    }
                }
            } else {
                msg_H = _msgLb.frame.size.height;
            }
        }

        // 左边按钮
        if ([style.leftTitle isKindOfClass:NSString.class]) {
            if ([style.leftTitle length]) [self.leftBtn setTitle:style.leftTitle forState:(UIControlStateNormal)];
        } else if ([style.leftTitle isKindOfClass:NSAttributedString.class]) {
            if ([style.leftTitle length]) {
                [self.leftBtn setTitle:@"" forState:(UIControlStateNormal)];
                self.leftBtn.titleLabel.attributedText = style.leftTitle;
            }
        } else if ([style.leftTitle isKindOfClass:UIImage.class]) {
            UIImage *image = style.leftTitle;
            [self.leftBtn setImage:image forState:(UIControlStateNormal)];
        }
        if (style.leftCornerRadius > 0) {
            _leftBtn.layer.cornerRadius = style.leftCornerRadius;
            _leftBtn.layer.masksToBounds = YES;
        }
        
        // 右边按钮
        if ([style.rightTitle isKindOfClass:NSString.class]) {
            if ([style.rightTitle length]) [self.rightBtn setTitle:style.rightTitle forState:(UIControlStateNormal)];
        } else if ([style.rightTitle isKindOfClass:NSAttributedString.class]) {
            if ([style.rightTitle length]) {
                [self.rightBtn setTitle:@"" forState:(UIControlStateNormal)];
                self.rightBtn.titleLabel.attributedText = style.rightTitle;
            }
        } else if ([style.rightTitle isKindOfClass:UIImage.class]) {
            UIImage *image = style.rightTitle;
            [self.rightBtn setImage:image forState:(UIControlStateNormal)];
        }
        if (style.rightCornerRadius > 0) {
            _rightBtn.layer.cornerRadius = style.rightCornerRadius;
            _rightBtn.layer.masksToBounds = YES;
        }
        
        // 布局
        UIView *dependView;
        // 图片
        if (_imageView) {
            dependView = _imageView;
            CGFloat img_Y = style.contentMargin.top + style.image_space_top;
            CGSize imageSize = CGSizeEqualToSize(style.imageSize, CGSizeZero) ? style.image.size : style.imageSize;
            _imageView.frame = CGRectMake((UIScreen.mainScreen.bounds.size.width - imageSize.width)/2, img_Y, imageSize.width, imageSize.height);
        }
        // 文本
        _titleLb.frame = CGRectMake(style.contentMargin.left, style.contentMargin.top, title_W, title_H);
        CGFloat msg_Y = _titleLb ? CGRectGetMaxY(_titleLb.frame) + style.title_space_msg : style.contentMargin.top;
        _msgLb.frame = CGRectMake(style.contentMargin.left, msg_Y, msg_W, msg_H);
        if (_msgLb) {
            dependView = _msgLb;
        } else if (_titleLb) {
            dependView = _titleLb;
        }
        // 自定义视图
        if (_style.customView) {
            [self addSubview:_style.customView];
            CGRect frame = _style.customView.frame;
            frame.origin.x = style.itemMargin.left;
            frame.origin.y = CGRectGetMaxY(dependView.frame) + style.itemMargin.top;
            if (frame.size.width > 0 && frame.size.height > 0) {
                _style.customView.frame = frame;
            } else {
                [_style.customView mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.left.offset(frame.origin.x);
                    make.top.offset(frame.origin.y);
                    if (frame.size.width > 0) make.width.offset(frame.size.width);
                    if (frame.size.height > 0) make.height.offset(frame.size.height);
                }];
            }
            dependView = _style.customView;
        }
        // 按钮
        if (_leftBtn && _rightBtn) {
            // 有两个按钮
            CGFloat btn_W = style.btn_W > 0 ? style.btn_W : ((width - style.contentMargin.left - style.contentMargin.right - style.btn_space)/2.0);
            if (CGSizeEqualToSize(dependView.frame.size, CGSizeZero)) {
                _leftBtn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                _rightBtn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                [_leftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.left.offset(style.contentMargin.left);
                    make.width.offset(btn_W);
                    make.top.equalTo(dependView.mas_bottom).offset(style.itemMargin.bottom + style.btn_top);
                    make.height.offset(style.btn_H);
                    make.bottom.offset(-style.contentMargin.bottom);
                }];
                [_rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.right.offset(-style.contentMargin.left);
                    make.width.top.height.bottom.equalTo(_leftBtn);
                }];
            } else {
                _leftBtn.frame = CGRectMake(style.contentMargin.left, CGRectGetMaxY(dependView.frame) + style.itemMargin.bottom + style.btn_top, btn_W, style.btn_H);
                _rightBtn.frame = CGRectMake(CGRectGetMaxX(_leftBtn.frame) + style.btn_space, _leftBtn.frame.origin.y, btn_W, style.btn_H);
            }
            dependView = _leftBtn;
        } else {
            // 只有一个按钮
            UIButton *btn = _leftBtn ?: _rightBtn;
            CGFloat btn_W = style.btn_W > 0 ? style.btn_W : (width - style.contentMargin.left - style.contentMargin.right);
            if (CGSizeEqualToSize(dependView.frame.size, CGSizeZero)) {
                btn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.left.offset(style.contentMargin.left);
                    make.right.offset(-style.contentMargin.left);
                    make.top.equalTo(dependView.mas_bottom).offset(style.itemMargin.bottom + style.btn_top);
                    make.height.offset(style.btn_H);
                    make.bottom.offset(-style.contentMargin.bottom);
                }];
            } else {
                btn.frame = CGRectMake(style.contentMargin.left, CGRectGetMaxY(dependView.frame) + style.itemMargin.bottom + style.btn_top, btn_W, style.btn_H);
            }
            dependView = btn;
        }
        frame.size.height = CGRectGetMaxY(dependView.frame) + style.contentMargin.bottom + style.margin.bottom;
        self.frame = frame;
    }
    return self;
}



#pragma mark - 按钮事件
- (void)leftBtnAction {
    if ([self.delegate respondsToSelector:@selector(leftBtnActionOnAlertView:)]) {
        [self.delegate leftBtnActionOnAlertView:self];
    }
}

- (void)rightBtnAction {
    if ([self.delegate respondsToSelector:@selector(rightBtnActionOnAlertView:)]) {
        [self.delegate rightBtnActionOnAlertView:self];
    }
}

- (void)dismissBtnAction {
    if ([self.delegate respondsToSelector:@selector(dismissBtnActionOnAlertView:)]) {
        [self.delegate dismissBtnActionOnAlertView:self];
    }
}



@end
