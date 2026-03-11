//
//  GCBlackCell.m
//  AFBrowser
//
//  Created by Yufei on 2022/1/29.
//

#import "QX9_GCBlackCell_MY7.h"
 
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCMineModuleService.h>
#import <GCPublic/NSDate+Extension.h>

@interface QX9_GCBlackCell_MY7 ()

/// 头像
@property (nonatomic, strong) UIImageView * headerV;

/// 名称
@property (nonatomic, strong) UILabel * nameLab;

/// 拉黑时间
@property (nonatomic, strong) UILabel * blackTimeLab;
    

@end


@implementation QX9_GCBlackCell_MY7
/// 设置数据
/// @param item 数据
- (void)setCellData:(GCBlackUserItem *)item {
    [self.headerV sd_setImageWithURL:[NSURL URLWithString:[item.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_Default];
 
    self.nameLab.text = item.user.nickname;
    
    GCSetRedUserName(item.user, self.nameLab);
    self.blackTimeLab.text =  [NSString stringWithFormat:@"拉黑时间:%@",[NSDate timeWithTimestamp:item.blockTime/1000 formate:@"yyyy-MM-dd HH:mm:ss"]];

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
        make.bottom.offset(-9);
        make.width.height.mas_equalTo(50);
    }];
    self.headerV.layer.cornerRadius = 6;
    self.headerV.clipsToBounds = YES;
    
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerV.mas_right).offset(12);
        make.bottom.equalTo(self.headerV.mas_centerY).offset(-5);
        make.right.offset(-16);
        
    }];
    
    [self.contentView addSubview:self.blackTimeLab];
    [self.blackTimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.right.equalTo(self.nameLab);
        make.top.equalTo(self.headerV.mas_centerY).offset(5);
    }];
}

#pragma mark- Getting
- (UIImageView *)headerV {
    if (!_headerV) {
        _headerV = [[UIImageView alloc] init];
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
        
 
- (UILabel *)blackTimeLab {
    if (!_blackTimeLab) {
        _blackTimeLab = [[UILabel alloc] init];
        _blackTimeLab.textColor = GCColor_Text4;
        _blackTimeLab.font = GCFont_Regular(12);
    }
    return _blackTimeLab;
}
    

@end
