//
//  GCUserInfoBaseCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//

#import "QX9_GCUserInfoBaseCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>


@interface QX9_GCUserInfoBaseCell_MY7 ()

/// 标题
@property (nonatomic, strong) UILabel * titleLab;
/// 右侧方向图标
@property (nonatomic, strong) UIImageView * rightArrowImgV;


/// 显示未设置描述
@property (nonatomic, strong) UILabel * desLab;


        

@end


@implementation QX9_GCUserInfoBaseCell_MY7

#pragma mark- Setting
- (void)setCanEdit:(BOOL)canEdit {
    _canEdit = canEdit;
    self.rightArrowImgV.hidden = !_canEdit;
}

/// 未设置的 默认显示
/// @param str 内容
- (void)setDesText:(NSString *)str title:(NSString *)title {
    self.desLab.hidden = NO;
    self.desLab.text = str;
    [self.desLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.right.equalTo(self.rightArrowImgV.mas_left);
        make.bottom.offset(-32);
    }];
    self.titleLab.text = title;
}

#pragma mark- init
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self.contentView addSubview:self.titleLab];
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.offset(16);
            make.right.offset(-16);
            make.top.offset(0);
        }];
        
        [self.contentView addSubview:self.rightArrowImgV];
        [self.rightArrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(16);
            make.right.offset(-16);
            make.centerY.equalTo(self.titleLab);
        }];
        
        [self.contentView addSubview:self.desLab];
        [self.desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.rightArrowImgV.mas_left);
            make.centerY.equalTo(self.titleLab);
        }];
        self.desLab.hidden = YES;
        
        self.canEdit = NO;
    }
    return self;
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text1;
        _titleLab.font = GCFont_Semibold(14);
    }
    return _titleLab;
}

- (UIImageView *)rightArrowImgV {
    if (!_rightArrowImgV) {
        _rightArrowImgV = [[UIImageView alloc] init];
        _rightArrowImgV.image = [GCMineModuleService imageNamed:@"userInfoRightArrow"];
        _rightArrowImgV.hidden = YES;
    }
    return _rightArrowImgV;
}


- (UILabel *)desLab {
   if (!_desLab) {
       _desLab = [[UILabel alloc] init];
       _desLab.textColor = GCColor_Text3;
       _desLab.font = GCFont_Regular(12);
   }
   return _desLab;
}

@end
