//
//  GCUserInfoFamilyCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoFamilyCell_MY7.h"

 
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

#import "TCYGCBordLabel.h"
#import "QX9_GCFamilyLevelView_MY7.h"

@interface QX9_GCUserInfoFamilyCell_MY7 ()

/// 家族图标
@property (nonatomic, strong) UIImageView * iconImgV;
/// 家族等级
@property (nonatomic, strong) QX9_GCFamilyLevelView_MY7 * levelLab;

/// 家族名称
@property (nonatomic, strong) UILabel * nameLab;

/// 家族头像
@property (nonatomic, strong) UIImageView * familyHeaderImgV;

@end

@implementation QX9_GCUserInfoFamilyCell_MY7


/// 设置数据
/// @param family 数据
- (void)setCellData:(GCFamilyModel *)family title:(NSString *)title {
    self.titleLab.text = title;
    
    self.levelLab.level =  family.level.level;
    self.nameLab.text = family.name;

//    [self.familyHeaderImgV sd_setImageWithURL:[NSURL URLWithString:family.avatar] placeholderImage:PlaceholderImage_Default];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [self.contentView addSubview:self.iconImgV];
    [self.iconImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLab.mas_bottom).offset(12);
        make.left.offset(16);
        make.width.height.mas_equalTo(@26);
        make.bottom.offset(-30);
    }];
    [self.contentView addSubview:self.levelLab];
    [self.levelLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.iconImgV);
      
    }];
    
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.iconImgV);
        make.left.equalTo(self.iconImgV.mas_right).offset(4);
        make.right.lessThanOrEqualTo(@(-16));
    }];
    
    [self.contentView addSubview:self.familyHeaderImgV];
    [self.familyHeaderImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.iconImgV);
        make.right.offset(-16);
        make.width.height.mas_equalTo(25);
    }];
    self.familyHeaderImgV.hidden = YES;
    
}

#pragma mark- Getting

- (UIImageView *)iconImgV {
    if (!_iconImgV) {
        _iconImgV = [[UIImageView alloc] init];
//        _iconImgV.image = [GCMineModuleService imageNamed:@"userInfoFamilyLevel"];
    }
    return _iconImgV;
}

- (QX9_GCFamilyLevelView_MY7 *)levelLab {
    if (!_levelLab) {
        _levelLab = [[QX9_GCFamilyLevelView_MY7 alloc] init];
    }
    return _levelLab;
}

- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [[UILabel alloc] init];
        _nameLab.textColor = GCColor_Text1;
        _nameLab.font = GCFont_Regular(14);
    }
    return _nameLab;
}

- (UIImageView *)familyHeaderImgV {
    if (!_familyHeaderImgV) {
        _familyHeaderImgV = [[UIImageView alloc] init];
        _familyHeaderImgV.layer.cornerRadius = 3;
        _familyHeaderImgV.clipsToBounds = YES;
    }
    return _familyHeaderImgV;
}


@end
