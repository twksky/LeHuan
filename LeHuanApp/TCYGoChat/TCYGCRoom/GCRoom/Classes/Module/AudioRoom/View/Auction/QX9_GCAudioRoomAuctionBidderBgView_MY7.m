//
//  GCAudioRoomAuctionBidderBgView.m
//  GCRoom
//
//  Created by xqh on 2022/6/23.
//

#import "QX9_GCAudioRoomAuctionBidderBgView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

#import "QX9_GCAuctionModel_MY7.h"

@implementation QX9_GCAudioRoomAuctionBidderBgView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    self.userInteractionEnabled = YES;
    self.biderView1 = [GCAudioRoomPaipaiBidderView new];
    [self addSubview:self.biderView1];
    self.biderView2 = [GCAudioRoomPaipaiBidderView new];
    [self addSubview:self.biderView2];
    self.biderView3 = [GCAudioRoomPaipaiBidderView new];
    [self addSubview:self.biderView3];
    UITapGestureRecognizer *biderTap1 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bider1Tap:)];
    [self.biderView1 addGestureRecognizer:biderTap1];
    UITapGestureRecognizer *biderTap2 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bider2Tap:)];
    [self.biderView2 addGestureRecognizer:biderTap2];
    UITapGestureRecognizer *biderTap3 = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bider3Tap:)];
    [self.biderView3 addGestureRecognizer:biderTap3];

    [self.biderView1 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(GCScaleFloat(16));
        make.bottom.offset(0);
        make.width.mas_equalTo(GCScaleFloat(46));
        make.trailing.equalTo(self.biderView2.mas_leading).offset(-GCScaleFloat(58));
    }];
    [self.biderView2 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(GCScaleFloat(16));
        make.bottom.offset(0);
        make.width.mas_equalTo(GCScaleFloat(46));
        make.centerX.offset(0);
    }];
    [self.biderView3 mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(GCScaleFloat(16));
        make.bottom.offset(0);
        make.width.mas_equalTo(GCScaleFloat(46));
        make.leading.equalTo(self.biderView2.mas_trailing).offset(GCScaleFloat(58));
    }];

}
- (void)setAuctionModel:(QX9_GCAuctionModel_MY7 *)auctionModel {
    _auctionModel = auctionModel;
    if (!auctionModel) {
        [self defaultBidders];
    } else {
        if (!auctionModel.bidders.count) {
            [self defaultBidders];
        } else {
            [self myPriceBgView];
            [self configBidders];
        }
        
        WeakSelf(self);
        [self.KVOController unobserveAll];
        [self.KVOController observe:auctionModel keyPaths:@[MWProperty(auctionModel, bidders),MWProperty(auctionModel, mine)] options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, QX9_GCAuctionModel_MY7 *object, NSDictionary<NSString *,id> * _Nonnull change) {
            [weakself configBidders];
        }];
    }
}

- (void)defaultBidders {
    [self.biderView1 attachDataWithUser:nil];
    [self.biderView2 attachDataWithUser:nil];
    [self.biderView3 attachDataWithUser:nil];
}

- (void)configBidders {
    BOOL hasMe = NO;
    for (int i = 0;  i < MIN(3, self.auctionModel.bidders.count); i ++) {
        GCAuctionBidderModel *bidder = self.auctionModel.bidders[i];
        if (bidder.userId == MWCache.user.userId) {
            hasMe = YES;
        }
        switch (i) {
            case 0:
                [self.biderView1 attachDataWithUser:bidder];
                break;
            case 1:
                [self.biderView2 attachDataWithUser:bidder];
                break;
            case 2:
                [self.biderView3 attachDataWithUser:bidder];
                break;
            default:
                break;
        }
    }
    if (hasMe) {
        if (self.myPriceBgView.x != Screen_W) {
            [UIView animateWithDuration:.3 animations:^{
                self.myPriceBgView.x = Screen_W;
            }];
        }
    } else {
        if (self.auctionModel.mine.userId) {
            self.myPriceLab.text = @(self.auctionModel.mine.num).stringValue;
            if (self.myPriceBgView.x == Screen_W) {
                [UIView animateWithDuration:.3 animations:^{
                    self.myPriceBgView.x = Screen_W - 41;
                }];
            }
        } else {
            if (self.myPriceBgView.x != Screen_W) {
                [UIView animateWithDuration:.3 animations:^{
                    self.myPriceBgView.x = Screen_W;
                }];
            }
        }
    }
}

- (UIImage *)firstBiddersAvatar {
    return self.biderView1.bidderAvatarImg;
}

- (GCAuctionBidderModel *)firstBidder {
    return self.biderView1.bidder;
}

#pragma mark -  tap

- (void)bider1Tap:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(bidderBgView:didShowUserInfoView:)]) {
        [self.delegate bidderBgView:self didShowUserInfoView:self.biderView1.bidder.userId];
    }
}
- (void)bider2Tap:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(bidderBgView:didShowUserInfoView:)]) {
        [self.delegate bidderBgView:self didShowUserInfoView:self.biderView2.bidder.userId];
    }
}
- (void)bider3Tap:(UITapGestureRecognizer *)tap {
    if ([self.delegate respondsToSelector:@selector(bidderBgView:didShowUserInfoView:)]) {
        [self.delegate bidderBgView:self didShowUserInfoView:self.biderView3.bidder.userId];
    }
}

#pragma mark - lazy

- (UIView *)myPriceBgView {
    if (!_myPriceBgView) {
        _myPriceBgView = [[UIView alloc] initWithFrame:CGRectMake(Screen_W, 23, 82, 32)];
        _myPriceBgView.backgroundColor = GCColorFromStringA(@"#FFFFFF", .1);
        [_myPriceBgView roundCornerRadius:16 borderWidth:1.5 borderColor:GCColorFromStringA(@"#FFFFFF", .05)];
        [self addSubview:_myPriceBgView];
        
        UILabel *lab = [UILabel new];
        lab.text = @"我出价";
        lab.font = GCFont_Regular(9);
        lab.textColor = GCColorFromStringA(@"#FFFFFF", .4);
        [_myPriceBgView addSubview:lab];
        
        
        _myPriceLab = [UILabel new];
        _myPriceLab.textColor = UIColor.whiteColor;
        _myPriceLab.font = GCFont_GilroyBold(10);
        _myPriceLab.textAlignment = NSTextAlignmentCenter;
        [_myPriceBgView addSubview:_myPriceLab];

        [lab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(4);
            make.leading.offset(10);
        }];
        
        [_myPriceLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(lab.mas_bottom);
            make.trailing.offset(-4-41);
            make.leading.offset(10);
        }];
        
    }
    return _myPriceBgView;
}

@end
