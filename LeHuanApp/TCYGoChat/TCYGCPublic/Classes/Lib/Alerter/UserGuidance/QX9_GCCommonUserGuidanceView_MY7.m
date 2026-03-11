//
//  QX9_GCCommonUserGuidanceView_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/13.
//

#import "QX9_GCCommonUserGuidanceView_MY7.h"
#import "UIImage+Extension.h"
//#import <GCPublic/GoChat.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/AttributedStringCommon.h>

@interface QX9_GCCommonUserGuidanceView_MY7 ()

// 需要
@property (nonatomic,weak)UIView *hlView;

@property (nonatomic, strong)UIImageView *hlImgView;

@property (nonatomic, strong)UILabel *tipsLabel;

@property (nonatomic, strong)NSString *tips;

@property (nonatomic, copy)UGCompletion completion;

@end

@implementation QX9_GCCommonUserGuidanceView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        self.frame = [UIScreen mainScreen].bounds;
        [GoChat.window addSubview:self];
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
        [self addGestureRecognizer:tap];
    }
    return self;
}
- (instancetype)initWithBurHLView:(UIView *)hlView
                      withTips:(NSString *)tips
                    completion:(UGCompletion)completion
{
    self = [super init];
    if(self){
        //[self setupView];
        
        self.frame = [UIScreen mainScreen].bounds;
        [GoChat.window addSubview:self];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
        [self addGestureRecognizer:tap];
        
        
        _hlView = hlView;
        [_hlView layoutIfNeeded];

        // 获取 _hlView 在当前视图中的位置
        CGRect rect = [_hlView.superview convertRect:_hlView.frame toView:self];
        _hlView.frame = rect;

        UIView *greenView = [[UIView alloc] initWithFrame:CGRectMake(0, 0, Screen_W, Screen_H)];
        greenView.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        [self addSubview:greenView];

        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0];

        // 创建遮罩层
        CAShapeLayer *maskLayer = [CAShapeLayer layer];
        // 修改这里：使用 kCAFillRuleEvenOdd
        maskLayer.fillRule = kCAFillRuleEvenOdd;
        maskLayer.fillColor = [UIColor blackColor].CGColor;

        // 创建路径
        UIBezierPath *path = [UIBezierPath bezierPathWithRect:greenView.bounds];

        // 计算圆心位置 - 使用 rect 的中心点
        CGPoint circleCenter = CGPointMake(CGRectGetMidX(rect), CGRectGetMidY(rect));

        // 计算圆的半径 - 使用 _hlView 的宽度加上边距
        CGFloat radius = (_hlView.frame.size.width / 2) + 5;

        // 添加圆形路径（不需要反转路径）
        [path appendPath:[UIBezierPath bezierPathWithArcCenter:circleCenter
                                                     radius:radius
                                                 startAngle:0
                                                   endAngle:2 * M_PI
                                                  clockwise:YES]];

        // 设置遮罩层路径
        maskLayer.path = path.CGPath;

        // 应用遮罩
        greenView.layer.mask = maskLayer;
        
        dispatch_async(dispatch_get_main_queue(), ^{
            [_hlView layoutIfNeeded];
            [greenView layoutIfNeeded];
            maskLayer.path = path.CGPath;
        });

        // 添加调试日志
        NSLog(@"_hlView frame: %@", NSStringFromCGRect(_hlView.frame));
        NSLog(@"Circle center: %@", NSStringFromCGPoint(circleCenter));
        NSLog(@"Circle radius: %f", radius);
        
        _tips = tips;
        _completion = completion;
        
        //[self setupView];
    }
    return self;
}

- (instancetype)initWithHLView:(UIView *)hlView
                      withTips:(NSString *)tips
                    completion:(UGCompletion)completion
{
    self = [super init];
    if(self){
        //[self setupView];
        _hlView = hlView;
        _tips = tips;
        _completion = completion;
        self.backgroundColor = [UIColor colorWithWhite:0 alpha:0.5];
        self.frame = [UIScreen mainScreen].bounds;
        [GoChat.window addSubview:self];
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
        [self addGestureRecognizer:tap];
        
        //[self setupView];
    }
    return self;
}

- (void)setupBurView
{
    [self.hlView layoutIfNeeded];
    
    CGRect rect = [self.hlView.superview convertRect:self.hlView.frame toView:self];

    [self addSubview:self.tipsLabel];
    
    self.hlImgView.frame = rect;
    
    CGSize tipsSize = [self calculateTipSize:_tips];
    //提示语句
    CGFloat hlViewMaxY = CGRectGetMaxY(self.hlImgView.frame);
    CGFloat tipLabelY = hlViewMaxY + 20;
    if(hlViewMaxY > Screen_H*0.6){
        tipLabelY = CGRectGetMinY(self.hlImgView.frame)-20-tipsSize.height;
    }
    
    CGFloat tipLabelX = CGRectGetMidX(self.hlImgView.frame) - tipsSize.width/2.0f;
    
    if(tipLabelX+tipsSize.width > Screen_W){
        tipLabelX = Screen_W- tipsSize.width;
    }else if (tipLabelX < 0){
        tipLabelX = 0;
    }
    self.tipsLabel.text = _tips;
    self.tipsLabel.frame = CGRectMake(tipLabelX, tipLabelY, tipsSize.width, tipsSize.height);
   // self.tipsLabel.layer.cornerRadius = tipsSize.height/2.0f;
}

- (void)setupView
{
    [self.hlView layoutIfNeeded];
    
    CGRect rect = [self.hlView.superview convertRect:self.hlView.frame toView:self];
    
    [self addSubview:self.hlImgView];
    [self addSubview:self.tipsLabel];
    self.hlImgView.frame = rect;
    self.hlImgView.image = [UIImage captureScreenWithView:self.hlView];
    
    
    CGSize tipsSize = [self calculateTipSize:_tips];
    //提示语句
    CGFloat hlViewMaxY = CGRectGetMaxY(self.hlImgView.frame);
    CGFloat tipLabelY = hlViewMaxY + 20;
    if(hlViewMaxY > Screen_H*0.6){
        tipLabelY = CGRectGetMinY(self.hlImgView.frame)-20-tipsSize.height;
    }
    
    CGFloat tipLabelX = CGRectGetMidX(self.hlImgView.frame) - tipsSize.width/2.0f;
    
    if(tipLabelX+tipsSize.width > Screen_W){
        tipLabelX = Screen_W- tipsSize.width;
    }else if (tipLabelX < 0){
        tipLabelX = 0;
    }
    self.tipsLabel.text = _tips;
    self.tipsLabel.frame = CGRectMake(tipLabelX, tipLabelY, tipsSize.width, tipsSize.height);
   // self.tipsLabel.layer.cornerRadius = tipsSize.height/2.0f;
}


#pragma mark - getter

- (UIImageView *)hlImgView
{
    if(!_hlImgView){
        _hlImgView = UIImageView.new;
        _hlImgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
        [_hlImgView addGestureRecognizer:tap];
    }
    return _hlImgView;
}


- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.font = GCFont_Bold(14);
        //_tipsLabel.backgroundColor = UIColor.whiteColor;
        _tipsLabel.numberOfLines = 0;
       // _tipsLabel.clipsToBounds = YES;
        _tipsLabel.textColor = UIColor.whiteColor;
        _tipsLabel.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(disMiss)];
        [_tipsLabel addGestureRecognizer:tap];
        
    }
    return _tipsLabel;
}

- (void)disMiss
{
    if(self.completion) self.completion();
    [self removeFromSuperview];
}

- (CGSize)calculateTipSize:(NSString *)text
{
    CGSize size = [AttributedStringCommon sizeWithText:text font:GCFont_Bold(14) maxSize:CGSizeMake(120, MAXFLOAT)];
    return CGSizeMake(size.width+10, size.height+20);
}



#pragma mark - public

+ (void)showInviteWeChatGuidance:(UIView *)hlView completion:(UGCompletion)completion
{
    BOOL show = [[NSUserDefaults standardUserDefaults] boolForKey:@"showInviteWeChatGuidance"];
    if(show) return;
    QX9_GCCommonUserGuidanceView_MY7 *view = [[QX9_GCCommonUserGuidanceView_MY7 alloc] initWithHLView:hlView withTips:@"点击这里可以邀请对方分享微信号" completion:completion];
    [view setupView];
   
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showInviteWeChatGuidance"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)showBurGuardAngelGuidance:(QX9_GCAngelCircleView_MY7 *)hlView
{
    BOOL show = [[NSUserDefaults standardUserDefaults] boolForKey:@"showGuardAngelGuidance"];
    if(show) return;
    QX9_GCCommonUserGuidanceView_MY7 *view = [[QX9_GCCommonUserGuidanceView_MY7 alloc] initWithBurHLView:hlView withTips:@"爱她就守护Ta" completion:nil];
//    [view setupView];
    [view setupBurView];
    
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showGuardAngelGuidance"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)showGuardAngelGuidance:(UIView *)hlView
{
    BOOL show = [[NSUserDefaults standardUserDefaults] boolForKey:@"showGuardAngelGuidance"];
    if(show) return;
    QX9_GCCommonUserGuidanceView_MY7 *view = [[QX9_GCCommonUserGuidanceView_MY7 alloc] initWithHLView:hlView withTips:@"爱她就守护Ta" completion:nil];
    [view setupView];
    
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showGuardAngelGuidance"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)showEditWeChatGuidance:(UIView *)hlView
{
    BOOL show = [[NSUserDefaults standardUserDefaults] boolForKey:@"showEditWeChatGuidance"];
    if(show) return;
    QX9_GCCommonUserGuidanceView_MY7 *view = [[QX9_GCCommonUserGuidanceView_MY7 alloc] initWithHLView:hlView withTips:@"点击这里设置自己的个人微信哦～" completion:nil];
    [view setupView];
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showEditWeChatGuidance"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

+ (void)showSwitchVideoGuidance
{
    BOOL show = [[NSUserDefaults standardUserDefaults] boolForKey:@"showSwitchVideoGuidance"];
    if(show) return;
    
    QX9_GCCommonUserGuidanceView_MY7 *view = [[QX9_GCCommonUserGuidanceView_MY7 alloc] init];
    
    UIImageView *imgView = UIImageView.new;
    imgView.userInteractionEnabled = YES;
    imgView.image = [GCIMModuleService imageNamed:@"videoshow_guide"];
    [view addSubview:imgView];
    
    [imgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(view);
        make.centerY.equalTo(view);
    }];
    
    [[NSUserDefaults standardUserDefaults] setBool:YES forKey:@"showSwitchVideoGuidance"];
    [[NSUserDefaults standardUserDefaults] synchronize];
}

@end
