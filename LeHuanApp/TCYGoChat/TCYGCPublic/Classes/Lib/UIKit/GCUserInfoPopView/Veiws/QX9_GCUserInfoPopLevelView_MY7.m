//
//  GCUserInfoPopLevelView.m
//  AFBrowser
//
//  Created by xqh on 2022/4/13.
//

#import "QX9_GCUserInfoPopLevelView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/MWCache+MemoryAndDisk.h>

@implementation QX9_GCUserInfoPopLevelView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    
}

- (void)attachData:(GCUserModel *)user {
    float w = (self.bounds.size.width - 20)/3.0;
    BOOL showWeal = !user.privacy.hideWealth || user.userId == MWCache.user.userId;
    if (showWeal) {
        GCUserInfoPopLevelItemView *wealItem = [[GCUserInfoPopLevelItemView alloc] initWithFrame:CGRectMake(0, 0, w, 44)];
        wealItem.userInteractionEnabled = NO;
        [self addSubview:wealItem];
        [wealItem setDataWithType:GCSignViewTypeRich level:@(user.wealth.level).stringValue iconUrl:user.wealth.icon];
        
        GCUserInfoPopLevelItemView *charmItem = [[GCUserInfoPopLevelItemView alloc] initWithFrame:CGRectMake(w+10, 0, w, 44)];
        charmItem.userInteractionEnabled = NO;
        [self addSubview:charmItem];
        [charmItem setDataWithType:GCSignViewTypeFavorite level:@(user.charm.level).stringValue iconUrl:user.charm.icon];
    }

    if (user.noble.nobleId > 0) {
        GCUserInfoPopLevelItemView *nobleItem = [[GCUserInfoPopLevelItemView alloc] initWithFrame:CGRectMake(!showWeal ? 0 : (w+10)*2, 0, w, 44)];
        nobleItem.userInteractionEnabled = NO;
        [self addSubview:nobleItem];
        [nobleItem setDataWithType:GCSignViewTypeNoble level:@(user.noble.nobleId).stringValue iconUrl:user.noble.icon];
    }
    
}

@end



#pragma mark - 

@implementation GCUserInfoPopLevelItemView


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}


- (void)configSubviews {
    [self roundCornerRadius:8 borderWidth:0 borderColor:nil];
    
    
    self.signLab = [UILabel new];
    self.signLab.font = GCFont_Regular(12);
    [self addSubview:self.signLab];
    [self.signLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.offset(7);
    }];
    
    self.bgRightImgV = [UIImageView new];
    self.bgRightImgV.alpha = 0.12;
//    self.bgRightImgV.contentMode = UIViewContentModeLeft;
    [self addSubview:self.bgRightImgV];
    [self.bgRightImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.bottom.offset(0);
        make.right.offset(14);
        make.width.mas_equalTo(44);
    }];
    
    [self.signView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
        make.top.equalTo(self.signLab.mas_bottom).offset(2);
    }];
}

- (void)setDataWithType:(GCSignViewType)type level:(NSString *)level iconUrl:(NSString *)iconUrl {
    UIImage *bgImg = nil;
    switch (type) {
        case GCSignViewTypeRich:
            bgImg = [UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#EEEEFF"),GCColorFromString(@"#FCF4FC")] type:MWUIImageGradientTypeHorizontal locations:nil size:self.bounds.size cornerRadiusArray:nil];
            self.signLab.text = @"土豪等级";
            self.signLab.textColor = GCColorFromString(@"#5F63A7");
            break;
            
        case GCSignViewTypeFavorite:
            bgImg = [UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#FFEBF0"),GCColorFromString(@"#FDF9F3")] type:MWUIImageGradientTypeHorizontal locations:nil size:self.bounds.size cornerRadiusArray:nil];
            self.signLab.text = @"魅力等级";
            self.signLab.textColor = GCColorFromString(@"#C75E77");

            break;
            
        case GCSignViewTypeNoble:
            bgImg = [UIImage mwui_imageWithGradientColors:@[GCColorFromString(@"#EDFBF1"),GCColorFromString(@"#F0FAF8")] type:MWUIImageGradientTypeHorizontal locations:nil size:self.bounds.size cornerRadiusArray:nil];
            self.signLab.text = @"贵族等级";
            self.signLab.textColor = GCColorFromString(@"#677D73");
            break;
        default:
            break;
    }

    if (bgImg) {
        [self setBackgroundImage:bgImg forState:UIControlStateNormal];
    }

    if (iconUrl.length) {
        [self.bgRightImgV sd_setImageWithURL:[NSURL URLWithString:iconUrl]];
    } else {
        self.bgRightImgV.image = [QX9_GCSignView_MY7 getWealthOrCharmWithType:type level:level];
    }
    [self.signView setDataWithType:type level:level iconUrl:iconUrl];
}

- (QX9_GCSignView_MY7 *)signView {
    if (!_signView) {
        _signView = [[QX9_GCSignView_MY7 alloc] init];
        [self addSubview:_signView];
    }
    return _signView;
}


@end
