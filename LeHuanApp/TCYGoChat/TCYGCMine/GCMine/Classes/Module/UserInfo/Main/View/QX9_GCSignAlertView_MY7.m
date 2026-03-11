//
//  GCSignAlertView.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/26.
//

#import "QX9_GCSignAlertView_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
 
#import <MWAlerter/MWAlerter.h>

@interface QX9_GCSignAlertView_MY7 ()
// 关闭
@property (nonatomic, strong) UIButton * closeBtn;
//顶部渐变
@property (nonatomic, strong) UIImageView * gradienV;
// 头像
@property (nonatomic, strong) UIImageView * headerIconV;
// 描述
@property (nonatomic, strong) UILabel * desLab;

// 等级
@property (nonatomic, strong) QX9_GCSignView_MY7 * signV;

/// 魅力值
@property (nonatomic, strong) UILabel  * valueLab;

/// 称号
@property (nonatomic, strong) UILabel  * titleLab;

@property (nonatomic, weak) MWAlerter * alert;


- (void)setUserInfo:(GCUserDetailModel *)user type:(GCSignAlertViewType)type;

@end

@implementation QX9_GCSignAlertView_MY7

/// 显示 魅力 财富的弹窗
/// @param user 用户信息
/// @param type 类型
+ (void)showWithUserInfo:(GCUserDetailModel *)user type:(GCSignAlertViewType)type; {
    
    QX9_GCSignAlertView_MY7 * alertV =  [[QX9_GCSignAlertView_MY7 alloc] init];
    [alertV setUserInfo:user type:type];
    MWAlerter * alert = [MWAlerter alertCustomView:alertV alertOption:MWAlerterOptionCenter hideWhenTouchOutside:YES];
    alertV.alert = alert;
}

/// 显示 魅力 财富的弹窗
/// @param user 用户信息
/// @param type 类型
- (void)setUserInfo:(GCUserDetailModel *)user type:(GCSignAlertViewType)type {
    if (type == GCSignAlertViewTypeRich) {
        
        [self.headerIconV sd_setImageWithURL:[NSURL URLWithString:user.user.avatar] placeholderImage:PlaceholderImage_Default];
  
        self.desLab.text = @"财富等级";
        [self.signV setDataWithType:GCSignViewTypeRich
                              level:[NSString stringWithFormat:@"%d",user.user.wealth.level]
                            iconUrl:@""];
        self.signV.showText =  [NSString stringWithFormat:@"%d",user.user.wealth.level];
        
        self.valueLab.attributedText = [self value: [NSString stringWithFormat:@"%.2f",user.user.wealth.exp/100.0] des:@"土豪值"];
        self.titleLab.attributedText = [self value: [NSString stringWithFormat:@"%@",user.user.wealth.name] des:@"土豪称号"];
        
        self.gradienV.image = [GCMineModuleService imageNamed:@"wealthToBg"];
        
    } else {
        [self.headerIconV sd_setImageWithURL:[NSURL URLWithString:user.user.avatar] placeholderImage:PlaceholderImage_Default];
        self.desLab.text = @"魅力等级";
        [self.signV setDataWithType:GCSignViewTypeFavorite
                              level:[NSString stringWithFormat:@"%d",user.user.charm.level]
                            iconUrl:@""];
        self.signV.showText =  [NSString stringWithFormat:@"%d",user.user.charm.level];
        
        self.valueLab.attributedText = [self value: [NSString stringWithFormat:@"%.2f",user.user.charm.exp/100.0] des:@"魅力值"];
        self.titleLab.attributedText = [self value: [NSString stringWithFormat:@"%@",user.user.charm.name] des:@"魅力称号"];
        
        self.gradienV.image = [GCMineModuleService imageNamed:@"charmTopBg"];
    }
}

- (NSMutableAttributedString *)value:(NSString *)value des:(NSString *)des {
    NSString * str = [NSString stringWithFormat:@"%@\n%@",value,des];
        NSMutableAttributedString * attStr = [[NSMutableAttributedString alloc] initWithString:str];
    [attStr addAttributes:@{NSFontAttributeName:GCFont_GilroyBold(18),NSForegroundColorAttributeName:GCColor_Text1} range:NSMakeRange(0, value.length)];
    [attStr addAttributes:@{NSFontAttributeName:GCFont_Regular(12),NSForegroundColorAttributeName:GCColor_Text4} range:NSMakeRange(value.length, str.length - value.length)];
    
    return attStr;
}

#pragma mark- init
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [self setupView];
    }
    return self;
}

- (instancetype)init {
    if (self = [super init]) {
        [self setupView];
    }
    return self;
}

#pragma mark- UI
//初始化视图
- (void)setupView {
    
    self.backgroundColor = [UIColor whiteColor];
    self.layer.cornerRadius = 30;
    self.clipsToBounds = YES;
    
    self.frame = CGRectMake(0, 0, 240, 160);
    
    [self addSubview:self.gradienV];
    [self.gradienV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.right.left.offset(0);
        make.height.mas_equalTo(self.frame.size.height/2);
    }];
    [self layoutIfNeeded];
    
//    CAGradientLayer *gradientLayer = [CAGradientLayer layer];
//    gradientLayer.startPoint = CGPointMake(1, 0.5);
//    gradientLayer.endPoint = CGPointMake(0, 0.5);
//    gradientLayer.frame = self.gradienV.bounds;
//
//    gradientLayer.colors = [NSArray arrayWithObjects: (id)[GCColorFromString(@"#F42B5B") CGColor],(id)[GCColorFromString(@"#F79BF9") CGColor], nil];
//    [self.gradienV.layer insertSublayer:gradientLayer atIndex:0];
    
    [self addSubview:self.closeBtn];
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(20);
        make.right.offset(-20);
        make.height.width.mas_equalTo(20);
    }];
    
    [self addSubview:self.headerIconV];
    [self.headerIconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(20);
        make.left.offset(20);
        make.width.height.mas_equalTo(40);
    }];
    self.headerIconV.layer.cornerRadius = 20;
    self.headerIconV.clipsToBounds = YES;
    
    [self addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.headerIconV.mas_centerY);
        make.left.equalTo(self.headerIconV.mas_right).offset(9);
    }];
    
    [self addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.headerIconV.mas_centerY).offset(3);
        make.left.equalTo(self.headerIconV.mas_right).offset(9);
    }];
    
    [self addSubview:self.valueLab];
    [self.valueLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerIconV.mas_left);
        make.right.lessThanOrEqualTo(self.mas_centerX);
        make.bottom.offset(-20);
    }];
    
    [self addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.valueLab.mas_right).offset(25);
        make.bottom.equalTo(self.valueLab);
    }];
    
    
}

#pragma mark- Event
- (void)closeAction {
    if (self.alert) {
        [self.alert hide];
    }
}

#pragma mark- Getting
- (UIButton *)closeBtn {
   if (!_closeBtn) {
       _closeBtn = [UIButton new];
       [_closeBtn addTarget:self action:@selector(closeAction)  forControlEvents:UIControlEventTouchUpInside];
       [_closeBtn setImage:[GCMineModuleService imageNamed:@"alertClose"] forState:UIControlStateNormal];
   }
   return _closeBtn;
}
       

- (UIImageView *)gradienV {
   if (!_gradienV) {
       _gradienV = [[UIImageView alloc] init];
       _gradienV.contentMode = UIViewContentModeScaleAspectFill;
   }
   return _gradienV;
}
       

- (UIImageView *)headerIconV {
   if (!_headerIconV) {
       _headerIconV = [[UIImageView alloc] init];
   }
   return _headerIconV;
}
       

- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text4;
       _desLab.font = GCFont_Regular(12);
   }
   return _desLab;
}
       

- (UILabel *)valueLab {
   if (!_valueLab) {
       _valueLab = [[UILabel alloc] init];
       _valueLab.textColor = GCColor_Text1;
       _valueLab.font = GCFont_GilroyBold(18);
       _valueLab.numberOfLines = 0;
   }
   return _valueLab;
}
       

- (UILabel *)titleLab {
   if (!_titleLab) {
       _titleLab = [[UILabel alloc] init];
       _titleLab.textColor = GCColor_Text1;
       _titleLab.font = GCFont_GilroyBold(18);
       _titleLab.numberOfLines = 0;
   }
   return _titleLab;
}

- (QX9_GCSignView_MY7 *)signV {
    if (!_signV) {
        _signV = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _signV;
}

@end
