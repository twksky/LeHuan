//
//  QX9_GCCommonSwitchView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2024/4/2.
//

#import "QX9_GCCommonSwitchView_MY7.h"
#import "GCPublic.h"

@interface QX9_GCCommonSwitchView_MY7 ()

@property (nonatomic, strong)UIView *bgView;
@property (nonatomic, strong)UIView *bgView2;

@property (nonatomic, assign)BOOL status;
@end

@implementation QX9_GCCommonSwitchView_MY7

- (instancetype)init
{
    self = [super init];
    if (self) {
        
        [self setUpUI];
    }
    return self;
}

- (void)setUpUI
{
    [self addSubview:self.bgView];
    [self addSubview:self.bgView2];
    
    CGFloat height = 28;
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.offset(0);
        make.width.height.equalTo(@(height));
    }];
    
    CGFloat smallBgHeight = 18;
    [self.bgView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.offset(0);
        make.width.height.equalTo(@(smallBgHeight));
    }];
    
    GCViewRadius(_bgView, height/2.0f);
    GCViewRadius(_bgView2, smallBgHeight/2.0f);
    
    self.bgView.backgroundColor = [UIColor colorWithHexString:@"#EFEFEF"];
    self.bgView2.backgroundColor = [UIColor colorWithHexString:@"#FE52A5"];
    
    UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapActions)];
    [self addGestureRecognizer:tap];
    
    
    
}




#pragma mark - actions
- (void)tapActions
{
    _status = !_status;
    
    /*[UIView animateWithDuration:0.1 animations:^{
        
    } completion:^(BOOL finished) {
        self.bgView2.hidden = !self->_status;
        self->_switchHandler ?: self->_switchHandler(self->_status);
    }];*/

    self.bgView2.hidden = !_status;
    !_switchHandler ?: _switchHandler(_status);
    
}


- (void)setSwithOpen:(BOOL)open
{
    _status = open;
    
    self.bgView2.hidden = !_status;
}

#pragma mark - getter



- (UIView *)bgView
{
    if (!_bgView) {
        _bgView = UIView.new;
    }
    return _bgView;
}

- (UIView *)bgView2
{
    if (!_bgView2) {
        _bgView2 = UIView.new;
    }
    return _bgView2;
}


- (BOOL)isOn
{
    return _status;
}

- (void)setCanClick:(BOOL)canClick
{
    _canClick = canClick;
    self.bgView.backgroundColor = [UIColor colorWithHexString:@"#EFEFEF" alpha:0.5];
    self.userInteractionEnabled = canClick;
    
}

@end
