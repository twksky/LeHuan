//
//  MWNavigationView.m
//  MWUIKit
//
//  Created by apple on 2022/1/12.
//

#import "MWNavigationView.h"
#import <Masonry/Masonry.h>

@interface MWNavigationView ()

/** 分割线 */
@property (nonatomic, strong) UIView            *lineView;

@end

@implementation MWNavigationView

- (void)setShowLine:(BOOL)showLine {
    if (_showLine != showLine) {
        _showLine = showLine;
        if (showLine) {
            self.lineView.hidden = NO;
        } else {
            _lineView.hidden = YES;
        }
    }
}

static UIColor *_lineColor;
+ (void)setLineColor:(UIColor *)lineColor {
    _lineColor = lineColor;
}
+ (UIColor *)lineColor {
    return _lineColor ?: [UIColor colorWithRed:(238)/255.0 green:(238)/255.0 blue:(238)/255.0 alpha:(1)];
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] initWithFrame:(CGRectMake(0, UIApplication.sharedApplication.statusBarFrame.size.height + 44.f - 0.5, [[UIScreen mainScreen] bounds].size.width, 0.5))];
        _lineView.backgroundColor = MWNavigationView.lineColor;
        [self addSubview:_lineView];
        [_lineView mas_makeConstraints:^(MASConstraintMaker *make) {

            make.left.right.bottom.offset(0);
            make.height.offset(0.5);
        }];
    }
    return _lineView;
}


@end
