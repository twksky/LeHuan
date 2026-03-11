//
//  GCEditInfoHeaderTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoHeaderTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCEditInfoHeaderTableViewCell_MY7 ()
/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;
@end

@implementation QX9_GCEditInfoHeaderTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    // 主标题
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(26);
        make.bottom.mas_equalTo(-26);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(14);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.headerImg.mas_left).mas_offset(-6);
        make.height.mas_equalTo(20);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(22);
    }];
    // 头像
    [self.headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(50);
    }];
}
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    
    // 标题
    self.mainLab.textColor = GCColor_Text1;
    self.mainLab.font = GCFont_Semibold(16);
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:itemModel.avatar] placeholderImage:PlaceholderImage_UserAvatar];
    // 奖励
    self.awardLab.text = itemModel.award;
    // 审核状态
    self.subLab.textColor = GCColor_Text4;
    self.subLab.text = itemModel.subTitle;
}

#pragma mark -- lazy

/** headerImg */
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_headerImg, 6);
        [self.contentView addSubview:_headerImg];
    }
    return _headerImg;
}


@end
