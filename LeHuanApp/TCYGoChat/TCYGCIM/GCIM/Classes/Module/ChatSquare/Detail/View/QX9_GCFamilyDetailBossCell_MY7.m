//
//  GCFamilyDetailBossCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//

#import "QX9_GCFamilyDetailBossCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCIMModuleService.h>
 
#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/NSDate+Extension.h>

@interface QX9_GCFamilyDetailBossCell_MY7 ()

/// 头像
@property (nonatomic, strong) UIImageView * headerV;

/// 名称
@property (nonatomic, strong) UILabel * nameLab;

/// 标签
@property (nonatomic, strong) UIView * signV;

/// 角色
@property (nonatomic, strong) YYLabel * roleSignLab;

/// 右侧图标
@property (nonatomic, strong) UIImageView * rightArrow;

        
@end


@implementation QX9_GCFamilyDetailBossCell_MY7

- (void)setCellData:(GCFamilyMemberModel *)data {
    [self.headerV sd_setImageWithURL:[NSURL URLWithString:[data.info.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
    self.nameLab.text = data.info.disPlayName;
    self.roleSignLab.text = @"族长";
    
    GCSetRedUserName(data.info,self.nameLab);
    
    //添加sign
        BOOL isMale = (data.info.gender != GCGenderTypeMale)?NO:YES;
        NSMutableArray * signDataArr = [NSMutableArray array];
        [signDataArr addObject:@{@"type":isMale?@(GCSignViewTypeAgeMale):@(GCSignViewTypeAgeFemale),@"value":[NSDate getAgeWithTimeStap:data.info.birthDay]}];
//        if (data.info.wealth.level > 0) {
//            [signDataArr addObject:@{@"type":@(GCSignViewTypeRich),@"value": [NSString stringWithFormat:@"%@",@(data.info.wealth.level)]}];
//        }
//        if (data.info.charm.level > 0) {
//            [signDataArr addObject:@{@"type":@(GCSignViewTypeFavorite),@"value": [NSString stringWithFormat:@"%@",@(data.info.charm.level)]}];
//        }

        if (data.info.noble) {
            [signDataArr addObject:@{@"type":@(GCSignViewTypeNoble),@"value":data.info.noble.name,@"iconUrl":data.info.noble.icon?:@""}];
        }

      QX9_GCSignView_MY7 * signNext = nil;
        [self.signV.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
        for (int i = 0; i < signDataArr.count; i ++) {
            NSDictionary * signDic = signDataArr[i];
            
            QX9_GCSignView_MY7 * signItem = [[QX9_GCSignView_MY7 alloc] init];
            [signItem setDataWithType:[signDic[@"type"] intValue] level:signDic[@"value"] iconUrl:signDic[@"iconUrl"]];
            [self.signV addSubview:signItem];
            [signItem mas_makeConstraints:^(MASConstraintMaker *make) {
                if (signNext) {
                    make.left.equalTo(signNext.mas_right).offset(5);
                } else {
                    make.left.offset(0);
                }
                make.bottom.offset(0);
            }];
            signNext = signItem;
            
            if (i == (signDataArr.count - 1)) {
                [signItem mas_updateConstraints:^(MASConstraintMaker *make) {
                    make.right.offset(-5);
                }];
            }
            
            [signItem setClickBlk:^(GCSignViewType type) {
                //[weakSelf signClickWithType:type];
            }];
        }
    
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [self.contentView addSubview:self.headerV];
    [self.headerV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(16);
        make.top.offset(9);
        make.width.height.mas_equalTo(50);
        make.bottom.offset(-9);
    }];
    self.headerV.layer.cornerRadius = 6;
    self.headerV.clipsToBounds = YES;
    
    [self.contentView addSubview:self.rightArrow];
    [self.rightArrow mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.offset(-16);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(22);
    }];
    
    [self.contentView addSubview:self.roleSignLab];
    [self.roleSignLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(self.rightArrow.mas_left);
        make.centerY.offset(0);
    }];
    self.roleSignLab.layer.cornerRadius = 3;
    self.roleSignLab.clipsToBounds = YES;
    
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerV.mas_right).offset(12);
        make.top.equalTo(self.headerV);
        make.right.lessThanOrEqualTo(self.roleSignLab.mas_left).offset(-10);
    }];
   
    
    [self.contentView addSubview:self.signV];
    [self.signV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerV.mas_right).offset(12);
        make.height.mas_equalTo(25);
        make.bottom.equalTo(self.headerV).offset(-3);
    }];
    
    
}

#pragma mark- Getting


- (UIImageView *)headerV {
    if (!_headerV) {
        _headerV = [[UIImageView alloc] init];
        _headerV.backgroundColor = GCColor_Background;
        _headerV.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _headerV;
}
        
 
- (UILabel *)nameLab {
    if (!_nameLab) {
        _nameLab = [[UILabel alloc] init];
        _nameLab.textColor = GCColor_Text1;
        _nameLab.font = GCFont_Regular(14);
    }
    return _nameLab;
}
        
 
- (UIView *)signV {
    if (!_signV) {
        _signV = [[UIView alloc] init];
    }
    return _signV;
}
        
 
- (YYLabel *)roleSignLab {
    if (!_roleSignLab) {
        _roleSignLab = [[YYLabel alloc] init];
        _roleSignLab.textColor = [UIColor whiteColor];
        _roleSignLab.font = GCFont_Regular(9);
        _roleSignLab.backgroundColor = GCColor_Red;
        _roleSignLab.textContainerInset = UIEdgeInsetsMake(0, 3, 0, 3);
    }
    return _roleSignLab;
}
        
 
- (UIImageView *)rightArrow {
    if (!_rightArrow) {
        _rightArrow = [[UIImageView alloc] init];
        _rightArrow.image = [GCIMModuleService imageNamed:@"setting_icon_next_gray"];
    }
    return _rightArrow;
}


@end
