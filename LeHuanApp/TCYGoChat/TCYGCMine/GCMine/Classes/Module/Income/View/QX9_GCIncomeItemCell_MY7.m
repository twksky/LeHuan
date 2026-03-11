//
//  GCIncomeItemCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/22.
//

#import "QX9_GCIncomeItemCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import "TCYGCWithdrawMethodViewController.h"

@interface QX9_GCIncomeItemCell_MY7 ()

/// 背景
@property (nonatomic, strong) UIView * bgV;

/// 头部背景
@property (nonatomic, strong) UIView * headerV;
//图标
@property (nonatomic, strong) UIImageView * iconV;

/// 标识
@property (nonatomic, strong) UIButton * signLab;

/// 价格
@property (nonatomic, strong) UILabel * priceLab;

/// 积分
@property (nonatomic, strong) UILabel * pointLab;

/// 兑换按钮
@property (nonatomic, strong) UIButton * exchangeBtn;
      
@property (nonatomic, strong) QX9_GCWithdrawItemModel_MY7 * model;

@end


@implementation QX9_GCIncomeItemCell_MY7

- (void)setCellData:(QX9_GCWithdrawItemModel_MY7 *)data {
//    self.priceLab.text =  [NSString stringWithFormat:@"%d元",data.price];
    _model = data;
    
    self.priceLab.text =  [NSString stringWithFormat:@"%@",data.tip];
    self.pointLab.text =  [NSString stringWithFormat:@"%d积分",data.point];
    if (data.tip.length) {
        self.signLab.hidden = NO;
        [self.signLab setTitle:data.tip forState:UIControlStateNormal];
    } else {
        self.signLab.hidden = YES;
    }
    self.signLab.hidden = YES;
    [self.iconV sd_setImageWithURL:[NSURL URLWithString:data.icon] placeholderImage:PlaceholderImage_Default];
    
}

- (instancetype)initWithFrame:(CGRect)frame {
    
    if (self = [super initWithFrame:frame]) {
        
        [self setupView];
    }
    return self;
}

#pragma mark - # Event Response

/// 兑换
- (void)exchangeAction {
    GCWithdrawMethodViewController *vc = [GCWithdrawMethodViewController new];
    vc.model = self.model;
    [GoChat.currentVc.navigationController pushViewController:vc animated:YES];
}

#pragma mark - # Private Methods
- (void)setupView
{
    [self addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self);
    }];
    self.bgV.layer.cornerRadius = 10;
    self.bgV.clipsToBounds = YES;
    
    [self.bgV addSubview:self.headerV];
    [self.headerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.right.offset(0);
//        make.height.width.multipliedBy(1);// 高/宽 == 0.6
        make.bottom.offset(-60);
    }];
    
    [self.headerV addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.center.equalTo(self.headerV);
        make.left.top.right.bottom.offset(0);
    }];
    
    [self.headerV addSubview:self.signLab];
    [self.signLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.offset(0);
    }];
    
    
    [self.bgV addSubview:self.priceLab];
    [self.priceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.bottom.offset(-50+14);
        make.right.lessThanOrEqualTo(@(-12));
    }];
    
    [self.bgV addSubview:self.exchangeBtn];
    [self.exchangeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-12);
//        make.top.equalTo(self.priceLab.mas_bottom).offset(4);
        make.width.mas_equalTo(50);
        make.height.mas_equalTo(30);
        make.bottom.offset(-12);
    }];
    self.exchangeBtn.layer.cornerRadius = 8;
    self.exchangeBtn.clipsToBounds = YES;
    
    [self.bgV addSubview:self.pointLab];
    [self.pointLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.centerY.equalTo(self.exchangeBtn).offset(2);
    }];
    
    
    [self layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    //背景特定圆角
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(38, 38)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    cornerRadioView.layer.mask = maskLayer;
}


#pragma mark - # Getter


- (UIView *)bgV {
    if (!_bgV) {
        _bgV = [[UIView alloc] init];
        _bgV.backgroundColor = [UIColor whiteColor];
    }
    return _bgV;
}
        
 
- (UIView *)headerV {
    if (!_headerV) {
        _headerV = [[UIView alloc] init];
        _headerV.backgroundColor = GCColorFromString(@"EEEEEF");
    }
    return _headerV;
}
        
 
- (UIImageView *)iconV {
    if (!_iconV) {
        _iconV = [[UIImageView alloc] init];
        _iconV.contentMode = UIViewContentModeScaleAspectFill;
        _iconV.image = [GCMineModuleService imageNamed:@"incomeMoney"];
    }
    return _iconV;
}
        
 
- (UIButton *)signLab {
    if (!_signLab) {
        _signLab = [UIButton new];
        UIImage * img = [GCMineModuleService imageNamed:@"incomeSignBg"];
        UIImage * bgImg = [img resizableImageWithCapInsets:UIEdgeInsetsMake(img.size.height/2, img.size.height/2, img.size.height/2, img.size.height/2) resizingMode:UIImageResizingModeStretch];
        [_signLab setBackgroundImage:bgImg forState:UIControlStateNormal];
        _signLab.titleLabel.font = GCFont_Semibold(10);
        [_signLab setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    }
    return _signLab;
}
        
 
- (UILabel *)priceLab {
    if (!_priceLab) {
        _priceLab = [[UILabel alloc] init];
        _priceLab.textColor = GCColor_Text4;
        _priceLab.font = GCFont_Regular(13);
    }
    return _priceLab;
}
        
 
- (UILabel *)pointLab {
    if (!_pointLab) {
        _pointLab = [[UILabel alloc] init];
        _pointLab.textColor = GCColor_Text1;
        _pointLab.font = GCFont_GilroyBold(16);
    }
    return _pointLab;
}
        
 
- (UIButton *)exchangeBtn {
    if (!_exchangeBtn) {
        _exchangeBtn = [UIButton new];
        [_exchangeBtn addTarget:self action:@selector(exchangeAction)  forControlEvents:UIControlEventTouchUpInside];
        [_exchangeBtn setBackgroundImage:[UIImage imageWithColor:GCColor_Red] forState:UIControlStateNormal];
        _exchangeBtn.titleLabel.font = GCFont_Regular(14);
        [_exchangeBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
        [_exchangeBtn setTitle:@"兑换" forState:UIControlStateNormal];
    }
    return _exchangeBtn;
}
  

@end
