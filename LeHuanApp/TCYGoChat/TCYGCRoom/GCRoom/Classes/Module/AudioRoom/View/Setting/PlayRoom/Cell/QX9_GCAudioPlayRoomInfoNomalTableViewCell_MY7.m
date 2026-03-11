//
//  GCAudioPlayRoomInfoNomalTableViewCell.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7()
/* 上圆角 */
@property(nonatomic,strong)UIView *topCorView;
/* 下圆角 */
@property(nonatomic,strong)UIView *bottomCorView;
/* 无圆角 */
@property(nonatomic,strong)UIView *bgView;
/* 下圆角 */
@property(nonatomic,strong)UIView *bothCorView;
/* 分割线 */
@property(nonatomic,strong)UIView *lineView;
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 副标题 */
@property(nonatomic,strong)UILabel *descLab;
/* 箭头 */
@property(nonatomic,strong)UIImageView *arrowImg;
@end

@implementation QX9_GCAudioPlayRoomInfoNomalTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
-(void)setModel:(QX9_GCAudioPlayRoomInfoCellModel_MY7 *)model{
    _model = model;
    // 圆角
    switch (model.cornerType) {
        case GCAudioPlayRoomInfoCellCornerTypeTop:
        {
            self.topCorView.hidden = NO;
            self.bottomCorView.hidden = YES;
            self.bgView.hidden = YES;
            self.bothCorView.hidden = YES;
        }
            break;
        case GCAudioPlayRoomInfoCellCornerTypeBottom:
        {
            self.topCorView.hidden = YES;
            self.bottomCorView.hidden = NO;
            self.bgView.hidden = YES;
            self.bothCorView.hidden = YES;
        }
            break;
        case GCAudioPlayRoomInfoCellCornerTypeNone:
        {
            self.topCorView.hidden = YES;
            self.bottomCorView.hidden = YES;
            self.bgView.hidden = NO;
            self.bothCorView.hidden = YES;
        }
            break;
        case GCAudioPlayRoomInfoCellCornerTypeBoth:
        {
            self.topCorView.hidden = YES;
            self.bottomCorView.hidden = YES;
            self.bgView.hidden = YES;
            self.bothCorView.hidden = NO;
        }
            break;
            
            
        default:
            break;
    }
    // 分割线
    self.lineView.hidden = !model.isLine;
    // 主标题
    self.titLab.text = model.title;
    // 副标题
    self.descLab.text = model.desc;
}
#pragma mark - UI

-(void)configSubview{
    // 上圆角
    [self topCorView];
    // 下圆角
    [self bottomCorView];
    // 无圆角
    [self bgView];
    // 两边圆角
    [self bothCorView];
    // 分割线
    [self.contentView addSubview:self.lineView];
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(12);
        make.right.mas_equalTo(-12);
        make.height.mas_equalTo(1);
        make.bottom.offset(0);
    }];
    // 标题
    [self.contentView addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(22);
        make.centerY.equalTo(self.contentView);
        make.height.mas_equalTo(22);
    }];
    // 副标题
    [self.contentView addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-44);
        make.centerY.equalTo(self.contentView);
        make.height.mas_equalTo(22);
    }];
    // 箭头
    [self.contentView addSubview:self.arrowImg];
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-22);
        make.centerY.equalTo(self.contentView);
        make.width.height.mas_equalTo(22);
    }];
}
-(UIView *)topCorView{
    if (!_topCorView) {
        _topCorView = [[UIView alloc] initWithFrame:CGRectMake(12, 0, Screen_W - 12 * 2, 40)];
        _topCorView.backgroundColor = GCColor_Text7;
        [self.contentView addSubview:_topCorView];
        UIBezierPath * TmaskPath = [UIBezierPath bezierPathWithRoundedRect:_topCorView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(20, 20)];
            CAShapeLayer *TmaskLayer = [[CAShapeLayer alloc]init];
            TmaskLayer.frame = _topCorView.bounds;
            TmaskLayer.path = TmaskPath.CGPath;
        _topCorView.layer.mask = TmaskLayer;
    }
    return _topCorView;
}
-(UIView *)bottomCorView{
    if (!_bottomCorView) {
        _bottomCorView = [[UIView alloc] initWithFrame:CGRectMake(12, 0, Screen_W - 12 * 2, 40)];
        _bottomCorView.backgroundColor = GCColor_Text7;
        [self.contentView addSubview:_bottomCorView];
        UIBezierPath * TmaskPath = [UIBezierPath bezierPathWithRoundedRect:_bottomCorView.bounds byRoundingCorners:UIRectCornerBottomLeft | UIRectCornerBottomRight cornerRadii:CGSizeMake(20, 20)];
            CAShapeLayer *TmaskLayer = [[CAShapeLayer alloc]init];
            TmaskLayer.frame = _bottomCorView.bounds;
            TmaskLayer.path = TmaskPath.CGPath;
        _bottomCorView.layer.mask = TmaskLayer;
    }
    return _bottomCorView;
}
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = GCColor_Text7;
        [self.contentView addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.offset(0);
            make.left.mas_equalTo(12);
            make.right.mas_equalTo(-12);
        }];
    }
    return _bgView;
}
-(UIView *)bothCorView{
    if (!_bothCorView) {
        _bothCorView = [UIView new];
        _bothCorView.backgroundColor = GCColor_Text7;
        GCViewRadius(_bothCorView, 20);
        [self.contentView addSubview:_bothCorView];
        [_bothCorView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.bottom.offset(0);
            make.left.mas_equalTo(12);
            make.right.mas_equalTo(-12);
        }];
    }
    return _bothCorView;
}
-(UIView *)lineView{
    if (!_lineView) {
        _lineView = [UIView new];
        _lineView.backgroundColor = GCColorFromStringA(@"0C101B", 0.05);
        
    }
    return _lineView;
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Regular(14);
    }
    return _titLab;
}
-(UILabel *)descLab{
    if (!_descLab) {
        _descLab = [UILabel new];
        _descLab.textColor = GCColor_Text4;
        _descLab.font = GCFont_Regular(12);
        _descLab.textAlignment = 2;
    }
    return _descLab;
}
- (UIImageView *)arrowImg {
    if (!_arrowImg) {
        _arrowImg = [[UIImageView alloc] init];
        _arrowImg.image = [GCModuleService imageNamed:@"icon_arrow_list"];
    }
    return _arrowImg;
}
@end
