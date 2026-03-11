//
//  GCRechangeAlertItemView.m
//  GCPublic
//
//  Created by Yufei on 2022/2/28.
//

#import "QX9_GCRechangeAlertItemView_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCModuleService.h>

@interface QX9_GCRechangeAlertItemView_MY7 ()

/// 背景
@property (nonatomic, strong) UIView * bgV;

/// 顶部标识
@property (nonatomic, strong) UIButton * signV;

/// 价格
@property (nonatomic, strong) UILabel * priceLab;

/// 描述
@property (nonatomic, strong) UILabel * desLab;

/// 金币图标
@property (nonatomic, strong) UIImageView * iconV;

/// 金币数量
@property (nonatomic, strong) UILabel * coinLab;


/// 选中圆角边
@property (nonatomic, strong) CAShapeLayer* borderShaper;
      
@end


@implementation QX9_GCRechangeAlertItemView_MY7


/// 设置数据
/// @param item 数据
- (void)setItemData:(GCRechargeItemModel *)item {
    
    if (item.isFirst && item.firstExtGive) {
        //首充
        self.signV.hidden = NO;
        [self.signV setTitle:@"首充特惠" forState:UIControlStateNormal];
        self.desLab.text = [item.firstExtGive componentsJoinedByString:@","];
    } else {
        //非首充
        if (item.extFlag.length) {
            self.signV.hidden = NO;
            [self.signV setTitle:item.extFlag forState:UIControlStateNormal];
        } else {
            self.signV.hidden = YES;
        }
        self.desLab.text =  (item.extCoin/100 > 0)?[NSString stringWithFormat:@"赠送%lld金币",item.extCoin/100]:@"";
       
    }
    self.priceLab.text =  [NSString stringWithFormat:@"￥%@",[NSString gc_moneyStringWithPrice:item.price]];
   
    self.coinLab.text = [NSString stringWithFormat:@"%lld",item.coin/100];
}

- (void)setSelected:(BOOL)selected {
    if (selected) {
        self.bgV.backgroundColor = GCColorFromString(@"#FFE0E8");
        self.bgV.layer.borderWidth = 3;
        self.bgV.layer.borderColor = GCColor_Red.CGColor;
        self.borderShaper.hidden = NO;
        
        self.priceLab.textColor = GCColorFromString(@"BB7485");
        self.desLab.textColor = GCColorFromString(@"BB7485");
        self.coinLab.textColor = GCColor_Red;
        
    } else {
        self.bgV.backgroundColor = GCColor_Background;
        self.bgV.layer.borderWidth = 0;
        self.borderShaper.hidden = YES;
        
        self.priceLab.textColor = GCColor_Text4;
        self.desLab.textColor = GCColor_Text4;
        self.coinLab.textColor = GCColor_Text1;
    
    }
}

- (instancetype)initWithFrame:(CGRect)frame {
    
    if (self = [super initWithFrame:frame]) {
        
        [self setupView];
    }
    return self;
}

#pragma mark-

/// 初始化UI
- (void)setupView
{
    [self addSubview:self.bgV];
    [self.bgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(7);
        make.right.left.bottom.offset(0);
    }];
//    self.bgV.layer.cornerRadius = 10;
//    self.bgV.clipsToBounds = YES;
    self.bgV.backgroundColor =  GCColor_Background;
    
    [self layoutIfNeeded];
    UIView * cornerRadioView = self.bgV;
    //背景特定圆角
//    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:cornerRadioView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(38, 38)];
    
    CGFloat topLeftCorner = 10;
    CGFloat topRightCorner = 38;
    CGFloat bottomLeftCorner = 10;
    CGFloat bottomRightCorner = 10;
    
    CGFloat containerW = CGRectGetWidth(cornerRadioView.bounds);
    CGFloat containerH = CGRectGetHeight(cornerRadioView.bounds);
    
    UIBezierPath * maskPath = [UIBezierPath bezierPath];
    
    CGPoint topLeftCenter = CGPointMake(topLeftCorner, topLeftCorner);
    CGPoint topRightCenter = CGPointMake(containerW - topRightCorner, topRightCorner);
    CGPoint bottomRightCenter = CGPointMake(containerW - bottomRightCorner, containerH - bottomRightCorner);
    CGPoint bottomLeftCenter = CGPointMake(bottomLeftCorner, containerH - bottomLeftCorner);

    [maskPath moveToPoint:CGPointMake(0, containerH - topLeftCorner)];
   
    //左上
    [maskPath addArcWithCenter:topLeftCenter radius:topLeftCorner startAngle:M_PI endAngle:1.5*M_PI clockwise:YES];
    [maskPath addLineToPoint:CGPointMake(containerW - topRightCorner, 0)];
    
    //右上
    [maskPath addArcWithCenter:topRightCenter radius:topRightCorner startAngle:1.5*M_PI endAngle:2*M_PI clockwise:YES];
    [maskPath addLineToPoint:CGPointMake(containerW, bottomLeftCenter.y)];

    //右下
    [maskPath addArcWithCenter:bottomRightCenter radius:bottomRightCorner startAngle:0 endAngle:0.5*M_PI clockwise:YES];
    [maskPath addLineToPoint:CGPointMake(bottomLeftCorner, containerH)];

    //左下
    [maskPath addArcWithCenter:bottomLeftCenter radius:bottomLeftCorner startAngle:0.5*M_PI endAngle:M_PI clockwise:YES];
    [maskPath addLineToPoint:CGPointMake(0, topLeftCorner)];
    
    [maskPath stroke];
    [maskPath closePath];
    
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc] init];
    maskLayer.frame = cornerRadioView.bounds;
    maskLayer.path = maskPath.CGPath;
    

    cornerRadioView.layer.mask = maskLayer;
    
    CAShapeLayer* borderShaper = [CAShapeLayer layer];
    borderShaper.path = ((CAShapeLayer *)cornerRadioView.layer.mask).path;
    borderShaper.strokeColor = GCColor_Red.CGColor;//边框色
    borderShaper.lineWidth = 8.0f;//边框宽度
    borderShaper.fillColor = [UIColor clearColor].CGColor;//填充色
    [self.bgV.layer insertSublayer:borderShaper atIndex:0];
    self.borderShaper = borderShaper;
    self.borderShaper.hidden = YES;
    
    [self addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(12);
        make.top.offset(0);
        make.height.mas_equalTo(14);
    }];
    
    [self addSubview:self.priceLab];
    [self.priceLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.signV);
        make.top.equalTo(self.signV.mas_bottom).offset(5);
    }];
   
    [self addSubview:self.desLab];
    [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.signV);
        make.right.offset(-12);
        make.top.equalTo(self.priceLab.mas_bottom).offset(0);
    }];
    
    [self addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.signV);
        make.width.height.mas_equalTo(16);
        make.bottom.offset(-12);
    }];
    
    [self addSubview:self.coinLab];
    [self.coinLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.iconV.mas_right).offset(5);
        make.centerY.equalTo(self.iconV);
    }];
    
    
}


#pragma mark - # Event Response

#pragma mark - # Private Methods


#pragma mark - # Getter

- (UIView *)bgV {
   if (!_bgV) {
       _bgV = [[UIView alloc] init];
       _bgV.backgroundColor = GCColor_Background;
       _bgV.userInteractionEnabled = NO;
   }
   return _bgV;
}
       

- (UIButton *)signV {
   if (!_signV) {
       _signV = [UIButton new];
       [_signV setBackgroundImage:[UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#F53A67"),GCColorFromString(@"#FF773D")] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(40, 20) cornerRadiusArray:nil] forState:UIControlStateNormal];
//       [_signV addTarget:self action:@selector(<#method#>)  forControlEvents:UIControlEventTouchUpInside];

       _signV.titleLabel.font = GCFont_Semibold(9);
       [_signV setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
       _signV.layer.cornerRadius = 4;
       _signV.contentEdgeInsets = UIEdgeInsetsMake(0, 3, 0, 3);
       _signV.clipsToBounds = YES;
       
       _signV.hidden = YES;
   }
   return _signV;
}
       

- (UILabel *)priceLab {
   if (!_priceLab) {
       _priceLab = [[UILabel alloc] init];
       _priceLab.textColor = GCColor_Text4;
       _priceLab.font = GCFont_GilroyMedium(14);
   }
   return _priceLab;
}
       

- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text4;
       _desLab.font = GCFont_Regular(10);
       _desLab.numberOfLines = 2;
   }
   return _desLab;
}
       

- (UIImageView *)iconV {
   if (!_iconV) {
       _iconV = [[UIImageView alloc] init];
       _iconV.image = [GCModuleService imageNamed:@"AlertCoin"];
   }
   return _iconV;
}
       

- (UILabel *)coinLab {
   if (!_coinLab) {
       _coinLab = [[UILabel alloc] init];
       _coinLab.textColor = GCColor_Text1;
       _coinLab.font = GCFont_GilroyBold(18);
   }
   return _coinLab;
}

@end
