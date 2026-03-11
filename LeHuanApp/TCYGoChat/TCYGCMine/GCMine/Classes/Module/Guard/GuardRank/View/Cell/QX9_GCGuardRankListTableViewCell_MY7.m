//
//  GCGuardRankListTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/2/26.
//

#import "QX9_GCGuardRankListTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCSignView_MY7.h>
#import "QX9_GCGuardianListModel_MY7.h"

@interface QX9_GCGuardRankListTableViewCell_MY7()
/* 顶部圆角 */
@property(nonatomic,strong)UIView *headCorView;
/* 背景view */
@property(nonatomic,strong)UIView *bgView;
/* 序号 */
@property(nonatomic,strong)UILabel *numLab;
/* 头像 */
@property(nonatomic,strong)UIImageView *headerImg;
/* 昵称 */
@property(nonatomic,strong)UILabel *nicknameLab;
//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;

/* 亲密度 */
@property(nonatomic,strong)UILabel *intimacyNumLab;
/* 亲密度 */
@property(nonatomic,strong)UILabel *intimacyLab;
@end

@implementation QX9_GCGuardRankListTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
-(void)updateWithIndexpath:(NSIndexPath *)indexPath model:(GCGuardianModel *)model guardianModel:(GCGuardianModel *)guardianModel{
    // 第一个cell需要圆角
    if (indexPath.row == 0) {
        // 顶部圆角
        self.headCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 10 + 54);
        self.headCorView.hidden = NO;
        UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:self.headCorView.bounds byRoundingCorners:UIRectCornerTopLeft | UIRectCornerTopRight cornerRadii:CGSizeMake(26, 26)];
            CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
            maskLayer.frame = self.headCorView.bounds;
            maskLayer.path = maskPath.CGPath;
        self.headCorView.layer.mask = maskLayer;
        // bgView
        self.bgView.backgroundColor = [UIColor clearColor];
        [self.bgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.bottom.equalTo(self.contentView);
            make.top.mas_equalTo(10);
        }];
    }
    else{
        // 顶部圆角
        self.headCorView.frame = CGRectMake(16, 0, Screen_W - 16 * 2, 0);
        self.headCorView.hidden = YES;
        // bgView
        self.bgView.backgroundColor = [UIColor whiteColor];
        [self.bgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.top.bottom.equalTo(self.contentView);
        }];
    }
    // 序号
    if (guardianModel) {
        self.numLab.text = [NSString stringWithFormat:@"%ld",indexPath.row + 2];
    }
    else{
        self.numLab.text = [NSString stringWithFormat:@"%ld",indexPath.row + 1];
    }
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    
    // 昵称贵族红名
    if ([model.user getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    self.nicknameLab.text = model.user.disPlayName;
    if (model.user.nickname.length > 6) {
        NSString *nickname = [model.user.disPlayName substringToIndex:6];
        self.nicknameLab.text = [NSString stringWithFormat:@"%@...",nickname];
    }
    // 年龄
    GCSignViewType ageType = model.user.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    NSString *age = [NSDate getAgeWithTimeStap:model.user.birthDay];
    [self.sexAgeView setDataWithType:ageType level:age iconUrl:@""];
    // 亲密度
    self.intimacyNumLab.text = [NSString stringWithFormat:@"%.f",floorf(model.intimacy/100.0)];
}
#pragma mark - UI

-(void)configSubview{
    self.backgroundColor = UIColor.clearColor;
    self.contentView.backgroundColor = UIColor.clearColor;
    [self headCorView];
    [self bgView];
    [self numLab];
    [self headerImg];
    [self nicknameLab];
    [self sexAgeView];
    [self intimacyNumLab];
    [self intimacyLab];
}
#pragma mark - lazy

-(UIView *)headCorView{
    if (!_headCorView) {
        _headCorView = [UIView new];
        _headCorView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_headCorView];
    }
    return _headCorView;
}
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = [UIColor whiteColor];
        [self.contentView addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.top.bottom.equalTo(self.contentView);
        }];
    }
    return _bgView;
}
-(UILabel *)numLab{
    if (!_numLab) {
        _numLab = [UILabel new];
        _numLab.textColor = GCColor_Text4;
        _numLab.textAlignment = 1;
        _numLab.font = GCFont_GilroyExtraBoldItalic(14);
        [self.bgView addSubview:_numLab];
        [_numLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.height.mas_equalTo(16);
            make.width.mas_greaterThanOrEqualTo(16);
        }];
    }
    return _numLab;
}
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_headerImg, 15);
        [self.bgView addSubview:_headerImg];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(30, 30));
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.left.equalTo(self.numLab.mas_right).mas_offset(6);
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
            make.left.equalTo(self.headerImg.mas_right).mas_offset(6);
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.height.mas_equalTo(22);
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
            make.centerY.equalTo(self.bgView.mas_centerY);
        }];
    }
    return _sexAgeView;
}
-(UILabel *)intimacyNumLab{
    if (!_intimacyNumLab) {
        _intimacyNumLab = [UILabel new];
        _intimacyNumLab.textColor = GCColor_Text1;
        _intimacyNumLab.font = GCFont_GilroyRegular(12);
        _intimacyNumLab.textAlignment = 2;
        [self.bgView addSubview:_intimacyNumLab];
        [_intimacyNumLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.top.mas_equalTo(13);
            make.height.mas_equalTo(16);
        }];
    }
    return _intimacyNumLab;
}
-(UILabel *)intimacyLab{
    if (!_intimacyLab) {
        _intimacyLab = [UILabel new];
        _intimacyLab.textColor = GCColor_Text4;
        _intimacyLab.font = GCFont_Regular(11);
        _intimacyLab.textAlignment = 2;
        _intimacyLab.text = @"亲密度";
        [self.bgView addSubview:_intimacyLab];
        [_intimacyLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.bottom.mas_equalTo(-13);
            make.height.mas_equalTo(12);
        }];
    }
    return _intimacyLab;
}

@end
