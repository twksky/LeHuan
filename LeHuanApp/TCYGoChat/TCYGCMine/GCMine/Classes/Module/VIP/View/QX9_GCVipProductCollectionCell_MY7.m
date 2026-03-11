//
//  GCVipProductCollectionCell.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipProductCollectionCell_MY7.h"
//#import "UIColor+Hex.h"
#import <GCPublic/GCPublic.h>
#import "UIView+Gradient.h"
#import "UIView+SDCorner.h"
#import "AttributedStringCommon.h"
#import "NSString+Extension.h"

@interface QX9_GCVipProductCollectionCell_MY7 ()

// 正常的容器
@property (nonatomic, strong)UIView *normalContainer;
// 选择后的容器
@property (nonatomic, strong)UIView *selectContainer;

//@property (nonatomic, strong)UIImageView *tagImgView;
@property (nonatomic, strong)UILabel *tagLb;

@property (nonatomic, strong)UILabel *productLb;

@property (nonatomic, strong)UILabel *priceLb;

@property (nonatomic, strong)UILabel *goldLb;

@property (nonatomic, strong)UILabel *saveMoneyLb;


@end

@implementation QX9_GCVipProductCollectionCell_MY7

-(instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    [self.contentView addSubview:self.normalContainer];
   
    [self.normalContainer mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.edges.equalTo(self.contentView);
        make.top.equalTo(self.contentView.mas_top).offset(5);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-5);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        
    }];
    
    [self.contentView addSubview:self.selectContainer];
    CGFloat spaceX = 3;
    [self.selectContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(5);
        make.left.equalTo(self.contentView.mas_left).offset(spaceX);
        make.right.equalTo(self.contentView.mas_right).offset(-spaceX);
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-5);
    }];
    
    [self.contentView addSubview:self.tagLb];
    self.tagLb.clipsToBounds = YES;
    self.tagLb.frame = CGRectMake(0, 0, 0, 20);
    
    //#ef190f-#fb612b
    //UIColor *color1 = [UIColor colorWithRed:236/255.0f green:55/255.0f blue:38/255.0f alpha:1.0f];
    //UIColor *color2 = [UIColor colorWithRed:236/255.0f green:121/255.0f blue:67/255.0f alpha:1.0f];
    
    UIColor *color1 = [UIColor colorWithHexString:@"#ef190f"];
    UIColor *color2 = [UIColor colorWithHexString:@"#fb612b"];
    [self.tagLb setupGradientViewLeftRightWithColors:@[color1,color2]];
    
    //NSArray *colors =
    
    CGFloat nameOffsetY = 18;
    
    CGFloat nameH = 16;
    
    CGFloat name_price_Y = 10;
    
    CGFloat priceH = 40;
    
    CGFloat price_glod_Y = 15;
    CGFloat glodH = 14;
    
    CGFloat glod_save_Y = 15;
    
    CGFloat saveH = 24;
    
   // CGFloat bottomY = 18;
   // CGFloat bottomY = 18;
    
    [self.contentView addSubview:self.productLb];
    [self.contentView addSubview:self.priceLb];
    [self.contentView addSubview:self.goldLb];
    [self.contentView addSubview:self.saveMoneyLb];
    
    [self.productLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(nameOffsetY);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(nameH));
    }];
    
    [self.priceLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.productLb.mas_bottom).offset(name_price_Y);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(priceH));
    }];
    
    [self.goldLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.priceLb.mas_bottom).offset(price_glod_Y);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(glodH));
    }];
    
    [self.saveMoneyLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.goldLb.mas_bottom).offset(glod_save_Y);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.width.equalTo(@(80));
        make.height.equalTo(@(saveH));
    }];
    self.saveMoneyLb.clipsToBounds = YES;
    self.saveMoneyLb.layer.cornerRadius = saveH/2.0f;

}

- (void)updateItems:(QX9_GCVipProductModel_MY7 *)model
{
//    if(self.tagLb.size.width <= 0){
//
//    }
    
    self.tagLb.hidden = !(model.tagText.length);
    self.tagLb.text = model.tagText;
    
    CGRect frame = self.tagLb.frame;
    frame.size.width = model.tagWidth;
    self.tagLb.frame = frame;
    [self.tagLb viewAnyCorner:UIRectCornerTopLeft | UIRectCornerTopRight | UIRectCornerBottomRight Radius:10 borderColor:nil];
    
    [self configSaveLbStatus:model.hasSelect];
    

    
    self.productLb.text = model.name;
    
    
    NSString *coin = [NSString gc_64moneyStringWithPrice:model.giveCoin];
    self.goldLb.text = [NSString stringWithFormat:@"送金币%@",coin];
    
    NSString *saveMoney = [NSString gc_64moneyStringWithPrice:model.originPrice - model.targetPrice];
    
    self.saveMoneyLb.text = [NSString stringWithFormat:@"立省%@元",saveMoney];
    
    
    NSString *originPrice = [NSString gc_64moneyStringWithPrice:model.originPrice];
    
    NSString *targetPrice = [NSString gc_64moneyStringWithPrice:model.targetPrice];
    
    if(model.hasSelect){
        self.normalContainer.hidden = YES;
        self.selectContainer.hidden = NO;
        //字体颜色：#fbddc8
        self.productLb.textColor = [UIColor colorWithHexString:@"#fbddc8"];
        self.priceLb.attributedText = [self priceAs:targetPrice oldPrice:originPrice priceColor:[UIColor colorWithHexString:@"#fbddc8"] oldPriceColor:[UIColor colorWithHexString:@"#6c574e"]];
        self.goldLb.textColor = [UIColor colorWithHexString:@"#6c574e"];
        self.saveMoneyLb.textColor = [UIColor colorWithHexString:@"#fc4837"];
    }else{
        self.normalContainer.hidden = NO;
        self.selectContainer.hidden = YES;
        self.productLb.textColor = [UIColor colorWithHexString:@"#333333"];
        
        //字体颜色：#887d78
       self.priceLb.attributedText = [self priceAs:targetPrice oldPrice:originPrice priceColor:[UIColor colorWithHexString:@"#333333"] oldPriceColor:[UIColor colorWithHexString:@"#887d78"]];
        self.goldLb.textColor = [UIColor colorWithHexString:@"#887d78"];
        self.saveMoneyLb.textColor = [UIColor colorWithHexString:@"#fef1ea"];
    }
    
    
}


- (NSMutableAttributedString *)priceAs:(NSString *)price
                              oldPrice:(NSString *)oldPrice
                            priceColor:(UIColor *)priceColor
                         oldPriceColor:(UIColor *)oldColor
{
    
    
    NSMutableAttributedString *as0 = [AttributedStringCommon textAttributedString:@"¥" font:GCFont_Bold(20) textColor:priceColor scale:NO];
    
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:price font:GCFont_Bold(38) textColor:priceColor scale:NO];
    
    NSMutableAttributedString *as2 = [AttributedStringCommon textCenterLine:oldPrice font:GCFont(14) textColor:oldColor lineColor:oldColor];
    
    [as0 appendAttributedString:as1];
    [as0 appendAttributedString:as2];
    
    
    return as0;
    
}


- (void)configSaveLbStatus:(BOOL)select
{
    if(select){
        //，#ffe7e7-#ffcecf；
        UIColor *scolor1 = [UIColor colorWithHexString:@"#ffe7e7"];
        UIColor *scolor2 = [UIColor colorWithHexString:@"#ffcecf"];
        [self.saveMoneyLb setupGradientViewLeftRightWithColors:@[scolor1,scolor2]];
        self.saveMoneyLb.textColor = [UIColor colorWithHexString:@"#fc4837"];
    }else{
        UIColor *scolor1 = [UIColor colorWithHexString:@"#ffb166"];
        UIColor *scolor2 = [UIColor colorWithHexString:@"#fd5d4e"];
        [self.saveMoneyLb setupGradientViewLeftRightWithColors:@[scolor1,scolor2]];
        self.saveMoneyLb.textColor = [UIColor colorWithHexString:@"#fef1ea"];
    }
}

#pragma mark - getter

 - (UIView *)normalContainer
{
    if(!_normalContainer){
        _normalContainer = UIView.new;
        _normalContainer.layer.cornerRadius = 10;
        _normalContainer.backgroundColor = [UIColor colorWithHexString:@"#ffebe0"];
    }
    return _normalContainer;
}

- (UIView *)selectContainer
{
    if(!_selectContainer){
        _selectContainer = UIView.new;
        _selectContainer.layer.cornerRadius = 10;
        _selectContainer.backgroundColor =  [UIColor colorWithHexString:@"#33221a"];
        _selectContainer.layer.borderWidth = 3;
        _selectContainer.layer.borderColor =  [UIColor colorWithHexString:@"#70655f"].CGColor;
    }
    return _selectContainer;
}

//- (UIImageView *)tagImgView
//{
//    if(!_tagImgView){
//        _tagImgView = UIImageView.new;
//    }
//    return _tagImgView;
//}

- (UILabel *)tagLb
{
    if(!_tagLb){
        _tagLb = UILabel.new;
        _tagLb.textColor = UIColor.whiteColor;
        _tagLb.textAlignment = NSTextAlignmentCenter;
        _tagLb.font = GCFont_Regular(12);
    }
    return _tagLb;
}

- (UILabel *)productLb
{
    if(!_productLb){
        _productLb = UILabel.new;
        _productLb.textAlignment = NSTextAlignmentCenter;
        _productLb.font =  GCFont_Regular(14);
        
    }
    return _productLb;
}


- (UILabel *)priceLb
{
    if(!_priceLb){
        _priceLb = UILabel.new;
        _priceLb.textAlignment = NSTextAlignmentCenter;
    }
    return _priceLb;
}

- (UILabel *)goldLb
{
    if(!_goldLb){
        _goldLb = UILabel.new;
        _goldLb.font = GCFont_Regular(12);
        _goldLb.textAlignment = NSTextAlignmentCenter;
    }
    return _goldLb;
}

- (UILabel *)saveMoneyLb
{
    if(!_saveMoneyLb){
        _saveMoneyLb = UILabel.new;
        _saveMoneyLb.font = GCFont_Regular(12);
        _saveMoneyLb.textAlignment = NSTextAlignmentCenter;
    }
    return _saveMoneyLb;
}

+ (CGFloat)cellHeight
{
    CGFloat nameOffsetY = 18;
    
    CGFloat nameH = 16;
    
    CGFloat name_price_Y = 10;
    
    CGFloat priceH = 40;
    
    CGFloat price_glod_Y = 15;
    CGFloat glodH = 14;
    
    CGFloat glod_save_Y = 15;
    
    CGFloat saveH = 24;
    
    CGFloat bottomY = 18;
    
    CGFloat height = nameOffsetY + nameH+ name_price_Y+priceH+price_glod_Y+glodH+glod_save_Y+saveH+bottomY;
    
    return height;
}

@end
