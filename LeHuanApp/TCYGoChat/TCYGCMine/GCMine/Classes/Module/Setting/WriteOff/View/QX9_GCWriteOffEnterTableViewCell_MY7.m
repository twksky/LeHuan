//
//  GCWriteOffEnterTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/5/31.
//

#import "QX9_GCWriteOffEnterTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCWriteOffListModel_MY7.h"

@interface QX9_GCWriteOffEnterTableViewCell_MY7()
/* 背景 */
@property(nonatomic,strong)UIView *bgView;
/* 图标 */
@property(nonatomic,strong)UIImageView *iconImg;
/* 主标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 副标题 */
@property(nonatomic,strong)UILabel *descLab;
/* 箭头 */
@property(nonatomic,strong)UIImageView *arrowImg;
/* 入口标题 */
@property(nonatomic,strong)UILabel *enterLab;
@end


@implementation QX9_GCWriteOffEnterTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data

-(void)setItemModel:(QX9_GCWriteOffListModel_MY7 *)itemModel{
    self.titLab.text = itemModel.title;
    self.descLab.text = itemModel.desc;
    self.enterLab.text = itemModel.enter;
    self.iconImg.image = [GCMineModuleService imageNamed:itemModel.icon];
    self.descLab.font = itemModel.type == GCWriteOffListEnterTypeFamily ? GCFont_Semibold(18) : GCFont_GilroyBold(18);
}
#pragma mark - UI

-(void)configSubview{
    // 背景
    [self.contentView addSubview:self.bgView];
    [self.bgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.equalTo(self.contentView);
        make.height.mas_equalTo(72);
        make.bottom.mas_equalTo(-16);
    }];
    // icon
    [self.bgView addSubview:self.iconImg];
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(54, 54));
        make.right.bottom.offset(0);
    }];
    // 主标题
    [self.bgView addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(11);
        make.height.mas_equalTo(16);
    }];
    // 副标题
    [self.bgView addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.equalTo(self.titLab.mas_bottom).mas_offset(10);
        make.bottom.mas_equalTo(-11);
    }];
    // 箭头
    [self.bgView addSubview:self.arrowImg];
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.size.mas_equalTo(CGSizeMake(16, 16));
        make.right.mas_equalTo(-16);
        make.centerY.offset(0);
    }];
    // 入口标题
    [self.bgView addSubview:self.enterLab];
    [self.enterLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.arrowImg.mas_left).mas_offset(-4);
        make.centerY.offset(0);
        make.height.mas_equalTo(16);
    }];
}

#pragma mark - lazy

-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = [UIColor whiteColor];
        GCViewRadius(_bgView, 10);
    }
    return _bgView;
}
-(UIImageView *)iconImg{
    if (!_iconImg) {
        _iconImg = [UIImageView new];
        _iconImg.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconImg;
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text4;
        _titLab.font = GCFont_Regular(14);
    }
    return _titLab;
}
-(UILabel *)descLab{
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text1;
        _descLab.font = GCFont_GilroyBold(18);// GCFont_Semibold(18)
    }
    return _descLab;
}
-(UIImageView *)arrowImg{
    if (!_arrowImg) {
        _arrowImg = [UIImageView new];
        _arrowImg.contentMode = UIViewContentModeScaleAspectFill;
        _arrowImg.image = [GCMineModuleService imageNamed:@"incomeBlackArrow"];
    }
    return _arrowImg;
}
-(UILabel *)enterLab{
    if (!_enterLab) {
        _enterLab = [UILabel new];
        _enterLab.textColor = GCColor_Text1;
        _enterLab.font = GCFont_Regular(14);
    }
    return _enterLab;
}
@end
