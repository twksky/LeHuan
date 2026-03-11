//
//  MWAlerterNormalView.m
//  MWAlerter
//
//  Created by apple on 2022/1/20.
//

#import "MWAlerterNormalView.h"
#import "MWAlerterStyle.h"
#import <Masonry/Masonry.h>

@implementation MWAlerterNormalView

#pragma mark - 生命周期
- (instancetype)initWithMaker:(MWAlerterMaker *)maker {
    MWAlerterStyle *style = maker.style;
    if (self = [super initWithFrame:CGRectMake(style.margin.left, UIScreen.mainScreen.bounds.size.height, UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right, 200)]) {
        self.maker = maker;
        _style = style;
        self.backgroundColor = style.contentBackgroundColor;
        if (style.cornerRadius > 0 ) {
            self.layer.cornerRadius = style.cornerRadius;
            self.layer.masksToBounds = YES;
        }
        
        MWAlerterSupplementItem *topItem;
        MWAlerterSupplementItem *belowTitleItem;
        MWAlerterSupplementItem *belowMsgItem;
        for (MWAlerterSupplementItem *item in maker.supplementItems) {
            switch (item.position) {
                case MWAlerterSupplementPositionTop:
                    if (item.content) topItem = item;
                    break;
                case MWAlerterSupplementPositionBelowTitle:
                    if (item.content) belowTitleItem = item;
                    break;
                case MWAlerterSupplementPositionBelowMsg:
                    if (item.content) belowMsgItem = item;
                    break;
                default:
                    break;
            }
            if (item.action) {
                item.content.userInteractionEnabled = YES;
                [item.content addGestureRecognizer:[[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(supplementAction:)]];
            }
        }

        // 图片
        if (style.image) {
            self.imageView.image = style.image;
        }
        
        // X按钮
        if (style.dismissBtnStyle != MWAlerterDismissBtnStyleDisable) {
            [self.dismissBtn setImage:style.dismissImage forState:(UIControlStateNormal)];
        }
        
        // 标题
        if ([style.title isKindOfClass:NSString.class]) {
            if ([style.title length]) self.titleLb.text = style.title;
        } else if ([style.title isKindOfClass:NSAttributedString.class]) {
            if ([style.title length]) self.titleLb.attributedText = style.title;
        } else if ([style.title isKindOfClass:UIView.class]) {
            _titleLb = style.title;
            [self addSubview:_titleLb];
        }

        // 副标题
        if ([style.msg isKindOfClass:NSString.class]) {
            if ([style.msg length]) self.msgLb.text = style.msg;
        } else if ([style.msg isKindOfClass:NSAttributedString.class]) {
            if ([style.msg length]) self.msgLb.attributedText = style.msg;
        } else if ([style.msg isKindOfClass:UIView.class]) {
            _msgLb = style.msg;
            [self addSubview:_msgLb];
        }
        
        // 标题都是空的，不弹窗
        if (!_titleLb && !_msgLb) {
            NSLog(@"-------------------------- MWAlerterNormalStyle错误：title = %@, msg = %@ --------------------------", style.title, style.msg);
            return nil;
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
        
        // 按钮标题都是空的，不弹窗
        if (!_leftBtn && !_rightBtn) {
            NSLog(@"-------------------------- MWAlerterNormalStyle错误：leftBtnTitle = %@, rightBtnTitle = %@ --------------------------", style.leftTitle, style.rightTitle);
            return nil;
        }

        // 布局
        MWAlerterSupplementItem *dependencyItem;
        CGFloat width = UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right;
        CGFloat title_W = width - style.contentMargin.left - style.contentMargin.right;
        CGFloat msg_W = width - style.contentMargin.left - style.contentMargin.right;
        CGFloat img_Y = style.contentMargin.top + style.image_space_top;
        CGSize imageSize = CGSizeEqualToSize(style.imageSize, CGSizeZero) ? style.image.size : style.imageSize;
        // 顶部
        if (topItem) {
            dependencyItem = topItem;
            [self addSubview:dependencyItem.content];
            dependencyItem.content.frame = [self frameForSupplement:dependencyItem y:0 width:width];
            [dependencyItem.content mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.centerX.offset(0);
                make.top.offset(dependencyItem.content.frame.origin.y);
                make.width.offset(dependencyItem.content.frame.size.width);
                make.height.offset(dependencyItem.content.frame.size.height);
            }];
        }
        // 图片
        if (_imageView) {
            _imageView.frame = CGRectMake((width - imageSize.width)/2, img_Y, imageSize.width, imageSize.height);
            [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.centerX.offset(0);
                make.top.offset(img_Y);
                make.width.offset(imageSize.width);
                make.height.offset(imageSize.height);
            }];
            dependencyItem = [MWAlerterSupplementItem supplementWithContent:_imageView position:(MWAlerterSupplementPositionTop) action:nil];
            dependencyItem.margin = UIEdgeInsetsMake(img_Y, 0, style.image_space_title, 0);
        }

        // 标题
        if (_titleLb) {
            _titleLb.frame = CGRectMake(style.contentMargin.left, dependencyItem ? (CGRectGetMaxY(dependencyItem.content.frame) + dependencyItem.margin.bottom) : style.contentMargin.top, title_W, 22);
            [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.left.offset(style.contentMargin.left);
                make.right.offset(-style.contentMargin.right);
                if (dependencyItem) {
                    make.top.equalTo(dependencyItem.content.mas_bottom).offset(dependencyItem.margin.bottom);
                } else {
                    make.top.offset(style.contentMargin.top);
                }
            }];
            dependencyItem = [MWAlerterSupplementItem supplementWithContent:_titleLb position:(MWAlerterSupplementPositionTitle) action:nil];
            dependencyItem.margin = UIEdgeInsetsMake(0, 0, style.title_space_msg, 0);
        }
        // 标题下方Item
        if (belowTitleItem) {
            [self addSubview:belowTitleItem.content];
            belowTitleItem.content.frame = [self frameForSupplement:belowTitleItem y:0 width:width];
            [belowTitleItem.content mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.centerX.offset(0);
                make.width.offset(belowTitleItem.content.frame.size.width);
                make.height.offset(belowTitleItem.content.frame.size.height);
                if (dependencyItem) {
                    make.top.equalTo(dependencyItem.content.mas_bottom).offset(belowTitleItem.margin.top);
                } else {
                    make.top.offset(style.contentMargin.top);
                }
            }];
            dependencyItem = belowTitleItem;
        }
        // msg
        if (_msgLb) {
            _msgLb.frame = CGRectMake(style.contentMargin.left, CGRectGetMaxY(dependencyItem.content.frame) + style.title_space_msg, msg_W, 22);
            [_msgLb mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.left.offset(style.contentMargin.left);
                make.right.offset(-style.contentMargin.right);
                if (dependencyItem) {
                    make.top.equalTo(dependencyItem.content.mas_bottom).offset(dependencyItem.margin.bottom);
                } else {
                    make.top.offset(style.contentMargin.top);
                }
            }];
            dependencyItem = [MWAlerterSupplementItem supplementWithContent:_msgLb position:(MWAlerterSupplementPositionMsg) action:nil];
            dependencyItem.margin = UIEdgeInsetsMake(0, 0, style.title_space_msg, 0);
        }
        // msg下方Item
        if (belowMsgItem) {
            [self addSubview:belowMsgItem.content];
            belowMsgItem.content.frame = [self frameForSupplement:belowMsgItem y:0 width:width];
            [belowMsgItem.content mas_makeConstraints:^(MASConstraintMaker *make) {
                
                make.centerX.offset(0);
                make.width.offset(belowMsgItem.content.frame.size.width);
                make.height.offset(belowMsgItem.content.frame.size.height);
                if (dependencyItem) {
                    make.top.equalTo(dependencyItem.content.mas_bottom).offset(belowMsgItem.margin.top);
                } else {
                    make.top.offset(style.contentMargin.top);
                }
            }];
            dependencyItem = belowMsgItem;
        }
        
        if(style.dismissBtnStyle == MWAlerterDismissBtnStyleRightTop){
            [_dismissBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.left.top.offset(0);
                make.width.offset(style.dismissImage.size.width + style.contentMargin.right );
                make.height.offset(style.dismissImage.size.height + style.contentMargin.top );
            }];
        }else{
            [_dismissBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                make.right.top.offset(0);
                make.width.offset(style.dismissImage.size.width + style.contentMargin.right );
                make.height.offset(style.dismissImage.size.height + style.contentMargin.top );
            }];
        }
        // dismissBtn
        
        
        UIView *dependView = dependencyItem.content;
        if (style.btnAxis == MWAlerterBtnConstraintAxisHorizontal) {
            // 按钮水平布局
            if (_leftBtn && _rightBtn) {
                // 有两个按钮
                CGFloat btn_W = style.btn_W > 0 ? style.btn_W : (width - style.contentMargin.left - style.contentMargin.right - style.btn_space)/2.0;
                _leftBtn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                _rightBtn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                [_leftBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.left.offset(style.contentMargin.left);
                    make.bottom.offset(-style.contentMargin.bottom);
                    make.width.offset(btn_W);
                    make.top.equalTo(dependView.mas_bottom).offset(style.btn_top);
                    make.height.offset(style.btn_H);
                }];
                [_rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.right.offset(-style.contentMargin.right);
                    make.width.top.height.equalTo(_leftBtn);
                }];
            } else {
                // 只有一个按钮
                CGFloat btn_W = style.btn_W > 0 ? style.btn_W : (width - style.contentMargin.left - style.contentMargin.right);
                UIButton *btn = _leftBtn ?: _rightBtn;
                btn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.centerX.offset(0);
                    make.bottom.offset(-style.contentMargin.bottom);
                    make.width.offset(btn_W);
                    make.height.offset(style.btn_H);
                    make.top.equalTo(dependView.mas_bottom).offset(style.btn_top);
                }];
            }
        } else {
            // 按钮纵向布局
            CGFloat btn_W = style.btn_W > 0 ? style.btn_W : (width - style.contentMargin.left - style.contentMargin.right);
            if (_leftBtn && _rightBtn) {
                // 两个按钮
                _leftBtn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                _rightBtn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                UIButton *topBtn, *bottomBtn;
                if (style.btnAxis == MWAlerterBtnConstraintAxisVerticalLeft) {
                    topBtn = _leftBtn;
                    bottomBtn = _rightBtn;
                } else {
                    topBtn = _rightBtn;
                    bottomBtn = _leftBtn;
                }
                [topBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    
                    make.centerX.offset(0);
                    make.width.offset(btn_W);
                    make.top.equalTo(dependView.mas_bottom).offset(style.btn_top);
                    make.height.offset(style.btn_H);
                }];
                [bottomBtn mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.top.equalTo(topBtn.mas_bottom).offset(style.btn_space);
                    make.left.width.height.equalTo(topBtn);
                    make.bottom.offset(-style.contentMargin.bottom);
                }];
            }
            else {
                // 只有一个按钮
                UIButton *btn = _leftBtn ?: _rightBtn;
                btn.frame = CGRectMake(0, 0, btn_W, style.btn_H);
                [btn mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.centerX.offset(0);
                    make.width.offset(btn_W);
                    make.top.equalTo(dependView.mas_bottom).offset(style.btn_top);
                    make.height.offset(style.btn_H);
                    make.bottom.offset(-style.contentMargin.bottom);
                }];
            }
        }
    }
    return self;
}

/// dealloc
//- (void)dealloc {
//    LHLog(@"-------------------------- 释放：%@ --------------------------", self);
//}


#pragma mark - Getter
- (UIButton *)dismissBtn {
    if (!_dismissBtn) {
        _dismissBtn = [UIButton new];
        [_dismissBtn addTarget:self action:@selector(dismissBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_dismissBtn];
        
    }
    return _dismissBtn;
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

- (void)supplementAction:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(supplementActionOnAlertView:item:)]) {
        for (MWAlerterSupplementItem *item in self.maker.supplementItems) {
            if (item.content == tap.view) {
                [self.delegate supplementActionOnAlertView:self item:item];
                return;
            }
        }
    }
}


@end
