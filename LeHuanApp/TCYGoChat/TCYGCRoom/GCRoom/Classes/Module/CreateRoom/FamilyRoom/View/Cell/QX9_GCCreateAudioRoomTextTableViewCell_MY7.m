//
//  GCCreateAudioRoomTextTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/4/21.
//

#import "QX9_GCCreateAudioRoomTextTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCCreateAudioRoomTextTableViewCell_MY7()

/* 内容 */
@property(nonatomic,strong)UILabel *titLab;
/* 箭头 */
@property(nonatomic,strong)UIImageView *arrowImg;
@end

@implementation QX9_GCCreateAudioRoomTextTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data

-(void)setModel:(QX9_GCCreateAudioRoomModel_MY7 *)model{
    _model = model;
    self.titLab.text = model.data;
}
#pragma mark - UI

-(void)configSubview{
    // 标题
    [self.contentView addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(20);
        make.centerY.offset(0);
        make.height.mas_equalTo(22);
        make.right.offset(22 + 14 + 10);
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

-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Regular(16);
    }
    return _titLab;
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
