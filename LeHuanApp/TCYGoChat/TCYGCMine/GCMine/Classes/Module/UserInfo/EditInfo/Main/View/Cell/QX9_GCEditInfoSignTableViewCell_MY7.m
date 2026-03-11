//
//  GCEditInfoSignTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoSignTableViewCell_MY7.h"
@interface QX9_GCEditInfoSignTableViewCell_MY7 ()
/** 签名 */
@property (nonatomic, strong) UILabel *signLab;
@end

@implementation QX9_GCEditInfoSignTableViewCell_MY7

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
        make.top.mas_equalTo(16);
//        make.bottom.mas_equalTo(-16);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    // 个性签名
    [self.signLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.mas_equalTo(self.mainLab.mas_bottom).mas_offset(12);
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.height.mas_greaterThanOrEqualTo(14);
        make.bottom.mas_equalTo(-16);
    }];
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
//    // 奖励
//    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(14);
//        make.height.mas_equalTo(20);
//        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
//        make.right.mas_lessThanOrEqualTo(-(104 + 4));
//    }];
    // 分割线
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.height.mas_equalTo(0.5);
        make.bottom.right.mas_equalTo(self.contentView);
    }];
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    self.signLab.text = itemModel.desc;
}

/** signLab */
-(UILabel *)signLab{
    if (!_signLab) {
        _signLab = [UILabel new];
        _signLab.textColor = GCColor_Text4;
        _signLab.font = GCFont_Regular(12);
        _signLab.numberOfLines = 0;
        [self.contentView addSubview:_signLab];
    }
    return _signLab;
}

@end
