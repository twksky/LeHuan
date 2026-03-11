//
//  QX9_GCMineIconCollectionCell_MY7.m
//  GCMine
//
//  Created by Apple on 2024/1/23.
//

#import "QX9_GCMineIconCollectionCell_MY7.h"
#import "GCPublic.h"


@interface QX9_GCMineIconCollectionCell_MY7 ()
@property (nonatomic, strong) UIImageView *iconImg;
@property (nonatomic, strong) UILabel *desLb;
@end

@implementation QX9_GCMineIconCollectionCell_MY7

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
    CGFloat topY = 15;
    CGFloat imgH = 25;
    CGFloat img_titleY = 7;
    CGFloat titleH = 12;
    CGFloat bottomY = 10;
    
    
    [self.contentView addSubview:self.iconImg];
    [self.contentView addSubview:self.desLb];
    
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.contentView.mas_top).offset(topY);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.width.equalTo(@(imgH));
    }];
    
    [self.desLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.iconImg.mas_bottom).offset(img_titleY);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.height.equalTo(@(titleH));
    }];
}


- (void)updateCellWithData:(QX9_GCMineOperationItem_MY7 *)item
{
    self.desLb.text = item.opName;
    self.iconImg.image = [UIImage imageNamed:item.imgName];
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
        _desLb.textColor = Color(@"#15193B");
        _desLb.font = Fnt(10);
        _desLb.textAlignment = NSTextAlignmentCenter;
    }
    return _desLb;
}

+ (CGFloat)itemHeight
{
    CGFloat topY = 15;
    CGFloat imgH = 25;
    CGFloat img_titleY = 7;
    CGFloat titleH = 12;
    CGFloat bottomY = 10;
    
    CGFloat height = topY + imgH + img_titleY + titleH +bottomY;
    
    return height;
}

@end
