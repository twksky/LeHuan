//
//  GCCreateAudioRoomImageTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/4/21.
//

#import "QX9_GCCreateAudioRoomImageTableViewCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCCreateAudioRoomImageTableViewCell_MY7()
/* 背景图 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 箭头 */
@property(nonatomic,strong)UIImageView *arrowImg;
@end

@implementation QX9_GCCreateAudioRoomImageTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data

- (void)setModel:(QX9_GCCreateAudioRoomModel_MY7 *)model{
    _model = model;
    self.bgImg.image = [GCRoomModuleService imageNamed:model.data];
}
#pragma mark - UI

-(void)configSubview{
    // 标题
    [self.contentView addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.top.offset(0);
        make.height.mas_equalTo(100);
        make.width.mas_equalTo(66);
    }];
    // 箭头
    [self.contentView addSubview:self.arrowImg];
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-14);
        make.centerY.offset(0);
        make.width.height.mas_equalTo(22);
    }];
}

#pragma mark - lazy

-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [UIImageView new];
//        _bgImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_bgImg, 8);
    }
    return _bgImg;
}

-(UIImageView *)arrowImg{
    if (!_arrowImg) {
        _arrowImg = [UIImageView new];
        _arrowImg.contentMode = UIViewContentModeScaleAspectFill;
        _arrowImg.image = [GCModuleService imageNamed:@"icon_arrow_list"];
    }
    return _arrowImg;
}
@end
