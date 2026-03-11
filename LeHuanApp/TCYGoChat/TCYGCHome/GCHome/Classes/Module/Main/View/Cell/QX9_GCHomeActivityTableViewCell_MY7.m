//
//  GCHomeActivityTableViewCell.m
//  GCHome
//
//  Created by pst on 2022/2/15.
//

#import "QX9_GCHomeActivityTableViewCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCBannerView_MY7.h>

@interface QX9_GCHomeActivityTableViewCell_MY7 ()
/** 运营位置 */
@property (nonatomic, strong) QX9_GCBannerView_MY7 * adV;
@end

@implementation QX9_GCHomeActivityTableViewCell_MY7

- (void)setModel:(GCBannerListModel *)model {
    _model = model;
    self.adV.model = model;
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        self.accessoryType = UITableViewCellAccessoryNone;
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    self.backgroundColor = [UIColor clearColor];
    self.contentView.backgroundColor = [UIColor clearColor];
    [self.contentView addSubview:self.adV];
    [self.adV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.right.mas_equalTo(-16);
        make.top.mas_equalTo(0);
        make.bottom.mas_equalTo(-10);
    }];
}

- (QX9_GCBannerView_MY7 *)adV {
    if (!_adV) {
        _adV = [QX9_GCBannerView_MY7 new];
        _adV.layer.cornerRadius = 8;
        _adV.clipsToBounds = YES;
    }
    return _adV;
   
}
@end
