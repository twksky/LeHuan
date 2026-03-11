//
//  GCMineTaskScrCell.m
//  GCMine
//
//  Created by Yufei on 2022/1/14.
//

#import "QX9_GCMineTaskScrCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCMineTaskScrCell_MY7 ()

@property (nonatomic, strong) UILabel * titleLab;
@property (nonatomic, strong) UIImageView * iconV;

 

        

@end

@implementation QX9_GCMineTaskScrCell_MY7

- (void)setContent:(NSString *)content {
    _content = content;
    self.titleLab.text = content;
}

- (instancetype)initWithReuseIdentifier:(NSString *)reuseIdentifier
{
    self = [super initWithReuseIdentifier:reuseIdentifier];
    if (self) {
        [self setupUI];
    }
    return self;
}

// cell 高度30
- (void)setupUI
{
//    [self.contentView addSubview:self.iconV];
//    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
//        make.centerY.offset(0);
//        make.right.offset(0);
//        make.width.height.mas_equalTo(20);
//    }];
    [self.contentView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
//        make.right.equalTo(self.iconV.mas_left).offset(-5);
        make.right.offset(0);
    }];
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Red;
        _titleLab.font = GCFont_Regular(12);
    }
    return _titleLab;
}
        
 
- (UIImageView *)iconV {
    if (!_iconV) {
        _iconV = [[UIImageView alloc] init];
        _iconV.image = [GCMineModuleService imageNamed:@"mine_task"];
        _iconV.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _iconV;
}

@end
