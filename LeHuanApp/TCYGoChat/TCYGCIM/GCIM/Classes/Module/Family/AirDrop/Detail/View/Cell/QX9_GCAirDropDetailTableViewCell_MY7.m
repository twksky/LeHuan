//
//  GCAirDropDetailTableViewCell.m
//  AFBrowser
//
//  Created by pst on 2022/3/23.
//

#import "QX9_GCAirDropDetailTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCCommonDatabase.h>

@interface QX9_GCAirDropDetailTableViewCell_MY7()
/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;
/** 昵称 */
@property (nonatomic, strong) UILabel *nicknameLab;
/** 领取时间 */
@property (nonatomic, strong) UILabel *timeLab;
/** 礼物 */
@property (nonatomic, strong) UIImageView *giftImg;
/** 礼物名 */
@property (nonatomic, strong) UILabel *giftLab;
/** 金币 */
@property (nonatomic, strong) UILabel *coinLab;


@end

@implementation QX9_GCAirDropDetailTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubview];
    }
    return self;
}

#pragma mark - UI

-(void)configSubview{
    [self headerImg];
    [self nicknameLab];
    [self timeLab];
    [self giftImg];
    [self giftLab];
    [self coinLab];
}

#pragma mark - data
- (void)setModel:(QX9_GCAirdropDetailReceiversModel_MY7 *)model{
    _model = model;
    
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    // 昵称贵族红名
    self.nicknameLab.text = model.user.disPlayName;
    if ([model.user getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    // 领取时间
    self.timeLab.text = [NSDate stringMDHMFromTimeInterval:model.timestamp];
    
    /*
     * 获取礼物信息(本地)
     */
    GCGiftModel *giftModel = [GCCommonDatabase getGiftWithGid:model.giftId];
    // 礼物图
    [self.giftImg sd_setImageWithURL:[NSURL URLWithString:giftModel.staticSrc] placeholderImage:PlaceholderImage_Default];
    // 礼物名字
    self.giftLab.text = giftModel.name;
    // 金币
    self.coinLab.text = [NSString stringWithFormat:@"%lld金币",giftModel.coin/100];
    
}

#pragma mark - lazy

/** headerImg */
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        GCViewRadius(_headerImg, 8);
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_headerImg];
        _headerImg.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addTapAction)];
        [_headerImg addGestureRecognizer:singleTap];
        [_headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(10);
            make.width.height.mas_equalTo(40);
            make.bottom.mas_equalTo(-10);
        }];
    }
    return _headerImg;
}
/** nicknameLab */
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(14);
        [self.contentView addSubview:_nicknameLab];
        _nicknameLab.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(addTapAction)];
        [_nicknameLab addGestureRecognizer:singleTap];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.headerImg.mas_top);
            make.left.equalTo(self.headerImg.mas_right).mas_offset(10);
            make.height.mas_equalTo(20);
//            make.width.mas_lessThanOrEqualTo(120);
        }];
    }
    return _nicknameLab;
}
-(UILabel *)timeLab{
    if (!_timeLab) {
        _timeLab = [UILabel new];
        _timeLab.textColor = GCColor_Text4;
        _timeLab.font = GCFont_Regular(11);
        [self.contentView addSubview:_timeLab];
        [_timeLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.headerImg.mas_right).mas_offset(10);
            make.top.equalTo(self.nicknameLab.mas_bottom).mas_offset(6);
            make.height.mas_equalTo(14);
        }];
    }
    return _timeLab;
}
-(UIImageView *)giftImg{
    if (!_giftImg) {
        _giftImg = [UIImageView new];
        _giftImg.contentMode = UIViewContentModeScaleAspectFill;
        [self.contentView addSubview:_giftImg];
        [_giftImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 40));
            make.right.mas_equalTo(-16);
            make.centerY.equalTo(self.headerImg.mas_centerY);
        }];
    }
    return _giftImg;
}
-(UILabel *)giftLab{
    if (!_giftLab) {
        _giftLab = [UILabel new];
        _giftLab.textAlignment = 2;
        _giftLab.textColor = GCColor_Text4;
        _giftLab.font = GCFont_Regular(10);
        [self.contentView addSubview:_giftLab];
        [_giftLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.giftImg.mas_left).mas_offset(-10);
            make.centerY.equalTo(self.nicknameLab.mas_centerY);
            make.height.mas_equalTo(16);
        }];
    }
    return _giftLab;
}
-(UILabel *)coinLab{
    if (!_coinLab) {
        _coinLab = [UILabel new];
        _coinLab.textAlignment = 2;
        _coinLab.textColor = GCColor_Text4;
        _coinLab.font = GCFont_Regular(10);
        [self.contentView addSubview:_coinLab];
        [_coinLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(self.giftLab.mas_right);
            make.centerY.equalTo(self.timeLab.mas_centerY);
            make.height.mas_equalTo(14);
        }];
    }
    return _coinLab;
}

// 点击头像/昵称
-(void)addTapAction{
    if ([self.delegate respondsToSelector:@selector(didJumpUserDetailWithUserId:)]) {
        [self.delegate didJumpUserDetailWithUserId:self.model.user.userId];
    }
}
@end
