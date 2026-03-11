//
//  GCEditInfoMaterialTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoMaterialTableViewCell_MY7.h"

@implementation QX9_GCEditInfoMaterialTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    // 主标题
    self.mainLab.font = Fnt(16);
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.offset(16);
        make.height.mas_equalTo(20);
        make.width.mas_lessThanOrEqualTo(100);
    }];

    
    [self.contentView addSubview:self.lineImgV];
    [self.contentView sendSubviewToBack:self.lineImgV];
    [self.lineImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mainLab.mas_bottom);
        make.centerX.equalTo(self.mainLab.mas_centerX);
        make.width.equalTo(@(68));
        make.height.equalTo(@(5));
    }];
    
    [self.contentView addSubview:self.awardLab];
    
    self.awardLab.backgroundColor = [UIColor clearColor];
    self.awardLab.layer.borderColor = Color(@"#9F3AFF").CGColor;
    self.awardLab.layer.borderWidth = 1.0f;
    GCViewRadius(self.awardLab, 10);
    
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(10);
       // make.right.offset(-16);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    self.awardLab.text = [NSString stringWithFormat:@"  %@  ",itemModel.award?:@""];

}


@end
