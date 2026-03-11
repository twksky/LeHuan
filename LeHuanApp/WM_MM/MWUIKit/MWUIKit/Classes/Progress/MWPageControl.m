//
//  MWPageControl.m
//  MWUIKit
//
//  Created by apple on 2022/7/29.
//

#import "MWPageControl.h"
#import <Masonry/Masonry.h>

@interface MWPageControl ()

/** 样式 */
@property (nonatomic, assign) MWPageControlStyle style;

/** 背景容器 */
@property (nonatomic, strong) UIView            *contentView;

/** 滚动条 */
@property (nonatomic, strong) UIView            *scrollBar;

@end


@implementation MWPageControl

/// 构造方法
+ (instancetype)pageControlWithStyle:(MWPageControlStyle)style {
    MWPageControl *pageControl = MWPageControl.new;
    pageControl.style = style;
    pageControl.color = [UIColor.whiteColor colorWithAlphaComponent:0.4];
    pageControl.selectedColor = UIColor.whiteColor;
    pageControl.style = style;
    return pageControl;
}

- (void)layoutSubviews {
    [super layoutSubviews];
    [self scrollToIndex:self.index animated:NO];
}


#pragma mark - Getter
/// 容器
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = UIView.new;
        _contentView.backgroundColor = self.color;
        _contentView.layer.cornerRadius = 1;
        _contentView.layer.masksToBounds = YES;
        [self addSubview:_contentView];
        [_contentView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _contentView;
}

- (UIView *)scrollBar {
    if (!_scrollBar) {
        _scrollBar = UIView.new;
        _scrollBar.backgroundColor = self.selectedColor;
        _scrollBar.layer.cornerRadius = 1;
        _scrollBar.layer.masksToBounds = YES;
        [self.contentView addSubview:_scrollBar];
    }
    return _scrollBar;
}

#pragma mark - Setter
- (void)setCount:(int64_t)count {
    if (_count != count) {
        _count = count;
        [self reload];
    }
}

- (void)setIndex:(int64_t)index {
    if (_index != index) {
        _index = index;
        [self scrollToIndex:index animated:YES];
    }
}

- (void)setCornerRadius:(CGFloat)cornerRadius {
    if (_cornerRadius != cornerRadius) {
        _cornerRadius = cornerRadius;
        self.contentView.layer.cornerRadius = cornerRadius;
        self.contentView.layer.masksToBounds = YES;
        self.scrollBar.layer.cornerRadius = cornerRadius;
        self.scrollBar.layer.masksToBounds = YES;
    }
}


#pragma mark - UI
/// 刷新
- (void)reload {
    if (self.count == 0) {
        return;
    }
    CGFloat width = self.frame.size.width / self.count;
    self.scrollBar.frame = CGRectMake(0, 0, width, self.frame.size.height);
}

/// 滚动到指定位置
- (void)scrollToIndex:(int64_t)index animated:(BOOL)animated {
    if (self.count == 0) {
        return;
    }
    if (index >= self.count) index = self.count - 1;
    if (index < 0) index = 0;
    CGFloat width = self.frame.size.width / self.count;
    if (animated) {
        [UIView animateWithDuration:0.25 animations:^{
            self.scrollBar.frame = CGRectMake(width * index, 0, width, self.frame.size.height);
        }];
    } else {
        self.scrollBar.frame = CGRectMake(width * index, 0, width, self.frame.size.height);
    }
}


@end
