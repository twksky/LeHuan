//
//  GCTaskNotiCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/2/22.
//

#import "QX9_GCTaskNotiCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>

@interface QX9_GCTaskNotiCell_MY7 ()

@property (nonatomic, strong) UILabel * titleLab;
@property (nonatomic, strong) UIImageView * iconV;

 

        

@end

@implementation QX9_GCTaskNotiCell_MY7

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
    [self.contentView addSubview:self.iconV];
    [self.iconV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.offset(16);
        make.width.height.mas_equalTo(20);
    }];
    [self.contentView addSubview:self.titleLab];
    [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.offset(0);
        make.left.equalTo(self.iconV.mas_right).offset(8);
        make.right.offset(-16);
    }];
}

#pragma mark- Getting
- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.textColor = GCColor_Text4;
        _titleLab.font = GCFont_Regular(12);
    }
    return _titleLab;
}
        
 
- (UIImageView *)iconV {
    if (!_iconV) {
        _iconV = [[UIImageView alloc] init];
        _iconV.image = [GCMineModuleService imageNamed:@"taskNoti"];
        _iconV.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _iconV;
}

@end
