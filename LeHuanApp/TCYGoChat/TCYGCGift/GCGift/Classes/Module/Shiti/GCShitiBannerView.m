//
//  GCShitiBannerView.m
//  GCGift
//
//  Created by twksky on 2025/11/13.
//

#import "GCShitiBannerView.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>
#import "MWCache+Memory.h"
#import "MWCache+Disk.h"

@interface GCShitiBannerView ()

@property (nonatomic, strong) UIImageView *banner;

@property (nonatomic, strong) UIButton *closebtn;

@end

@implementation GCShitiBannerView

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self setupUI];
    }
    return self;
}

- (void)setupUI {
    // banner图片视图
    self.banner = [[UIImageView alloc] init];
    self.banner.image = [GCGiftModuleService imageNamed:@"gift_shiti_sendgift"];
    self.banner.contentMode = UIViewContentModeScaleAspectFit;
    self.banner.userInteractionEnabled = YES;
    [self addSubview:self.banner];
    
    // 添加banner点击手势
    UITapGestureRecognizer *bannerTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(bannerTapped)];
    [self.banner addGestureRecognizer:bannerTap];
    
    // 关闭按钮
    self.closebtn = [UIButton buttonWithType:UIButtonTypeCustom];
    [self.closebtn setImage:[GCGiftModuleService imageNamed:@"gift_shiti_icon_close"] forState:UIControlStateNormal];
    [self.closebtn addTarget:self action:@selector(closeBtnTapped) forControlEvents:UIControlEventTouchUpInside];
    [self addSubview:self.closebtn];
    
    // 布局约束
    // banner: 左右边距8，上0，高度根据344:60比例计算
    [self.banner mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self).offset(8);
        make.right.equalTo(self).offset(-8);
        make.top.equalTo(self);
        // 高度通过宽度比例计算，保持344:60
        make.height.equalTo(self.banner.mas_width).multipliedBy(60.0 / 344.0);
    }];
    
    // closeBtn: 右上角
    [self.closebtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.banner).offset(8);
        make.right.equalTo(self.banner).offset(-8);
        make.width.height.mas_equalTo(24);
    }];
    
    // view底部约束：banner底部 + 下边距12
    UIView *bottomSpacer = [[UIView alloc] init];
    [self addSubview:bottomSpacer];
    [bottomSpacer mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.banner.mas_bottom);
        make.left.right.bottom.equalTo(self);
        make.height.mas_equalTo(8);
    }];
}

- (void)bannerTapped {
    // banner点击事件，可以在这里添加回调
    if (self.bannerTapBlock) {
        self.bannerTapBlock();
    }
}

- (void)closeBtnTapped {
    // 关闭按钮点击事件，可以在这里添加回调
    if (self.closeBtnTapBlock) {
        self.closeBtnTapBlock();
    }
    [self removeFromSuperview];
    
    //记录点击关闭的时间
    // 获取今天的日期字符串（格式：YYYY-MM-DD）
    NSDateFormatter *formatter = [[NSDateFormatter alloc] init];
    formatter.dateFormat = @"yyyy-MM-dd";
    NSString *todayString = [formatter stringFromDate:[NSDate date]];
    
    // 保存今天的日期到 MWCache.lastShitiTime
    MWCache.lastShitiTime = todayString;
}

+ (CGFloat)viewHeight {
    CGFloat screenWidth = [UIScreen mainScreen].bounds.size.width;
    CGFloat bannerWidth = screenWidth - 16; // 左右各8
    CGFloat bannerHeight = bannerWidth * 60.0 / 344.0; // 保持344:60比例
    return bannerHeight + 8; // banner高度 + 下边距12
}

- (void)showWithConversationTypeinView:(UIView *)view {
    for (int i = 0; i<view.subviews.count; i++) {
        UIView *subV = view.subviews[i];
        if ([subV isKindOfClass:UITableView.class]) {
            [view insertSubview:self atIndex:i + 1];
            break;
        }
    }
}

@end
