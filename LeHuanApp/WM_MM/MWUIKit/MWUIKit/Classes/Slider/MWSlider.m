//
//  MWSlider.m
//  MWUIKit
//
//  Created by apple on 2022/2/28.
//

#import "MWSlider.h"

@interface MWSlider ()

/// 当前值提示标签背景
@property (nonatomic, strong) UIImageView *tipBackgroundImageView;

/// 零点在中间时自定义视图
@property (nonatomic, strong) UIView *trackView;

/// 零点在中间时的中间圆点
@property (nonatomic, strong) UIView *middleCircleView;

/** 记录MinimumTrackTintColor颜色 */
@property (nonatomic, strong) UIColor   *minimumTrackColor;

@end


@implementation MWSlider


-(void)layoutSubviews {
    [super layoutSubviews];
    _middleCircleView.frame = CGRectMake(CGRectGetWidth(_middleCircleView.superview.bounds)/2.0 - 2.5, ceil(CGRectGetHeight(_middleCircleView.superview.frame)/2.0) - 2.5, 5, 5);
}


#pragma mark - Setter
- (void)setPosition:(MWSliderPosition)position {
    if (_position == position) return;
    _position = position;
    if (_position == MWSliderPositionCenter) {
        self.middleCircleView.hidden = NO;
        self.trackView.hidden = NO;
        if (!self.minimumTrackColor) {
            self.minimumTrackColor = self.minimumTrackTintColor;
        }
        self.minimumTrackTintColor = self.maximumTrackTintColor;
    } else {
        _middleCircleView.hidden = YES;
        _trackView.hidden = YES;
        self.minimumTrackTintColor = self.minimumTrackColor;
    }
}

- (void)setValue:(float)value animated:(BOOL)animated {
    [super setValue:value animated:animated];
    float roundValue = round(value * 100);
    if (_position == MWSliderPositionCenter) {
        if (_tipEnable) {
            self.tipLabel.text = [NSString stringWithFormat:@"%d",(int)(roundValue-50)];
        }
        CGFloat currentValue = value - 0.5;
        CGFloat width = currentValue * CGRectGetWidth(self.bounds);
        CGFloat off_W = fabs(currentValue * 2) * 9;
        if (width < 0 ) width = -width;
        width -= off_W;
        if (width <= 9) {
            self.trackView.frame = CGRectZero;
        } else {
            CGFloat originX;
            width -= 9;
            if (currentValue > 0) {
                originX = CGRectGetWidth(self.bounds) / 2.0;
            } else {
                originX = CGRectGetWidth(self.bounds) / 2.0 - width;
            }
            self.trackView.frame = CGRectMake(originX, ceil(CGRectGetHeight(self.frame)/2.0 - 2), width, 4.0);
        }
    } else {
        if (_tipEnable) {
            self.tipLabel.text = [NSString stringWithFormat:@"%d",(int)(roundValue)];
        }
    }
    
    CGFloat x = value * (self.frame.size.width - 20) - self.tipLabel.frame.size.width * 0.5 + 10;
    CGRect frame = self.tipLabel.frame;
    frame.origin.x = x;
    
    _tipBackgroundImageView.frame = frame;
    _tipLabel.frame = frame;
    _tipLabel.hidden = !self.tracking;
    _tipBackgroundImageView.hidden = !self.tracking;
    
    if ([self.delegate respondsToSelector:@selector(slider:valueDidChange:)]) {
        [self.delegate slider:self valueDidChange:value];
    }
}


#pragma mark - Getters

- (UIImageView *)tipBackgroundImageView {
    if (!_tipBackgroundImageView) {
        CGSize size = self.tipBackgroundImage ? self.tipBackgroundImage.size : CGSizeMake(100, 55);
        _tipBackgroundImageView = [[UIImageView alloc] initWithImage:self.tipBackgroundImage ?: UIImage.new];
        _tipBackgroundImageView.frame = CGRectMake(0, -size.height, size.width, size.height);
        _tipBackgroundImageView.hidden = YES;
        [self addSubview:_tipBackgroundImageView];
    }
    return _tipBackgroundImageView;
}

- (UILabel *)tipLabel {
    if (!_tipLabel) {
        _tipLabel = [[UILabel alloc] initWithFrame:self.tipBackgroundImageView.frame];
        _tipLabel.text = @"";
        _tipLabel.textColor = [UIColor whiteColor];
        _tipLabel.font = [UIFont systemFontOfSize:14];
        _tipLabel.textAlignment = NSTextAlignmentCenter;
        _tipLabel.hidden = YES;
        [self addSubview:_tipLabel];
    }
    return _tipLabel;
}

- (UIView *)trackView {
    if (!_trackView) {
        _trackView = [[UIView alloc] init];
        _trackView.backgroundColor = self.minimumTrackTintColor;
        _trackView.hidden = YES;
        [self addSubview:_trackView];
    }
    return _trackView;
}

- (UIView *)middleCircleView {
    if (!_middleCircleView) {
        _middleCircleView = [[UIView alloc] initWithFrame:CGRectMake(CGRectGetWidth(self.bounds)/2.0 - 2.5, ceil(CGRectGetHeight(self.frame)/2.0) - 2.5, 5, 5)];
        _middleCircleView.backgroundColor = self.minimumTrackTintColor;
        _middleCircleView.layer.masksToBounds = YES;
        _middleCircleView.layer.cornerRadius = 2.5;
        _middleCircleView.hidden = YES;
        for (UIView *subView in self.subviews.firstObject.subviews) {
            if ([subView isKindOfClass:UIImageView.class]) {
                [self.subviews.firstObject insertSubview:_middleCircleView belowSubview:subView];
                break;
            }
        }
        if (!_middleCircleView.superview) {
            [self addSubview:_middleCircleView];
        }
    }
    return _middleCircleView;
}


#pragma mark - Touch
- (void)touchesBegan:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event{
    CGRect rect = [self trackRectForBounds:self.bounds];
    float value = [self minimumValue] + ([[touches anyObject] locationInView: self].x - rect.origin.x - 4.0) * (([self maximumValue]-[self minimumValue]) / (rect.size.width - 8.0));
    if ([self.delegate respondsToSelector:@selector(slider:beginTouchWithValue:)] ) {
        [self.delegate slider:self beginTouchWithValue:value];
    }
    _tipLabel.hidden = NO;
    _tipBackgroundImageView.hidden = NO;
    [super touchesBegan:touches withEvent: event];
}

- (void)touchesEnded:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if ([self.delegate respondsToSelector:@selector(endTouchSlider:)]) {
        [self.delegate endTouchSlider:self];
    }
    _tipLabel.hidden = YES;
    _tipBackgroundImageView.hidden = YES;
    [super touchesEnded:touches withEvent: event];
}

- (void)touchesCancelled:(NSSet<UITouch *> *)touches withEvent:(UIEvent *)event {
    if ([self.delegate respondsToSelector:@selector(endTouchSlider:)]) {
        [self.delegate endTouchSlider:self];
    }
    _tipLabel.hidden = YES;
    _tipBackgroundImageView.hidden = YES;
    [super touchesCancelled:touches withEvent: event];
}


@end
