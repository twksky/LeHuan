//
//  QX9_GCMineRechargeShareCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import "QX9_GCMineRechargeShareCell_MY7.h"
#import "GCPublic.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCMineRechargeShareCell_MY7 ()



@end

@implementation QX9_GCMineRechargeShareCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.contentView.backgroundColor = [UIColor clearColor];
        self.backgroundColor = [UIColor clearColor];
        [self setUI];
        //mine_income_bg
    }
    return self;
}

- (void)setUI
{
    
    CGFloat offsetX = 14;
    CGFloat containerW = Screen_W - offsetX*2;
    CGFloat topY = 10;
    CGFloat containerH = containerW * 0.23;
    
    float bgWRate = containerW/333.0f;
    
    CGFloat titleOffsetX = bgWRate *61;
    
    //CGFloat bottomY = 10;
    
    UIImageView *imgV = UIImageView.new;
    
    //NSString *imageName = MWCache.user.isFemale ? @"mine_income_bg": @"mine_recharge_bg";
    
    //imgV.image = [UIImage imageNamed:imageName];
    
    UIColor *imgColor = KMainColor;
//    if (MWCache.user.isFemale) {
//        imgColor = Color(@"#9A32FF");
//    }else{
//        imgColor = Color(@"#FFA64C");
//    }
    
    imgV.backgroundColor = [UIColor whiteColor];
    [self.contentView addSubview:imgV];
    imgV.userInteractionEnabled = YES;
    [imgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topY);
        make.left.offset(offsetX);
        make.right.offset(-offsetX);
        make.height.equalTo(@(containerH));
    }];
    GCViewRadius(imgV, 16);
    imgV.layer.borderWidth = 1.0f;
    imgV.layer.borderColor = imgColor.CGColor;
    
    
    
    UIImageView *iconImgV = UIImageView.new;
    if (MWCache.user.isFemale) {
        iconImgV.image = [UIImage imageNamed:@"mine_share_income"];
    }else{
        iconImgV.image = [UIImage imageNamed:@"mine_share_coin"];
    }
    
    [imgV addSubview:iconImgV];
    [iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(16);
        make.width.height.equalTo(@(36));
    }];
    
    UILabel *titleLb = UILabel.new;
    titleLb.font = Fnt(14);
    titleLb.textColor = imgColor;
    titleLb.text = MWCache.user.isFemale ? @"我的收益": @"我的金币";
    [imgV addSubview:titleLb];
    
    [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(iconImgV.mas_right).offset(10);
        make.centerY.offset(0);
    }];
    
    UIButton *rightBtn = UIButton.new;
    
    NSString *title = MWCache.user.isFemale ? @"立即提现": @"立即充值";
    [rightBtn setTitle:title forState:UIControlStateNormal];
    rightBtn.titleLabel.font = Fnt(14);
    [imgV addSubview:rightBtn];
    [rightBtn addTarget:self action:@selector(rightBtnActions:) forControlEvents:UIControlEventTouchUpInside];
    rightBtn.backgroundColor = imgColor;
    [rightBtn setTitleColor:[UIColor whiteColor] forState:UIControlStateNormal];
    [rightBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-14);
        make.centerY.offset(0);
        make.width.equalTo(@(80));
        make.height.equalTo(@(30));
    }];
    GCViewRadius(rightBtn, 15);
    
}


- (void)configItems:(UIView *)container
{
   
    
}


#pragma mark - actions
- (void)rightBtnActions:(UIButton *)btn
{
    GCMineOption option = MWCache.user.isFemale ? GCMineOption_Income : GCMineOption_Recharge;
    !_operationHandler ?: _operationHandler(option);
}


@end
