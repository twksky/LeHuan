//
//  MWAlerterSheetView.m
//  MWAlerter
//
//  Created by apple on 2022/1/21.
//

#import "MWAlerterSheetView.h"
#import <Masonry/Masonry.h>

@implementation MWAlerterSheetView

#pragma mark - 构造
- (instancetype)initWithMaker:(MWAlerterMaker *)maker {
    MWAlerterStyle *style = maker.style;
    if (self = [super initWithFrame:(CGRectMake(style.margin.left, UIScreen.mainScreen.bounds.size.height, UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right, 200))]) {
        
        _style = style;
        self.backgroundColor = style.contentBackgroundColor;
        
        CGFloat width = UIScreen.mainScreen.bounds.size.width - style.margin.left - style.margin.right;
        CGFloat title_W = width - style.contentMargin.left - style.contentMargin.right;
        CGFloat msg_W = width - style.contentMargin.left - style.contentMargin.right;
        CGFloat title_H, msg_H, leftBtn_W, rightBtn_W;
        title_H = msg_H = leftBtn_W = rightBtn_W = 0;
        
        // 内容
        if ([style.items isKindOfClass:NSArray.class]) {
            // 列表内容
            [self addSubview:self.tableView];
        } else if ([style.items isKindOfClass:UIView.class]) {
            // 自定义视图
            [self addSubview:style.items];
        } else {
            NSLog(@"-------------------------- MWAlerterSheetStyle错误：items = %@ --------------------------", style.items);
            return nil;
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
            if ([style.leftTitle length]) {
                [self.leftBtn setTitle:style.leftTitle forState:(UIControlStateNormal)];
                leftBtn_W = [style.leftTitle boundingRectWithSize:(CGSizeMake(MAXFLOAT, style.btn_H)) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : style.titleFont} context:nil].size.width + 22;
            }
        } else if ([style.leftTitle isKindOfClass:NSAttributedString.class]) {
            if ([style.leftTitle length]) {
                [self.leftBtn setTitle:@"" forState:(UIControlStateNormal)];
                self.leftBtn.titleLabel.attributedText = style.leftTitle;
                leftBtn_W = [style.leftTitle boundingRectWithSize:CGSizeMake(MAXFLOAT, style.btn_H) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size.width + 22;
            }
        } else if ([style.leftTitle isKindOfClass:UIImage.class]) {
            UIImage *image = style.leftTitle;
            [self.leftBtn setImage:image forState:(UIControlStateNormal)];
            leftBtn_W = image.size.width;
        }
        
        // 右边按钮
        if ([style.rightTitle isKindOfClass:NSString.class]) {
            if ([style.rightTitle length]) {
                [self.rightBtn setTitle:style.rightTitle forState:(UIControlStateNormal)];
                rightBtn_W = [style.rightTitle boundingRectWithSize:(CGSizeMake(MAXFLOAT, style.btn_H)) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading attributes:@{NSFontAttributeName : style.titleFont} context:nil].size.width + 22;
            }
        } else if ([style.rightTitle isKindOfClass:NSAttributedString.class]) {
            if ([style.rightTitle length]) {
                [self.rightBtn setTitle:@"" forState:(UIControlStateNormal)];
                self.rightBtn.titleLabel.attributedText = style.rightTitle;
                rightBtn_W = [style.rightTitle boundingRectWithSize:CGSizeMake(MAXFLOAT, style.btn_H) options:NSStringDrawingUsesLineFragmentOrigin | NSStringDrawingUsesFontLeading context:nil].size.width + 22;
            }
        } else if ([style.rightTitle isKindOfClass:UIImage.class]) {
            UIImage *image = style.rightTitle;
            [self.rightBtn setImage:image forState:(UIControlStateNormal)];
            rightBtn_W = image.size.width;
        }
        
        // 底部按钮
        if ([style.bottomTitle isKindOfClass:NSString.class]) {
            if ([style.bottomTitle length]) [self.bottomBtn setTitle:style.bottomTitle forState:(UIControlStateNormal)];
        } else if ([style.bottomTitle isKindOfClass:NSAttributedString.class]) {
            if ([style.bottomTitle length]) {
                [self.bottomBtn setTitle:@"" forState:(UIControlStateNormal)];
                self.bottomBtn.titleLabel.attributedText = style.bottomTitle;
            }
        }
        
        //布局
        // 按钮
        CGFloat btn_Y = style.contentMargin.top;
        if ([_style.leftTitle isKindOfClass:UIImage.class]) {
            _leftBtn.frame = CGRectMake(0, btn_Y, leftBtn_W + style.contentMargin.left * 2, style.btn_H);
        } else {
            _leftBtn.frame = CGRectMake(style.contentMargin.left, btn_Y, leftBtn_W, style.btn_H);
        }
        if ([_style.rightTitle isKindOfClass:UIImage.class]) {
            _rightBtn.frame = CGRectMake(self.frame.size.width - style.contentMargin.right * 2 - rightBtn_W, btn_Y, rightBtn_W + style.contentMargin.right * 2, style.btn_H);
        } else {
            _rightBtn.frame = CGRectMake(self.frame.size.width - style.contentMargin.right - rightBtn_W, btn_Y, rightBtn_W, style.btn_H);
        }
        
        // 文本
        if (_style.titleAlignment == NSTextAlignmentCenter) {
            CGFloat maxBtn_W = fmax(leftBtn_W, rightBtn_W);
            if (maxBtn_W > 0) {
                title_W = title_W - maxBtn_W * 2 - 15;
                msg_W = msg_W - maxBtn_W * 2 - 15;
            }
            _titleLb.frame = CGRectMake((self.frame.size.width - title_W)/2, style.contentMargin.top, title_W, title_H);
            CGFloat msg_Y = _titleLb ? CGRectGetMaxY(_titleLb.frame) + style.title_space_msg : style.contentMargin.top;
            _msgLb.frame = CGRectMake((self.frame.size.width - msg_W)/2, msg_Y, msg_W, msg_H);
        } else {
            title_W = title_W - leftBtn_W - rightBtn_W - 15;
            msg_W = msg_W - leftBtn_W - rightBtn_W - 15;
            _titleLb.frame = CGRectMake(_leftBtn ? CGRectGetMaxX(_leftBtn.frame) + 10 : _style.contentMargin.left, style.contentMargin.top, title_W, title_H);
            CGFloat msg_Y = _titleLb ? CGRectGetMaxY(_titleLb.frame) + style.title_space_msg : style.contentMargin.top;
            _msgLb.frame = CGRectMake(_leftBtn ? CGRectGetMaxX(_leftBtn.frame) + 10 : _style.contentMargin.left, msg_Y, msg_W, msg_H);
        }

        UILabel *lb = _titleLb ?: _msgLb;
        // 设置按钮和文本对齐
        if (lb) {
            {
                CGRect frame = _leftBtn.frame;
                frame.origin.y = CGRectGetMidY(lb.frame) - style.btn_H/2.0;
                _leftBtn.frame = frame;
            }
            {
                CGRect frame = _rightBtn.frame;
                frame.origin.y = CGRectGetMidY(lb.frame) - style.btn_H/2.0;
                _rightBtn.frame = frame;
            }
        }
        // tableView
        UIView *dependView = _msgLb ?: _titleLb;
        if (_tableView) {
            CGFloat items_H = [(NSArray *)style.items count] * style.item_H;
            CGFloat max_H = UIScreen.mainScreen.bounds.size.height - style.margin.top - style.margin.bottom - 200;
            if (items_H > max_H) {
                items_H = max_H;
                _tableView.scrollEnabled = YES;
            }
            CGFloat items_X = style.contentMargin.left + style.itemMargin.left;
            CGFloat items_Y = dependView ? CGRectGetMaxY(dependView.frame) + style.itemMargin.top : style.contentMargin.top;
            _tableView.frame = CGRectMake(items_X, items_Y, self.frame.size.width - items_X - style.contentMargin.right - style.itemMargin.right, items_H);
        } else {
            UIView *customView = style.items;
            CGRect frame = customView.frame;
            if (frame.size.width > 0) {
                frame.origin.x = (self.frame.size.width - frame.size.width)/2.0;
            } else {
                frame.size.width = self.frame.size.width - style.contentMargin.left - style.contentMargin.right - style.contentMargin.left - style.contentMargin.right;
                frame.origin.x = (self.frame.size.width - frame.size.width)/2.0;
            }
            if (frame.size.height > 0) {
                frame.size.height = fmin(frame.size.height, UIScreen.mainScreen.bounds.size.height - style.margin.top - style.margin.bottom - 100);
            } else {
                frame.size.height = 120;
            }
            if (dependView) {
                frame.origin.y = CGRectGetMaxY(dependView.frame) + style.itemMargin.top;
            } else {
                frame.origin.y = style.contentMargin.top;
            }
            
            customView.frame = frame;
        }
        dependView = _tableView ?: style.items;
        if (_bottomBtn) {
            _bottomBtn.frame = CGRectMake(_style.contentMargin.left, CGRectGetMaxY(dependView.frame) + style.itemMargin.bottom, self.frame.size.width - _style.contentMargin.left - _style.contentMargin.right, _style.bottomBtn_H);
            dependView = _bottomBtn;
        }
        CGRect sheetFrame = self.frame;
        sheetFrame.size.height = CGRectGetMaxY(dependView.frame) + style.contentMargin.bottom;
        self.frame = sheetFrame;
        
    }
    return self;
}


#pragma mark - Getter
/// tableView
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:CGRectMake(0, 53, UIScreen.mainScreen.bounds.size.width - self.style.margin.left - self.style.margin.right, 100) style:(UITableViewStylePlain)];
        _tableView.delegate = self;
        _tableView.dataSource = self;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = UIView.new;
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.scrollEnabled = NO;
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
    }
    return _tableView;
}

/// 底部按钮
- (UIButton *)bottomBtn {
    if (!_bottomBtn) {
        _bottomBtn = [[UIButton alloc] initWithFrame:CGRectMake(_style.contentMargin.left, self.frame.size.height - _style.contentMargin.bottom - _style.bottomBtn_H, self.frame.size.width - _style.contentMargin.left - _style.contentMargin.right, _style.bottomBtn_H)];
        [_bottomBtn setTitleColor:_style.bottomTitleColor forState:(UIControlStateNormal)];
        _bottomBtn.titleLabel.font = _style.bottomTitleFont;
        _bottomBtn.backgroundColor = _style.bottomBackgroundColor;
        [_bottomBtn addTarget:self action:@selector(bottomBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        if (_style.bottomBtnCornerRadius) {
            _bottomBtn.layer.cornerRadius = _style.bottomBtnCornerRadius;
            _bottomBtn.layer.masksToBounds = YES;
        }
        [self addSubview:_bottomBtn];
    }
    return _bottomBtn;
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
        if (_style.leftCornerRadius > 0) {
            _leftBtn.layer.cornerRadius = _style.leftCornerRadius;
            _leftBtn.layer.masksToBounds = YES;
        }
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
        if (_style.rightCornerRadius > 0) {
            _rightBtn.layer.cornerRadius = _style.rightCornerRadius;
            _rightBtn.layer.masksToBounds = YES;
        }
        [self addSubview:_rightBtn];
    }
    return _rightBtn;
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

- (void)bottomBtnAction {
    if ([self.delegate respondsToSelector:@selector(bottomBtnActionOnAlertView:)]) {
        [self.delegate bottomBtnActionOnAlertView:self];
    }
}


#pragma mark - UITableViewDelegate
- (NSInteger)tableView:(UITableView *)tableView numberOfRowsInSection:(NSInteger)section {
    return [(NSArray *)_style.items count];
}

- (UITableViewCell *)tableView:(UITableView *)tableView cellForRowAtIndexPath:(NSIndexPath *)indexPath {
    UITableViewCell *cell = [tableView dequeueReusableCellWithIdentifier:@"MWAlerterTableViewCell"];
    if (!cell) {
        cell = [[UITableViewCell alloc] initWithStyle:(UITableViewCellStyleDefault) reuseIdentifier:@"MWAlerterTableViewCell"];
        cell.textLabel.textColor = _style.itemColor;
        cell.selectionStyle = UITableViewCellSelectionStyleNone;
        cell.textLabel.textAlignment = NSTextAlignmentCenter;
        cell.textLabel.font = _style.itemFont;
        [cell.textLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.center.offset(0);
        }];
    }
    id content = ((NSArray *)_style.items)[indexPath.row];
    if ([content isKindOfClass:NSString.class]) {
        cell.textLabel.text = content;
    } else if ([content isKindOfClass:NSAttributedString.class]) {
        cell.textLabel.attributedText = content;
    } else {
        cell.textLabel.text = @"";
    }
    return cell;
}

- (void)tableView:(UITableView *)tableView didSelectRowAtIndexPath:(NSIndexPath *)indexPath  {
    [tableView deselectRowAtIndexPath:indexPath animated:YES];
    if ([self.delegate respondsToSelector:@selector(alertView:didSelectItemAtIndex:)]) {
        [self.delegate alertView:self didSelectItemAtIndex:indexPath.row];
    }
}

- (CGFloat)tableView:(UITableView *)tableView heightForRowAtIndexPath:(NSIndexPath *)indexPath {
    return self.style.item_H;
}

- (UIView *)tableView:(UITableView *)tableView viewForHeaderInSection:(NSInteger)section {
    return UIView.new;
}
- (CGFloat)tableView:(UITableView *)tableView heightForHeaderInSection:(NSInteger)section {
    return 0.001;
}

- (CGFloat)tableView:(UITableView *)tableView heightForFooterInSection:(NSInteger)section {
    return 0.001;
}


@end

