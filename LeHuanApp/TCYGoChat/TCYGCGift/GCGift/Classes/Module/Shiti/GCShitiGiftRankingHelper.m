//
//  GCShitiGiftRankingHelper.m
//  GCGift
//
//  Created on 2024.
//  排行榜辅助类实现
//

#import "GCShitiGiftRankingHelper.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import <SDWebImage/SDWebImage.h>
#import <Accelerate/Accelerate.h>
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCUserModel.h>
#import <GCPublic/GCDataSource.h>

@implementation GCShitiGiftRankingHelper

+ (void)setupTopThreeRankingViewInContainer:(UIView *)container
                                  firstRank:(GCShitiGiftRankModel *)firstRank
                                 secondRank:(GCShitiGiftRankModel *)secondRank
                                  thirdRank:(GCShitiGiftRankModel *)thirdRank {
    // 清除之前的子视图
    [container.subviews makeObjectsPerformSelector:@selector(removeFromSuperview)];
    
    CGFloat containerWidth = CGRectGetWidth(container.bounds);
    if (containerWidth == 0) {
        containerWidth = Screen_W;
    }
    
    // 第二名（左侧）
    UIView *secondView = [self createTopRankingViewWithModel:secondRank rank:2];
    [container addSubview:secondView];
    
    [secondView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(container).offset(20);
        make.centerY.equalTo(container).offset(20);
        make.width.mas_equalTo((containerWidth - 60) / 3);
        make.height.mas_equalTo(160);
    }];
    
    // 第一名（中间）
    UIView *firstView = [self createTopRankingViewWithModel:firstRank rank:1];
    [container addSubview:firstView];
    
    [firstView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(container);
        make.top.equalTo(container).offset(5);
        make.width.mas_equalTo((containerWidth - 60) / 3);
        make.height.mas_equalTo(180);
    }];
    
    // 第三名（右侧）
    UIView *thirdView = [self createTopRankingViewWithModel:thirdRank rank:3];
    [container addSubview:thirdView];
    
    [thirdView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(container).offset(-20);
        make.centerY.equalTo(container).offset(20);
        make.width.mas_equalTo((containerWidth - 60) / 3);
        make.height.mas_equalTo(160);
    }];
    
    firstView.hidden = (firstRank == nil)?YES:NO;
    secondView.hidden = (secondRank == nil)?YES:NO;
    thirdView.hidden = (thirdRank == nil)?YES:NO;
}

+ (UIView *)createTopRankingViewWithModel:(GCShitiGiftRankModel *)rankModel rank:(NSInteger)rank {
    UIView *containerView = [[UIView alloc] init];
    containerView.backgroundColor = [UIColor clearColor];
    
    // 背景图片
    NSString *bgImageName = [NSString stringWithFormat:@"paihangbang_bg_no%ld", (long)rank];
    UIImageView *bgImageView = [[UIImageView alloc] init];
    bgImageView.image = [GCGiftModuleService imageNamed:bgImageName];
    bgImageView.contentMode = UIViewContentModeScaleAspectFit;
    [containerView addSubview:bgImageView];
    
    [bgImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(containerView);
    }];
    
    // 头像容器
    UIView *avatarContainer = [[UIView alloc] init];
    avatarContainer.backgroundColor = [UIColor clearColor];
    [containerView addSubview:avatarContainer];
    
    [avatarContainer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(containerView);
        make.top.equalTo(containerView).offset(rank == 1 ? 20 : 30);
        make.width.height.mas_equalTo(rank == 1 ? 70 : 60);
    }];
    
    // 头像
    UIImageView *avatarImageView = [self createRankingAvatarViewWithModel:rankModel rank:rank];
    [avatarContainer addSubview:avatarImageView];
    
    [avatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(avatarContainer);
    }];
    
    // 头饰 - 高度与头像高度一致，然后等比放大
    NSString *headwearImageName = [NSString stringWithFormat:@"paihangbang_headwear_no%ld", (long)rank];
    UIImageView *headwearImageView = [[UIImageView alloc] init];
    UIImage *headwearImage = [GCGiftModuleService imageNamed:headwearImageName];
    headwearImageView.image = headwearImage;
    headwearImageView.contentMode = UIViewContentModeScaleAspectFit;
    [containerView addSubview:headwearImageView];
    
    CGFloat avatarHeight = (rank == 1 ? 70 : 60);
    CGFloat headwearHeight = avatarHeight+30; // 高度与头像一致
    
    // 根据图片实际宽高比计算宽度
    CGFloat headwearWidth = headwearHeight;
    if (headwearImage && headwearImage.size.width > 0 && headwearImage.size.height > 0) {
        CGFloat imageAspectRatio = headwearImage.size.width / headwearImage.size.height;
        headwearWidth = headwearHeight * imageAspectRatio; // 等比放大
    } else {
        // 如果图片未加载，使用默认比例（约1.6:1）
        headwearWidth = headwearHeight * 1.6;
    }
    
    [headwearImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(avatarContainer);
        make.centerY.equalTo(avatarContainer); // 与头像居中
        make.width.mas_equalTo(headwearWidth);
        make.height.mas_equalTo(headwearHeight);
    }];
    
    // 账号ID（直接显示，不打码）
    UILabel *accountLabel = [[UILabel alloc] init];
    accountLabel.textAlignment = NSTextAlignmentCenter;
    accountLabel.font = GCFont_Medium(14); // 字体14Medium
    accountLabel.textColor = [UIColor blackColor];
    
    NSString *accountText = rankModel.account ?: @"";
    accountLabel.text = [NSString stringWithFormat:@"ID: %@", accountText]; // 添加ID:前缀，直接显示
    [containerView addSubview:accountLabel];
    
    [accountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(containerView);
        make.top.equalTo(avatarContainer.mas_bottom).offset(8);
        make.left.right.equalTo(containerView);
    }];
    
    // 礼物值 - 1-3名不显示礼物值
    // UILabel *valueLabel = [[UILabel alloc] init];
    // valueLabel.textAlignment = NSTextAlignmentCenter;
    // valueLabel.font = GCFont_Medium(14);
    // valueLabel.textColor = [UIColor colorWithRed:1.0 green:0.8 blue:0.0 alpha:1.0];
    // valueLabel.text = [NSString stringWithFormat:@"礼物值: %lld", rankModel.value];
    // [containerView addSubview:valueLabel];
    // 
    // [valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
    //     make.centerX.equalTo(containerView);
    //     make.top.equalTo(accountLabel.mas_bottom).offset(4);
    //     make.left.right.equalTo(containerView);
    // }];
    
    return containerView;
}

+ (UIImageView *)createRankingAvatarViewWithModel:(GCShitiGiftRankModel *)rankModel rank:(NSInteger)rank {
    UIImageView *avatarImageView = [[UIImageView alloc] init];
    avatarImageView.contentMode = UIViewContentModeScaleAspectFill;
    avatarImageView.clipsToBounds = YES;
    avatarImageView.layer.cornerRadius = rank == 1 ? 35 : 30;
    avatarImageView.backgroundColor = [UIColor lightGrayColor];
    
    // 加载头像
    if (rankModel.avatar && rankModel.avatar.length > 0) {
        NSURL *avatarURL = [NSURL URLWithString:[rankModel.avatar gc_imageUrlWithQuality:40]];
        [avatarImageView sd_setImageWithURL:avatarURL placeholderImage:PlaceholderImage_Default completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
            // 图片加载完成后，确保毛玻璃效果的frame正确
            if (avatarImageView.subviews.count > 0) {
                UIVisualEffectView *effectView = (UIVisualEffectView *)avatarImageView.subviews.firstObject;
                if ([effectView isKindOfClass:[UIVisualEffectView class]]) {
                    effectView.frame = avatarImageView.bounds;
                }
            }
        }];
    } else {
        avatarImageView.image = PlaceholderImage_Default;
    }
    
    // 添加毛玻璃效果（参考QX9_GCHistoryNobleView_MY7的实现）
    if (![rankModel.account isEqual:[NSString stringWithFormat:@"%@",MWCache.user.account]]) {
        UIVisualEffectView *effectView = [[UIVisualEffectView alloc] initWithEffect:[UIBlurEffect mwui_effectWithBlurRadius:4]];
        effectView.frame = avatarImageView.bounds;
        effectView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
        [avatarImageView addSubview:effectView];
    }
    
    return avatarImageView;
}

+ (UIView *)createRankingListItemViewWithModel:(GCShitiGiftRankModel *)rankModel rank:(NSInteger)rank {
    UIView *itemView = [[UIView alloc] init];
    
    // 使用 mwui_imageWithGradientColors 创建渐变背景图片
    // 创建一个足够大的渐变图片（宽度使用屏幕宽度，高度使用一个标准高度）
    UIImage *gradientImage = [UIImage mwui_imageWithGradientColors:@[
        [UIColor colorWithRed:0xFC/255.0 green:0xFC/255.0 blue:0xF6/255.0 alpha:1.0], // #FCFCF6
        [UIColor colorWithRed:0xFD/255.0 green:0xFC/255.0 blue:0xF7/255.0 alpha:1.0]  // #FDFCF7
    ] type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(Screen_W, 100) cornerRadiusArray:nil];
    
    // 创建背景图片视图
    UIImageView *backgroundImageView = [[UIImageView alloc] initWithImage:gradientImage];
    backgroundImageView.contentMode = UIViewContentModeScaleToFill;
    backgroundImageView.autoresizingMask = UIViewAutoresizingFlexibleWidth | UIViewAutoresizingFlexibleHeight;
    [itemView insertSubview:backgroundImageView atIndex:0];
    
    // 设置背景图片视图的约束，使其填满整个 itemView
    [backgroundImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(itemView);
    }];
    
    // 排名标签
    UILabel *rankLabel = [[UILabel alloc] init];
    rankLabel.text = [NSString stringWithFormat:@"%ld", (long)rank];
    rankLabel.font = GCFont_Bold(16);
    rankLabel.textColor = GCColorFromString(@"#CCCCCC");
    rankLabel.textAlignment = NSTextAlignmentCenter;
    [itemView addSubview:rankLabel];
    
    [rankLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(itemView).offset(12);
        make.centerY.equalTo(itemView);
        make.width.mas_equalTo(30);
    }];
    
    // 头像
    UIImageView *avatarImageView = [self createRankingAvatarViewWithModel:rankModel rank:rank];
    avatarImageView.layer.cornerRadius = 20;
    [itemView addSubview:avatarImageView];
    
    [avatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(rankLabel.mas_right).offset(12);
        make.centerY.equalTo(itemView);
        make.width.height.mas_equalTo(40);
    }];
    
    // 账号ID（直接显示，不打码）
    UILabel *accountLabel = [[UILabel alloc] init];
    accountLabel.font = GCFont_Medium(14); // 字体14Medium
    accountLabel.textColor = [UIColor blackColor];
    
    NSString *accountText = rankModel.account ?: @"";
    accountLabel.text = [NSString stringWithFormat:@"ID: %@", accountText]; // 添加ID:前缀，直接显示
    [itemView addSubview:accountLabel];
    
    [accountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(avatarImageView.mas_right).offset(12);
        make.centerY.equalTo(itemView);
        make.right.lessThanOrEqualTo(itemView).offset(-20); // 确保不超出边界
    }];
    
    // 礼物值 - 隐藏（4-6名不显示礼物值）
    // UILabel *valueLabel = [[UILabel alloc] init];
    // valueLabel.text = [NSString stringWithFormat:@"礼物值: %lld", rankModel.value];
    // valueLabel.font = GCFont_Regular(12);
    // valueLabel.textColor = GCColor_Text3;
    // valueLabel.textAlignment = NSTextAlignmentRight;
    // [itemView addSubview:valueLabel];
    // 
    // [valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
    //     make.right.equalTo(itemView).offset(-20);
    //     make.centerY.equalTo(itemView);
    // }];
    
    return itemView;
}

+ (UIView *)createMyRankingViewWithModel:(GCShitiGiftRankModel *)rankModel {
    UIView *myRankView = [[UIView alloc] init];
    myRankView.backgroundColor = [UIColor colorWithRed:1.0 green:0.95 blue:0.8 alpha:1.0];
    myRankView.layer.cornerRadius = 8;
    
    // 排名标签
    UILabel *rankLabel = [[UILabel alloc] init];
    if (rankModel.rank > 0 && rankModel.rank <= 99) {
        rankLabel.text = [NSString stringWithFormat:@"%lld", rankModel.rank];
    } else {
        rankLabel.text = @"99+";
    }
    rankLabel.font = GCFont_Bold(16);
    rankLabel.textColor = [UIColor blackColor];
    rankLabel.textAlignment = NSTextAlignmentCenter;
    [myRankView addSubview:rankLabel];
    
    [rankLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(myRankView).offset(20);
        make.centerY.equalTo(myRankView);
        make.width.mas_equalTo(40);
    }];
    
    // 头像（不打码，因为是自己的）
    UIImageView *avatarImageView = [[UIImageView alloc] init];
    avatarImageView.contentMode = UIViewContentModeScaleAspectFill;
    avatarImageView.clipsToBounds = YES;
    avatarImageView.layer.cornerRadius = 25;
    avatarImageView.backgroundColor = [UIColor lightGrayColor];
    
    if (rankModel.avatar && rankModel.avatar.length > 0) {
        NSURL *avatarURL = [NSURL URLWithString:[rankModel.avatar gc_imageUrlWithQuality:40]];
        [avatarImageView sd_setImageWithURL:avatarURL placeholderImage:PlaceholderImage_Default];
    } else {
        avatarImageView.image = PlaceholderImage_Default;
    }
    [myRankView addSubview:avatarImageView];
    
    [avatarImageView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(rankLabel.mas_right).offset(12);
        make.centerY.equalTo(myRankView);
        make.width.height.mas_equalTo(50);
    }];
    
    // 账号ID（添加ID:前缀，与头像垂直居中）
    UILabel *accountLabel = [[UILabel alloc] init];
    accountLabel.text = [NSString stringWithFormat:@"ID: %@", rankModel.account ?: @""];
    accountLabel.font = GCFont_Medium(14); // 字体14Medium
    accountLabel.textColor = [UIColor blackColor];
    accountLabel.textAlignment = NSTextAlignmentLeft;
    [myRankView addSubview:accountLabel];
    
    [accountLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(avatarImageView.mas_right).offset(12);
        make.centerY.equalTo(avatarImageView); // 与头像垂直居中
    }];
    
    // 礼物值（右对齐，与ID同一水平线）
    UILabel *valueLabel = [[UILabel alloc] init];
    valueLabel.text = [NSString stringWithFormat:@"礼物值: %lld", rankModel.value];
    valueLabel.font = GCFont_Regular(10);
    valueLabel.textColor = [UIColor colorWithRed:0xFC/255.0 green:0xA5/255.0 blue:0x60/255.0 alpha:1.0]; // #FCA560
    valueLabel.textAlignment = NSTextAlignmentRight;
    [myRankView addSubview:valueLabel];
    
    [valueLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.equalTo(myRankView).offset(-20);
        make.top.equalTo(accountLabel); // 与ID同一水平线
    }];
    
    // 距离上一名（右对齐，在礼物值下方）
    if (rankModel.diff > 0) {
        UILabel *diffLabel = [[UILabel alloc] init];
        if (rankModel.rank == 1) {
            diffLabel.text = [NSString stringWithFormat:@"您已经是第一名啦"];
        }else{
            diffLabel.text = [NSString stringWithFormat:@"距离上一名 %lld", rankModel.diff];
        }
        diffLabel.font = GCFont_Regular(10);
        diffLabel.textColor = [UIColor colorWithRed:0x67/255.0 green:0x67/255.0 blue:0x67/255.0 alpha:1.0]; // #676767
        diffLabel.textAlignment = NSTextAlignmentRight;
        [myRankView addSubview:diffLabel];
        
        [diffLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.equalTo(myRankView).offset(-20);
            make.top.equalTo(valueLabel.mas_bottom).offset(4);
        }];
    }
    
    return myRankView;
}

@end

