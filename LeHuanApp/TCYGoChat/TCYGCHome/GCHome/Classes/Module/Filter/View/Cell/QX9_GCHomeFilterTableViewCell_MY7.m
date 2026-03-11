//
//  GCHomeFilterTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//

#import "QX9_GCHomeFilterTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCHomeFilterTableViewCell_MY7 ()
/** 主标题 */
@property (nonatomic, strong) UILabel *mainLab;
/** 副标题 */
@property (nonatomic, strong) UILabel *subLab;
/** 箭头 */
@property (nonatomic, strong) UIImageView *arrowImg;
/** 分割线 */
@property (nonatomic, strong) UIView *lineView;
@end

@implementation QX9_GCHomeFilterTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
-(void)setItemModel:(QX9_GCHomeFilterItemModel_MY7 *)itemModel{
    _itemModel = itemModel;
    self.mainLab.text = itemModel.mainTitle;
    self.subLab.text = itemModel.subTitle;
}

#pragma mark -- UI

-(void)configSubviews{
    [self mainLab];
    [self subLab];
    [self arrowImg];
    [self lineView];
}
#pragma mark -- lazy

/** mainLab */
-(UILabel *)mainLab{
    if (!_mainLab) {
        _mainLab = [UILabel new];
        _mainLab.textColor = GCColor_Text1;
        _mainLab.font = GCFont_Regular(16);
        [self.contentView addSubview:_mainLab];
        [_mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(16);
            make.centerY.equalTo(self.contentView.mas_centerY);
            make.height.mas_equalTo(22);
            make.width.mas_lessThanOrEqualTo(100);
        }];
    }
    return _mainLab;
}
/** subLab */
-(UILabel *)subLab{
    if (!_subLab) {
        _subLab = [UILabel new];
        _subLab.textAlignment = 2;
        _subLab.textColor = GCColor_Text1;
        _subLab.font = GCFont_Regular(14);
        [self.contentView addSubview:_subLab];
        [_subLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-40);
            make.height.mas_equalTo(20);
            make.centerY.equalTo(self.mainLab.mas_centerY);
        }];
    }
    return _subLab;
}

- (UIImageView *)arrowImg {
    if (!_arrowImg) {
        _arrowImg = [[UIImageView alloc] init];
        _arrowImg.image = [GCModuleService imageNamed:@"icon_arrow_list"];
        [self.contentView addSubview:self.arrowImg];
        [_arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.centerY.equalTo(self.mainLab.mas_centerY);
            make.width.height.mas_equalTo(22);
        }];
    }
    return _arrowImg;
}
/** lineView */
- (UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColor_Cell_Line;
        [self.contentView addSubview:_lineView];
        [_lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.height.mas_equalTo(0.5);
            make.bottom.right.mas_equalTo(self.contentView);
        }];
    }
    return _lineView;
}
@end
