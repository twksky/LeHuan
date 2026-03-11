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
    self.mainLab.font = GCFont_Semibold(16);
    // 主标题
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(16);
        make.bottom.mas_equalTo(-16);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    // 副标题
//    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.right.mas_equalTo(-40);
//        make.height.mas_equalTo(20);
//        make.centerY.equalTo(self.mainLab.mas_centerY);
//    }];
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(14);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    // 分割线
//    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.mas_equalTo(16);
//        make.height.mas_equalTo(0.5);
//        make.bottom.right.mas_equalTo(self.contentView);
//    }];
//    // 箭头
//    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.right.mas_equalTo(-16);
//        make.centerY.equalTo(self.mainLab.mas_centerY);
//        make.width.height.mas_equalTo(22);
//    }];
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
}


@end
