//
//  GCAudioPlayRoomInfoSwitchTableViewCell.m
//  GCRoom
//
//  Created by pst on 2022/6/22.
//

#import "QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7()
/* 上圆角 */
@property(nonatomic,strong)UIView *topCorView;
/* 下圆角 */
@property(nonatomic,strong)UIView *bottomCorView;
/* 无圆角 */
@property(nonatomic,strong)UIView *bgView;
/* 分割线 */
@property(nonatomic,strong)UIView *lineView;
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/* 副标题 */
@property(nonatomic,strong)UILabel *descLab;
/// 开关按钮
@property (nonatomic, strong) UISwitch * switchV;
@end
@implementation QX9_GCAudioPlayRoomInfoSwitchTableViewCell_MY7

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
        }
            break;
        case GCAudioPlayRoomInfoCellCornerTypeBottom:
        {
            self.topCorView.hidden = YES;
            self.bottomCorView.hidden = NO;
            self.bgView.hidden = YES;
        }
            break;
        case GCAudioPlayRoomInfoCellCornerTypeNone:
        {
            self.topCorView.hidden = YES;
            self.bottomCorView.hidden = YES;
            self.bgView.hidden = NO;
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
    // 开关
    [self.switchV setOn:model.isSwitch];
}

#pragma mark - UI

-(void)configSubview{
    // 上圆角
    [self topCorView];
    // 下圆角
    [self bottomCorView];
    // 无圆角
    [self bgView];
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
        make.top.mas_equalTo(9);
        make.height.mas_equalTo(22);
    }];
    // 副标题
    [self.contentView addSubview:self.descLab];
    [self.descLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(22);
        make.top.equalTo(self.titLab.mas_bottom).mas_offset(4);
        make.height.mas_equalTo(16);
    }];
    [self.contentView addSubview:self.switchV];
    [self.switchV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-22);
        make.centerY.equalTo(self.titLab);
    }];
}
-(UIView *)topCorView{
    if (!_topCorView) {
        _topCorView = [[UIView alloc] initWithFrame:CGRectMake(12, 0, Screen_W - 12 * 2, 58)];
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
        _bottomCorView = [[UIView alloc] initWithFrame:CGRectMake(12, 0, Screen_W - 12 * 2, 58)];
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
        _descLab.font = GCFont_Regular(11);
    }
    return _descLab;
}
- (UISwitch *)switchV {
    if (!_switchV) {
        _switchV = [[UISwitch alloc] init];
//        _switchV.tintColor = GCColor_Background;
        _switchV.onTintColor = GCColor_Red;
        [_switchV addTarget:self action:@selector(switchChange:) forControlEvents:UIControlEventTouchUpInside];
        [_switchV setOn:YES];
    }
    return _switchV;
}

#pragma mark - event
// 开关
- (void)switchChange:(UISwitch *)sender {
    !self.switchChangeHandler ?: self.switchChangeHandler(sender.isOn,self.model);
}
@end
