//
//  QX9_GCNormalUserResultTableViewCell_MY7.m
//  GCHome
//
//  Created by Apple on 2024/4/22.
//

#import "QX9_GCNormalUserResultTableViewCell_MY7.h"
#import "GCPublic.h"

@interface QX9_GCNormalUserResultTableViewCell_MY7 ()

@end

@implementation QX9_GCNormalUserResultTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews
{
    CGFloat bgHeight = [QX9_GCNormalUserResultTableViewCell_MY7 bgHeight];
    
    self.bgView.frame = CGRectMake(0, 0, Screen_W , bgHeight);
   // self.bgView.layer.cornerRadius = 12;
    
    /*
    UIBezierPath * maskPath = [UIBezierPath bezierPathWithRoundedRect:self.bgView.bounds byRoundingCorners:UIRectCornerTopRight cornerRadii:CGSizeMake(36, 36)];
    CAShapeLayer *maskLayer = [[CAShapeLayer alloc]init];
    maskLayer.frame = self.bgView.bounds;
    maskLayer.path = maskPath.CGPath;
    self.bgView.layer.mask = maskLayer;*/
    [super configSubviews];
    
    [self.bgView addSubview:self.headerImg];
    [self.bgView addSubview:self.dressUpImgView];
    
    CGFloat imgOffsetX = 6;
    CGFloat imgH = [QX9_GCNormalUserResultTableViewCell_MY7 normalImgH];
    CGFloat imgTopY = [QX9_GCNormalUserResultTableViewCell_MY7 imgTopY];

    [self.headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.bgView.mas_top).offset(imgTopY);
        make.left.equalTo(self.bgView.mas_left).offset(imgOffsetX);
        make.height.width.equalTo(@(imgH));
    }];
    
    [self.dressUpImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.headerImg.mas_centerX);
        make.centerY.equalTo(self.headerImg.mas_centerY);
        make.width.height.equalTo(@(imgH+20));
    }];
    
    [self.bgView addSubview:self.playerView];
    // 播放器
    [self.playerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.headerImg);
    }];
    self.playerView.layer.cornerRadius = 6.0f;
    
    // 新人标识
    /*
    [self.bgView addSubview:self.ntypeBtn];
    [self.ntypeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headerImg);
        make.top.equalTo(self.headerImg.mas_top).offset(5);
        make.height.mas_equalTo(12);
        make.width.mas_equalTo(25);
    }];*/
    
    
    //在线状态标识
    [self.bgView addSubview:self.onlineImg];
    [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.headerImg.mas_bottom);
        make.right.equalTo(self.headerImg.mas_right);
        make.height.width.equalTo(@(12));
    }];
    
    
    [self.contentView addSubview:self.bottomLine];
    [self.bottomLine mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.contentView.mas_left).offset(imgOffsetX+5+imgH);
        make.height.equalTo(@(.5));
        make.right.equalTo(self.contentView.mas_right).offset(-10);
        make.bottom.offset(0);
    }];
}

-(void)updateWithModel:(GCHomeListItemModel *)model
{
    [super updateWithModel:model];
    
    // 头像
    [self.headerImg sd_setImageWithURL:[NSURL URLWithString:[model.user.avatar gc_imageUrlWithQuality:40]] placeholderImage:PlaceholderImage_UserAvatar completed:nil];
    
    if(self.item.videoLink.length>0){
        self.headerImg.hidden = YES;
        self.playerView.hidden = NO;
        //[self.playerView playVideoItem:self.videoItem completion:nil];
        //[GoChat.downloadService preloadingVideo:self.item.videoLink];
        [self.playerView prepareVideoItem:self.videoItem active:NO];
    }else{
        self.headerImg.hidden = NO;
        self.playerView.hidden = YES;
    }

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
