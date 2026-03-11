//
//  QX9_HomeNormalInfoViewCell_MY7.m
//  AFBrowser
//
//  Created by Apple on 2023/5/30.
//

#import "QX9_GCHomeNormalInfoViewCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCHomeNormalInfoViewCell_MY7 ()

@property (nonatomic, strong) UIButton *highQualityTagBtn;///<高匹配标签

@end

@implementation QX9_GCHomeNormalInfoViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews
{
    CGFloat bgHeight = [QX9_GCHomeNormalInfoViewCell_MY7 bgHeight];
    
    self.bgView.frame = CGRectMake(10, 0, Screen_W - 20, bgHeight);
    
    self.bgView.layer.cornerRadius = 12;
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:self.bgView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(36, 36)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = self.bgView.bounds;
    maskLayer.path = maskPath.CGPath;
    self.bgView.layer.mask = maskLayer;
    [super configSubviews];
    
    [self.bgView addSubview:self.headerImg];
    
    CGFloat imgOffsetX = 6;
    CGFloat imgH = [QX9_GCHomeNormalInfoViewCell_MY7 normalImgH];
    CGFloat imgTopY = [QX9_GCHomeNormalInfoViewCell_MY7 imgTopY];

    [self.headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgView.mas_top).offset(imgTopY);
        make.left.equalTo(self.bgView.mas_left).offset(imgOffsetX);
        make.height.width.equalTo(@(imgH));
    }];

    // 高匹配标签
    [self.bgView addSubview:self.highQualityTagBtn];
    [self.highQualityTagBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerImg.mas_left).offset(0);
        make.top.equalTo(self.headerImg.mas_top).offset(0);
        make.width.mas_equalTo(0);
        make.height.mas_equalTo(14);
    }];
    
    [self.bgView addSubview:self.playerView];
    // 播放器
    [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.headerImg);
    }];
    self.playerView.layer.cornerRadius = 6.0f;
    
    // 新人标识
    [self.bgView addSubview:self.ntypeBtn];
    [self.ntypeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerImg);
        make.top.equalTo(self.headerImg.mas_top).offset(5);
        make.height.mas_equalTo(12);
        make.width.mas_equalTo(25);
    }];
    
    //在线状态标识
    [self.bgView addSubview:self.onlineImg];
    [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.headerImg.mas_bottom);
        make.right.equalTo(self.headerImg.mas_right);
        make.height.width.equalTo(@(12));
    }];
}

- (void)updateWithType:(GCHomeIndexType)type model:(GCHomeListItemModel *)model
{
    [super updateWithType:type model:model];
    
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
    
    if(self.videoItem){
        self.headerImg.hidden = YES;
        self.playerView.hidden = NO;
        //[self.playerView playVideoItem:self.videoItem completion:nil];
    }else{
        self.headerImg.hidden = NO;
        self.playerView.hidden = YES;
    }

    // 高匹配标签
    [self updateHighQualityTagWithModel:model];
}

- (UIButton *)highQualityTagBtn {
    if (!_highQualityTagBtn) {
        _highQualityTagBtn = [UIButton new];
        [_highQualityTagBtn setTitle:@"高匹配" forState:UIControlStateNormal];
        [_highQualityTagBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _highQualityTagBtn.titleLabel.font = GCFont_GilroyMedium(8);
        [_highQualityTagBtn setBackgroundImage:[QX9_GCHomeNormalInfoViewCell_MY7 highQualityTagBackgroundImage] forState:UIControlStateNormal];
        _highQualityTagBtn.hidden = YES;
    }
    return _highQualityTagBtn;
}

///高匹配标签背景图片
+(UIImage *)highQualityTagBackgroundImage {
    static UIImage *_highQualityImg;
    static dispatch_once_t onceToken;
    dispatch_once(&onceToken, ^{
        NSArray *colors = @[GCColorFromStringA(@"#E9608C", 1.0),
                            GCColorFromStringA(@"#EE969F", 1.0)];
        // 32x14 左上和右下圆角
        _highQualityImg = [UIImage mwui_imageWithGradientColors:colors
                                                           type:MWUIImageGradientTypeHorizontal
                                                      locations:nil
                                                           size:CGSizeMake(32, 14)
                                              cornerRadiusArray:@[@7,@0,@7,@0]];
    });
    return _highQualityImg;
}

- (void)updateHighQualityTagWithModel:(GCHomeListItemModel *)model {
    BOOL isHighQuality = model.user.highQuality;
    self.highQualityTagBtn.hidden = !isHighQuality;
    [self.highQualityTagBtn mas_updateConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(isHighQuality ? 32 : 0);
    }];
}



+ (CGFloat)bgHeight
{
    CGFloat imgTopY = [self imgTopY];
    
    CGFloat normalImgH = [self normalImgH];
    
    CGFloat height = imgTopY*2 +normalImgH;
    
    return height;
}

+ (CGFloat)cellHeight
{
    CGFloat bgHeight = [self bgHeight];
    return bgHeight + 10;
}

@end
