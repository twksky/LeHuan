//
//  QX9_KnapsackItemCell_MY7.m
//  GCMine
//
//  Created by Apple on 2023/7/11.
//

#import "QX9_GCKnapsackItemCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCKnapsackCommonModel_MY7.h"
#import "AttributedStringCommon.h"

@interface QX9_GCKnapsackItemCell_MY7 ()

@property (nonatomic, strong)UIImageView *iconView;
@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UIView *container;

@property (nonatomic, strong)UIImageView *titleImgView;
@property (nonatomic ,strong)UILabel *countLabel;

@property (nonatomic ,strong)UIImageView *helpImgV;
@property (nonatomic ,strong)QX9_GCKnapsackCommonModel_MY7 *model;

@end

@implementation QX9_GCKnapsackItemCell_MY7


- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        self.contentView.backgroundColor = UIColor.clearColor;
        self.backgroundColor = UIColor.clearColor;
       // self.contentView.layer.cornerRadius = 6.0f;
        [self configUI];
       
    }
    return self;
}


- (void)configUI
{
    [self.contentView addSubview:self.container];
    [self.contentView addSubview:self.iconView];
    [self.contentView addSubview:self.titleLabel];
    [self.contentView addSubview:self.countLabel];
    
    
    
    [self.container mas_makeConstraints:^(MASConstraintMaker *make) {
       // make.top.equalTo(self.contentView.mas_top).offset(10);
        //make.edges.equalTo(self.contentView);
        make.top.equalTo(self.contentView.mas_top);
        make.left.equalTo(self.contentView.mas_left).offset(5);
        make.right.equalTo(self.contentView.mas_right).offset(-5);
        make.bottom.equalTo(self.contentView.mas_bottom);
    }];
    
    
    CGFloat imgH = 60;
    
    [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(15);
        make.centerX.equalTo(self.container.mas_centerX);
        make.width.height.equalTo(@(imgH));
    }];
    

    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconView.mas_bottom).offset(10);
        make.left.equalTo(self.container.mas_left);
        make.right.equalTo(self.container.mas_right);
        make.height.equalTo(@(14));
    }];
    self.countLabel.layer.cornerRadius = 7.0f;
    [self.countLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(10);
        make.right.equalTo(self.container.mas_right).offset(-10);
        make.height.equalTo(@(14));
        
    }];
    
    [self.helpImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(5);
        make.right.equalTo(self.container.mas_right).offset(-5);
        make.height.equalTo(@(16));
    }];
    
    //CGFloat spaceX = 20;
}

- (void)updateItems:(QX9_GCKnapsackCommonModel_MY7 *)model
{
    _model = model;
    switch (model.type) {
            
        case GCKnapsackType_Gift:
        {
            
            [self updateGiftItems:model.gift];
            self.helpImgV.hidden = YES;
            
        }
            break;
            
        case GCKnapsackType_Prop:
        {
            [self.iconView sd_setImageWithURL:[NSURL URLWithString:[model.item.icon gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
            self.titleLabel.text = [NSString stringWithFormat:@"%@个",@(model.item.count)];
            self.countLabel.hidden = YES;
            self.helpImgV.hidden = NO;
        }
            break;
            
        case GCKnapsackType_Vip:
        {
            [self.iconView sd_setImageWithURL:[NSURL URLWithString:[model.vip.icon gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
            self.titleLabel.text = [NSString stringWithFormat:@"%@天",@(model.vip.days)];
            self.countLabel.hidden = YES;
            self.helpImgV.hidden = YES;
        }
            break;
            
        default:
            break;
    }
    
}


- (void)updateGiftItems:(QX9_GCKnapsackGiftModel_MY7 *)giftModel
{
    self.countLabel.hidden = NO;
    [self.iconView sd_setImageWithURL:[NSURL URLWithString:[giftModel.static_src gc_imageUrlWithQuality:40]] placeholderImage:nil completed:nil];
    
    //NSString *text = [NSString stringWithFormat:@"%@ X %@",@(giftModel.coin),@(giftModel.num)];
    
    self.countLabel.text = [NSString stringWithFormat:@"x%@", @(giftModel.num)];
    
    NSMutableAttributedString *as = [AttributedStringCommon imageAttributedString:[NSString stringWithFormat:@" %@",@(giftModel.coin/100).stringValue] fontSize:12 textColor:GCColor_Text1 imageHeader:[GCMineModuleService imageNamed:@"icon_coin_14x14"]];
    
    [AttributedStringCommon qh_attributeTextAligment:as aligment:NSTextAlignmentCenter];
    
    self.titleLabel.attributedText = as;
    
    [self.countLabel sizeToFit];
    CGFloat width = self.countLabel.size.width;
    
    [self.countLabel mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.container.mas_top).offset(10);
        make.right.equalTo(self.container.mas_right).offset(-10);
        make.height.equalTo(@(14));
        make.width.equalTo(@(width +10));
    }];
}

#pragma mark - Getter

- (UIView *)container
{
    if(!_container){
        _container = UIView.new;
        _container.backgroundColor = UIColor.whiteColor;
        _container.layer.cornerRadius = 10;
    }
    return _container;
}

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
        _iconView.layer.cornerRadius = 6.0f;
    }
    return _iconView;
}

- (UILabel *)countLabel {
    if (!_countLabel) {
        _countLabel = [[UILabel alloc] init];
        _countLabel.font = GCFont_GilroyBold(11);
        _countLabel.textColor = GCColor_Text1;
        _countLabel.textAlignment = NSTextAlignmentCenter;
        _countLabel.backgroundColor = [UIColor colorWithRed:246/255.0f green:187/255.0f blue:91/255.0f alpha:1.0f];
        _countLabel.clipsToBounds = YES;
    }
    return _countLabel;
}

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Regular(12);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentCenter;
    }
    return _titleLabel;
}

- (UIImageView *)helpImgV
{
    if(!_helpImgV){
        _helpImgV = UIImageView.new;
        _helpImgV.image = [GCMineModuleService imageNamed:@"knapsack_help"];
        _helpImgV.userInteractionEnabled = YES;
        
        
        
        /*
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(helpActions)];
        
        [_helpImgV addGestureRecognizer:tap];*/
        
        
    }
    return _helpImgV;
}





@end
