//
//  GCAudioRoomPaipaiBidderView.m
//  GCRoom
//
//  Created by xqh on 2022/6/21.
//

#import "GCAudioRoomPaipaiBidderView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserAvatarView.h>

#import "QX9_GCPopBubbleView_MY7.h"

@interface GCAudioRoomPaipaiBidderView ()

@property (nonatomic, strong) GCUserAvatarView *avatarView;

@property (nonatomic, strong) UILabel *nameLab;

@property (nonatomic, strong) QX9_GCPopBubbleView_MY7 *bubbleView;

@end

@implementation GCAudioRoomPaipaiBidderView


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
    self.avatarView = [GCUserAvatarView new];
    self.avatarView.avatarSize = GCScaleFloat(46);
    self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_recreation_sofa"];
    [self addSubview:self.avatarView];
    [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(0);
        make.centerX.offset(0);
        make.height.width.mas_equalTo(GCScaleFloat(46));
    }];


    self.nameLab = [UILabel new];
    self.nameLab.text = @"虚位以待";
    self.nameLab.font = GCFont_Regular(GCScaleFloat(11));
    self.nameLab.textColor = GCColorFromStringA(@"#FFFFFF", .7);
    self.nameLab.textAlignment = NSTextAlignmentCenter;
    [self addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarView.mas_bottom).offset(GCScaleFloat(3));
//        make.left.right.offset(0);
        make.centerX.offset(0);
        make.width.mas_lessThanOrEqualTo(GCScaleFloat(78));
    }];
}

- (void)attachDataWithUser:(GCAuctionBidderModel *)bidder {
    if (bidder) {
        self.nameLab.text = bidder.nickname;
        self.avatarView.avatar = [bidder.icon gc_imageUrlWithQuality:20];
        self.bubbleView.hidden = NO;
        self.bubbleView.title = @(bidder.num).stringValue;
        if (!(bidder.userId == _bidder.userId && bidder.num == _bidder.num)) {
            [self animation];
        }
    } else {
        self.avatarView.avatar = nil;
        self.avatarView.avatarImgView.image = [GCRoomModuleService imageNamed:@"room_recreation_sofa"];
        self.nameLab.text = @"虚位以待";
        self.bubbleView.hidden = YES;
    }
    _bidder = bidder;

}

- (void)animation {
    CASpringAnimation *spring = [CASpringAnimation animationWithKeyPath:@"transform.scale.y"];
    spring.damping = 20;
    spring.stiffness = 300;
    spring.mass = 1;
    spring.duration = 0.6;//spring.settlingDuration;//
    spring.fromValue = @(0.0);
    spring.toValue = @(1.0);
    [self.bubbleView.layer addAnimation:spring forKey:spring.keyPath];
    [self.bubbleView.layer setAnchorPoint:CGPointMake(0.5, 1)];
}

- (UIImage *)bidderAvatarImg {
    if (!self.bidder.icon.length) {
        return PlaceholderImage_UserAvatar;
    }
    UIImage *image = [SDImageCache.sharedImageCache imageFromCacheForKey:self.bidder.icon];
    return image ? image : PlaceholderImage_UserAvatar;
    
}

#pragma mark -
- (QX9_GCPopBubbleView_MY7 *)bubbleView {
    if (!_bubbleView) {
        _bubbleView = [QX9_GCPopBubbleView_MY7 new];
        [_bubbleView.titleBtn setTitle:@"1" forState:UIControlStateNormal];
        [_bubbleView.titleBtn setContentEdgeInsets:UIEdgeInsetsMake(1.5, GCScaleFloat(4), 1.5, GCScaleFloat(4))];
        [_bubbleView.titleBtn roundCornerRadius:GCScaleFloat(3) borderWidth:0 borderColor:nil];
        _bubbleView.titleBtn.titleLabel.font = GCFont_GilroyBold(10);
        [self addSubview:_bubbleView];
        [_bubbleView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.avatarView.mas_top).offset(GCScaleFloat(14));
            make.centerX.offset(0);
        }];
        
        [_bubbleView.arrowImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(_bubbleView.titleBtn.mas_bottom);
            make.centerX.equalTo(_bubbleView.titleBtn.mas_centerX);
            make.height.mas_equalTo(GCScaleFloat(3));
            make.width.mas_equalTo(GCScaleFloat(6));
            make.bottom.offset(0);
        }];
        [self.bubbleView.layer setAnchorPoint:CGPointMake(0.5, 1)];
    }
    return _bubbleView;
}

@end
