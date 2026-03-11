//
//  GCGuardListTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/3/1.
//

#import "QX9_GCGuardListTableViewCell_MY7.h"
#import "QX9_GCGuardListProgressView_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCGuardListTableViewCell_MY7()

/* 上圆角 */
@property(nonatomic,strong)UIView *topCorView;
/* 下圆角 */
@property(nonatomic,strong)UIView *bottomCorView;
/* 背景view */
@property(nonatomic,strong)UIView *bgView;
/* 头像 */
@property(nonatomic,strong)UIImageView *headerImg;
/* 昵称 */
@property(nonatomic,strong)UILabel *nicknameLab;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
/* 进度条 */
@property(nonatomic,strong)QX9_GCGuardListProgressView_MY7 *proView;
/* 守护的天数 */
@property(nonatomic,strong)UILabel *dayLab;
/* 亲密度等级 */
@property(nonatomic,strong)UIButton *levelBtn;


@end

@implementation QX9_GCGuardListTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
/*
 * 更新data
 * 守护信息：guardianModel
 * 当前row的arr
 * 当前的索引
 */
-(void)updateWithGuardianModel:(GCGuardianModel *)guardianModel rowArr:(NSMutableArray *)rowArr indexPath:(NSIndexPath *)indexPath{
    // 设置UI
    [self setupMasCornerWithRowArr:rowArr indexPath:indexPath];
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[guardianModel.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    // 昵称
    // 昵称贵族红名
    self.nicknameLab.text = guardianModel.user.disPlayName;
    if ([guardianModel.user getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    // 性别年龄
    GCSignViewType ageType = guardianModel.user.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    NSString *age = [NSDate getAgeWithTimeStap:guardianModel.user.birthDay];
    [self.sexAgeView setDataWithType:ageType level:age iconUrl:@""];
    // 进度条
    [self.proView updateWithFullWith:(Screen_W - 78 - 20 - 16 * 2) guardianModel:guardianModel];
    
    // 正在守护我的
    if (guardianModel.inGuard == YES) {
        // 守护天数
        self.dayLab.text = [NSString stringWithFormat:@"已守护：%d天",guardianModel.days];
        self.levelBtn.hidden = guardianModel.level.level > 0 ? NO : YES;
    }
    else{
        // 曾经守护过我的
        if (guardianModel.hasGuard == YES) {
            // 守护天数
            self.dayLab.text = [NSString stringWithFormat:@"曾守护：%d天",guardianModel.days];
            self.levelBtn.hidden = YES;
        }
        // 未守护过我的
        else{
            // 守护天数
            self.dayLab.text = [NSString stringWithFormat:@"还差 %.f 亲密度即可守护",ceilf(guardianModel.gap/100.0f)];
            self.levelBtn.hidden = YES;
        }
    }
   
    // 亲密度等级
    [self.levelBtn setTitle:[NSString stringWithFormat:@"Lv%d %@",guardianModel.level.level,guardianModel.level.name] forState:0];
}
#pragma mark - action
// 设置背景圆角约束
-(void)setupMasCornerWithRowArr:(NSMutableArray *)rowArr indexPath:(NSIndexPath *)indexPath{
    // 只有一个cell
    if (rowArr.count == 1) {
        // 背景
        self.bgView.backgroundColor = UIColor.clearColor;
        [self.bgView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(10);
        }];
        // 顶部圆角
        self.topCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 46);
        self.topCorView.hidden = NO;
        UIBezierPath * TmaskPath = [UIBezierPath bezierPathWithRoundedRect:self.topCorView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(20, 20)];
            CAShapeLayer *TmaskLayer = [[CAShapeLayer alloc]init];
            TmaskLayer.frame = self.topCorView.bounds;
            TmaskLayer.path = TmaskPath.CGPath;
        self.topCorView.layer.mask = TmaskLayer;
        // 底部圆角
        self.bottomCorView.frame = CGRectMake(16, 10 + 10 + 72 - 46, Screen_W - 16 * 2, 46);
        self.bottomCorView.hidden = NO;
        UIBezierPath * BmaskPath = [UIBezierPath bezierPathWithRoundedRect:self.bottomCorView.bounds byRoundingCorners:UIRectCornerBottomLeft| UIRectCornerBottomRight cornerRadii:CGSizeMake(20, 20)];
            CAShapeLayer *BmaskLayer = [[CAShapeLayer alloc]init];
            BmaskLayer.frame = self.bottomCorView.bounds;
            BmaskLayer.path = BmaskPath.CGPath;
        self.bottomCorView.layer.mask = BmaskLayer;
    }
    // 多个cell
    else{
        // 中间的cell
        if (indexPath.row != 0 && indexPath.row != rowArr.count - 1) {
            // 背景
            self.bgView.backgroundColor = UIColor.whiteColor;
            [self.bgView mas_updateConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(0);
            }];
            // 顶部圆角
            self.topCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 0);
            self.topCorView.hidden = YES;
            // 底部圆角
            self.bottomCorView.frame = CGRectMake(16, 10, Screen_W - 16 * 2, 0);
            self.bottomCorView.hidden = YES;
        }
        else{
            // 第一个
            if (indexPath.row == 0) {
                // 背景
                self.bgView.backgroundColor = UIColor.clearColor;
                [self.bgView mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(10);
                }];
                // 顶部圆角
                self.topCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 10 + 72);
                self.topCorView.hidden = NO;
                UIBezierPath * TmaskPath = [UIBezierPath bezierPathWithRoundedRect:self.topCorView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(20, 20)];
                    CAShapeLayer *TmaskLayer = [[CAShapeLayer alloc]init];
                    TmaskLayer.frame = self.topCorView.bounds;
                    TmaskLayer.path = TmaskPath.CGPath;
                self.topCorView.layer.mask = TmaskLayer;
                // 底部圆角
                self.bottomCorView.frame = CGRectMake(16, 10, Screen_W - 16 * 2, 0);
                self.bottomCorView.hidden = YES;
            }
            // 最后一个
            else{
                // 背景
                self.bgView.backgroundColor = UIColor.clearColor;
                [self.bgView mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.top.mas_equalTo(0);
                }];
                // 顶部圆角
                self.topCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 0);
                self.topCorView.hidden = YES;
                // 底部圆角
                self.bottomCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 10 + 72);
                self.bottomCorView.hidden = NO;
                UIBezierPath * BmaskPath = [UIBezierPath bezierPathWithRoundedRect:self.bottomCorView.bounds byRoundingCorners:UIRectCornerBottomLeft| UIRectCornerBottomRight cornerRadii:CGSizeMake(20, 20)];
                    CAShapeLayer *BmaskLayer = [[CAShapeLayer alloc]init];
                    BmaskLayer.frame = self.bottomCorView.bounds;
                    BmaskLayer.path = BmaskPath.CGPath;
                self.bottomCorView.layer.mask = BmaskLayer;
            }
        }
    }
    
}
#pragma mark - UI

-(void)configSubview{
    self.backgroundColor = [UIColor clearColor];
    [self topCorView];
    [self bottomCorView];
    [self bgView];
    [self nicknameLab];
    [self sexAgeView];
    [self proView];
    [self dayLab];
    [self levelBtn];
}

#pragma mark - lazy
// 上圆角
-(UIView *)topCorView{
    if (!_topCorView) {
        _topCorView = [UIView new];
        _topCorView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_topCorView];
    }
    return _topCorView;
}
// 下圆角
-(UIView *)bottomCorView{
    if (!_bottomCorView) {
        _bottomCorView = [UIView new];
        _bottomCorView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_bottomCorView];
    }
    return _bottomCorView;
}

-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
//        _bgView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.top.mas_equalTo(0);
            make.height.mas_equalTo(72);
        }];
    }
    return _bgView;
}
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_headerImg, 25);
        [self.bgView addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(50, 50));
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.left.mas_equalTo(16);
        }];
    }
    return _headerImg;
}
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(14);
        [self.bgView addSubview:_nicknameLab];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.headerImg.mas_right).mas_offset(12);
            make.top.equalTo(self.headerImg.mas_top);
            make.height.mas_equalTo(18);
        }];
    }
    return _nicknameLab;
}
- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
        [self.bgView addSubview:_sexAgeView];
        [_sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_right).mas_offset(1.5);
            make.centerY.equalTo(self.nicknameLab.mas_centerY);
        }];
    }
    return _sexAgeView;
}
- (QX9_GCGuardListProgressView_MY7 *)proView {
    if (!_proView) {
        _proView = [[QX9_GCGuardListProgressView_MY7 alloc] init];
        [self.bgView addSubview:_proView];
        [_proView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_left);
            make.height.mas_equalTo(12);
            make.width.mas_equalTo((Screen_W - 78 - 20 - 16 * 2));
            make.top.equalTo(self.nicknameLab.mas_bottom).mas_offset(5);
        }];
    }
    return _proView;
}
-(UILabel *)dayLab{
    if (!_dayLab) {
        _dayLab = [UILabel new];
        _dayLab.textColor = GCColor_Text4;
        _dayLab.font = GCFont_Regular(11);
        [self.bgView addSubview:_dayLab];
        [_dayLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_left);
            make.top.equalTo(self.proView.mas_bottom).mas_offset(5);
            make.height.mas_equalTo(16);
        }];
    }
    return _dayLab;
}
-(UIButton *)levelBtn{
    if (!_levelBtn) {
        _levelBtn = [UIButton new];
        [_levelBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
        [_levelBtn setBackgroundColor:GCColorFromString(@"FFF4F8")];
        _levelBtn.titleLabel.font = GCFont_Regular(9);
        GCViewRadius(_levelBtn, 5);
        _levelBtn.userInteractionEnabled = NO;
        _levelBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 5);
        [self.bgView addSubview:_levelBtn];
        [_levelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-20);
            make.height.mas_equalTo(12);
            make.centerY.equalTo(self.dayLab.mas_centerY);
        }];
    }
    return _levelBtn;
}
@end
