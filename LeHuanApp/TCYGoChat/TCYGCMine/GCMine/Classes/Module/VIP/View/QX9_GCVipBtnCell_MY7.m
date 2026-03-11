//
//  GCVipBtnCell.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipBtnCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "UIView+Gradient.h"
#import "AttributedStringCommon.h"
#import "MWCache+MemoryAndDisk.h"
#import "NSString+Extension.h"


@interface QX9_GCVipBtnCell_MY7 ()

@property (nonatomic, strong)UIButton *purchaseBtn;
@property (nonatomic, strong)UIImageView *tipsImg;
@property (nonatomic, strong)UILabel *tipsLabel;


@end

@implementation QX9_GCVipBtnCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews
{
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    
    [self.contentView addSubview:self.purchaseBtn];
    
    CGFloat topY = 30;
    
    CGFloat btnH = 50;
    
    CGFloat bottomY = 20;
    CGFloat spaceX = 16;
    
    [self.purchaseBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.left.equalTo(self.contentView.mas_left).offset(spaceX);
        make.right.equalTo(self.contentView.mas_right).offset(-spaceX);
        make.height.equalTo(@(btnH));
    }];
    self.purchaseBtn.layer.cornerRadius = btnH/2.0f;
    
    [self.contentView addSubview:self.tipsImg];
    [self.tipsImg addSubview:self.tipsLabel];
    
    
    [self.tipsImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.purchaseBtn.mas_top).offset(5);
        make.right.equalTo(self.purchaseBtn.mas_right);
        make.height.equalTo(@(30));
        make.width.equalTo(@(80));
    }];
    
    [self.tipsLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.tipsImg.mas_centerY).offset(-5);
        make.left.equalTo(self.tipsImg.mas_left).offset(10);
        make.height.equalTo(@(15));
    }];
    

}


- (void)updateItems:(QX9_GCVipProductModel_MY7 *)model
{
    int64_t saveMoney = model.originPrice - model.targetPrice;
    if(saveMoney >0){
        self.tipsImg.hidden = NO;
        self.tipsLabel.text = [NSString stringWithFormat:@"立省%@元",[NSString gc_64moneyStringWithPrice:saveMoney]];
    }else{
        self.tipsImg.hidden = YES;
    }
    
    NSString *targetPrice = [NSString gc_64moneyStringWithPrice:model.targetPrice];

    [self.purchaseBtn setAttributedTitle:[self priceAs:targetPrice] forState:UIControlStateNormal];
}

- (NSMutableAttributedString *)priceAs:(NSString *)price

{
    
    GCUserModel *userModel = MWCache.user;
    
    NSString *string = [userModel.vip isVip] ? @"续费" : @"立即开通";
    
    UIColor *color = UIColor.whiteColor;
    NSMutableAttributedString *as0 = [AttributedStringCommon textAttributedString:@"¥" font:GCFont_Bold(16) textColor:color scale:NO];
    
    NSMutableAttributedString *as1 = [AttributedStringCommon textAttributedString:price font:GCFont_Bold(28) textColor:color scale:NO];
    
    NSMutableAttributedString *as2 = [AttributedStringCommon textAttributedString:string font:GCFont_Bold(16) textColor:color scale:NO];
    
    [as0 appendAttributedString:as1];
    [as0 appendAttributedString:as2];
    
    
    return as0;
    
}

#pragma mark - getter
- (UIButton *)purchaseBtn
{
    if(!_purchaseBtn){
        _purchaseBtn = UIButton.new;
        [_purchaseBtn addTarget:self action:@selector(purchaseActions) forControlEvents:UIControlEventTouchUpInside];
        [_purchaseBtn setupGradientViewLeftRightWithColors:@[[UIColor colorWithHexString:@"#675748"],[UIColor colorWithHexString:@"#34231b"]]];
    }
    return _purchaseBtn;
}

- (UIImageView *)tipsImg
{
    if(!_tipsImg){
        _tipsImg = UIImageView.new;
        _tipsImg.image = [GCMineModuleService imageNamed:@"vip_reduce_tips"];
    }
    return _tipsImg;
}

- (UILabel *)tipsLabel
{
    if(!_tipsLabel){
        _tipsLabel = UILabel.new;
        _tipsLabel.font = GCFont(12);
        _tipsLabel.textColor = [UIColor whiteColor];
        
    }
    return _tipsLabel;
}

#pragma mark - events
- (void)purchaseActions
{
    /*BOOL enterPirseApp = YES;
    if(enterPirseApp){
        MWToast.showMsg(@"暂时不支持支付");
        return;
    }*/
    
    if(GCSupportPay != 1){
        MWToast.showMsg(@"暂时不支持支付");
        return;
    }
    
    if(self.purchaseAction){
        self.purchaseAction();
    }
}

@end
