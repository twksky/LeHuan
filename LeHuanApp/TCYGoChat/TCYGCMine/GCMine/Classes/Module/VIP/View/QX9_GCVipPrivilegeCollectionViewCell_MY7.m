//
//  GCVipPrivilegeCollectionViewCell.m
//  GCMine
//
//  Created by Apple on 2023/4/7.
//

#import "QX9_GCVipPrivilegeCollectionViewCell_MY7.h"
#import "TCYGCMineModuleService.h"
#import "GCDefines_UI.h"

@interface QX9_GCVipPrivilegeCollectionViewCell_MY7 ()

@property (nonatomic, strong) UIImageView *iconImg;

@property (nonatomic, strong) UILabel *desLb;


@end

@implementation QX9_GCVipPrivilegeCollectionViewCell_MY7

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
    CGFloat topY = 10;
    CGFloat imgH = 56;
    CGFloat des_img_Y = 10;
    CGFloat desH = 14;
   // CGFloat bottomY = 10;
    
    
    [self.contentView addSubview:self.iconImg];
    [self.contentView addSubview:self.desLb];
    
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.width.equalTo(@(imgH));
    }];
    
    [self.desLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconImg.mas_bottom).offset(des_img_Y);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.equalTo(@(desH));
    }];
    
}


- (void)updateItem:(QX9_GCVipPrivilegeModel_MY7 *)model
{
    self.desLb.text = [model getTitle];
    self.iconImg.image = [GCMineModuleService imageNamed:[model getIcon]];
}

#pragma mark - getter

- (UIImageView *)iconImg
{
    if(!_iconImg){
        _iconImg = UIImageView.new;
    }
    return _iconImg;
}


- (UILabel *)desLb
{
    if(!_desLb){
        _desLb = UILabel.new;
        _desLb.textColor = [UIColor colorWithRed:48/255.0f green:34/255.0f blue:26/255.0f alpha:1.0f];
        _desLb.font = GCFont(14);
        _desLb.textAlignment = NSTextAlignmentCenter;
    }
    return _desLb;
}

+ (CGFloat)itemHeight
{
    CGFloat topY = 10;
    CGFloat imgH = 56;
    CGFloat des_img_Y = 10;
    CGFloat desH = 14;
    CGFloat bottomY = 10;
    
    CGFloat height = topY + imgH + des_img_Y + desH +bottomY;
    
    return height ;
}

@end
