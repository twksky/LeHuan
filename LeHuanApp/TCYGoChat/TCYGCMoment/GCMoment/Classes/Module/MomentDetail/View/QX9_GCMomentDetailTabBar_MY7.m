//
//  GCMomentDetailTabBar.m
//  Pods
//
//  Created by HuanZheng on 2022/2/15.
//

#import "QX9_GCMomentDetailTabBar_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIImage+MWExtension.h"

@interface QX9_GCMomentDetailTabBar_MY7 ()
//tab 1
@property (nonatomic, strong) UIButton *tabBtn1;
//tab 2
@property (nonatomic, strong) UIButton *tabBtn2;
@end

@implementation QX9_GCMomentDetailTabBar_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.tabBtn1];
        [self addSubview:self.tabBtn2];
        [self.tabBtn1 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.mas_equalTo(0);
            make.height.mas_equalTo(18);
            make.width.mas_greaterThanOrEqualTo(30);
        }];
        [self.tabBtn2 mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.tabBtn1.mas_right).offset(8);
            make.centerY.mas_equalTo(0);
            make.height.mas_equalTo(18);
            make.width.mas_greaterThanOrEqualTo(40);
        }];
        
    }
    return self;
}

/// 选择tab
- (void)setSelectIndex:(NSInteger)index {
    if (index < 0 || index > 1) {
        return;
    }
    if (index == 0) {
        self.tabBtn1.selected = YES;
        self.tabBtn2.selected = NO;
    } else {
        self.tabBtn1.selected = YES;
        self.tabBtn2.selected = NO;
    }
}

/// 设置tab title
- (void)setTitle1:(NSString *)title1 title2:(NSString *)title2 {
    [self.tabBtn1 setTitle:title1 forState:UIControlStateNormal];
    [self.tabBtn2 setTitle:title2 forState:UIControlStateNormal];
}

/// 创建按钮
- (UIButton *)createBtnWithSelector:(SEL)selector {
    UIImage *hImage = [UIImage mwui_imageWithColor:[UIColor colorWithHexString:@"#F7F7F8"] size:CGSizeMake(40, 18)];
    UIImage *nImage = [UIImage mwui_imageWithColor:UIColor.clearColor size:CGSizeMake(40, 18)];
    UIButton *btn  = [UIButton buttonWithType:UIButtonTypeCustom];
    [btn setTitleColor:GCColor_Text1 forState:UIControlStateSelected];
    [btn setTitleColor:GCColor_Text4 forState:UIControlStateNormal];
    [btn setBackgroundImage:hImage forState:UIControlStateSelected];
    [btn setBackgroundImage:nImage forState:UIControlStateNormal];
    btn.titleLabel.font = GCFont_Regular(12);
    btn.layer.cornerRadius = 9.0f;
    btn.layer.masksToBounds = YES;
    [btn addTarget:self action:selector forControlEvents:UIControlEventTouchUpInside];
    return btn;
}

- (void)tabAction1 {
    self.tabBtn1.selected = YES;
    self.tabBtn2.selected = NO;
    !self.tabSelectHandler ?: self.tabSelectHandler(0);
}

- (void)tabAction2 {
    self.tabBtn1.selected = NO;
    self.tabBtn2.selected = YES;
    !self.tabSelectHandler ?: self.tabSelectHandler(1);
}

#pragma mark - Getter

- (UIButton *)tabBtn1 {
    if (!_tabBtn1) {
        _tabBtn1 = [self createBtnWithSelector:@selector(tabAction1)];
        _tabBtn1.selected = YES;
    }
    return _tabBtn1;
}

- (UIButton *)tabBtn2 {
    if (!_tabBtn2) {
        _tabBtn2 = [self createBtnWithSelector:@selector(tabAction2)];
    }
    return _tabBtn2;
}

@end
