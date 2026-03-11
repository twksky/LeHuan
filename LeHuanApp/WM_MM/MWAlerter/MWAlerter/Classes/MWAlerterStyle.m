//
//  MWAlerterStyle.m
//  MWAlerter
//
//  Created by apple on 2022/1/20.
//

#import "MWAlerterStyle.h"

@interface MWAlerterStyle () {
    UIView       *_customView;
}

/** 自定义视图弱引用 */
@property (nonatomic, weak) UIView       *weakCustomView;

@end

@implementation MWAlerterStyle

- (instancetype)init {
    if (self = [super init]) {
        _animationDuration = 0.25;
        _contentMargin = UIEdgeInsetsMake(16, 16, 18, 16);
        _headerCornerRadius = _cornerRadius = 16.0;
        _backgroundColor = [UIColor colorWithRed:0 green:0 blue:0 alpha:0.6];
        _contentBackgroundColor = UIColor.whiteColor;
        
        _image_space_top = 32.0;
        _image_space_title = 18.0;
        
        _titleAlignment = NSTextAlignmentCenter;
        _titleColor = [UIColor colorWithRed:(47)/255.0 green:(47)/255.0 blue:(49)/255.0 alpha:(1)];
        _titleFont = [UIFont fontWithName:@"PingFangSC-Semibold" size:16];
        _title_space_msg = 18.0;
        _msgAlignment = NSTextAlignmentCenter;
        _msgColor = [UIColor colorWithRed:(61)/255.0 green:(64)/255.0 blue:(73)/255.0 alpha:(1)];
        _msgFont = [UIFont fontWithName:@"PingFangSC-Regular" size:14];
        
        _btn_H = 44.0;
        _btn_top = 20.0;
        _leftBackgroundColor = [UIColor colorWithRed:(238)/255.0 green:(238)/255.0 blue:(239)/255.0 alpha:(1)];
        _leftTitleColor = [UIColor colorWithRed:(109)/255.0 green:(111)/255.0 blue:(118)/255.0 alpha:(1)];
        _leftTitleFont = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        _rightBackgroundColor = [UIColor colorWithRed:(245)/255.0 green:(58)/255.0 blue:(103)/255.0 alpha:(1)];
        _rightTitleColor = UIColor.whiteColor;
        _rightTitleFont = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        _bottomBtn_H = 50.0;
        _bottomTitle = @"取消";
        _bottomBackgroundColor = [UIColor colorWithRed:(247)/255.0 green:(247)/255.0 blue:(248)/255.0 alpha:(1)];
        _bottomTitleColor = [UIColor colorWithRed:(47)/255.0 green:(47)/255.0 blue:(49)/255.0 alpha:(1)];
        _bottomTitleFont = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
        
        _item_H = 52.0;
        _itemMargin = UIEdgeInsetsMake(13, 0, 13, 0);
        _itemColor = [UIColor colorWithRed:(47)/255.0 green:(47)/255.0 blue:(49)/255.0 alpha:(1)];
        _itemFont = [UIFont fontWithName:@"PingFangSC-Regular" size:16];
    }
    return self;
}


#pragma mark - CustomView 弱引用处理
- (void)setCustomView:(UIView *)customView {
    if (_customView != customView) {
        _customView = customView;
        if (_customView) _weakCustomView = _customView;
    }
}

- (UIView *)customView {
    return _weakCustomView ?: _customView;
}

@end
