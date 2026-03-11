//
//  GCVipDetailCollectionViewCell.m
//  GCMine
//
//  Created by Apple on 2023/4/10.
//

#import "QX9_GCVipDetailCollectionViewCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCVipDetailCollectionViewCell_MY7 ()


@property (nonatomic, strong)UILabel *titleLabel;
@property (nonatomic, strong)UILabel *desLabel;


@property (nonatomic, strong)UIImageView *placeholderImg;

// 我自己的肖像
@property (nonatomic, strong)UIImageView *portraitImg;
@property (nonatomic, strong)UIImageView *portraitContainer;
@property (nonatomic, strong)UIImageView *portraitTag; //专属VIptag

//异性头像
@property (nonatomic, strong)UIImageView *oppositeImg;
@property (nonatomic, strong)UIImageView *oppositeContainer;



#pragma mark -  聊天5折
@property (nonatomic, strong)UIImageView *disImg;
@property (nonatomic, strong)UILabel *disLb;
@property (nonatomic, strong)QX9_GCVipPrivilegeModel_MY7 *model;

#pragma mark -  优先推荐
@property (nonatomic, strong)UIImageView *recOppositeImg;

@property (nonatomic, strong)UIImageView *recPortraitImg;
@property (nonatomic, strong)UIImageView *recPortraitContainer;
@property (nonatomic, strong)UIImageView *recLoveImg;

#pragma mark - 昵称变色
@property (nonatomic, strong)UILabel *nickNameLb;






@end

@implementation QX9_GCVipDetailCollectionViewCell_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    
    [self.contentView addSubview:self.placeholderImg];
    [self.contentView addSubview:self.portraitContainer];
    [self.contentView addSubview:self.portraitImg];
   
    [self.contentView addSubview:self.desLabel];
    [self.contentView addSubview:self.titleLabel];
    
    [self.contentView addSubview:self.disImg];
    [self.disImg addSubview:self.disLb];
    
    [self.contentView addSubview:self.oppositeContainer];
    [self.contentView addSubview:self.oppositeImg];
    
    // 优选推荐
    [self.contentView addSubview:self.recOppositeImg];
    [self.contentView addSubview:self.recPortraitContainer];
    [self.contentView addSubview:self.recPortraitImg];
    [self.contentView addSubview:self.recLoveImg];
    
    [self.contentView addSubview:self.portraitTag];
    
    [self.contentView addSubview:self.nickNameLb];
    
    
    
    [self.desLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.contentView.mas_bottom).offset(-5);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(18));
    }];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.desLabel.mas_top).offset(-15);
        make.left.equalTo(self.contentView.mas_left);
        make.right.equalTo(self.contentView.mas_right);
        make.height.equalTo(@(22));
    }];

}


- (void)updateItem:(QX9_GCVipPrivilegeModel_MY7 *)model
{
    _model = model;
    self.titleLabel.text = [model getTitle];
    self.desLabel.text = [model getDes];
    
    [self reLayoutSubViews:model.type];
    
    if(model.type == GCVipPrivilegeTypeVisitHistory){
        self.portraitTag.hidden = NO;
    }else{
        self.portraitTag.hidden = YES;
    }
    
//    if(model.type == GCVipPrivilegeTypeRecommend){
//        self.recOppositeImg.hidden = NO;
//        self.recPortraitImg.hidden = NO;
//        self.recPortraitContainer.hidden = NO;
//        self.recLoveImg.hidden = NO;
//        self.portraitTag.hidden = NO;
//
//    }else{
//        self.recOppositeImg.hidden = YES;
//        self.recPortraitImg.hidden = YES;
//        self.recPortraitContainer.hidden = YES;
//        self.recLoveImg.hidden = YES;
//
//    }
    
}


- (void)reLayoutSubViews:(NSInteger)type
{
    switch(type) {
        case GCVipPrivilegeTypeChat:
            [self layOutChatView];
            break;
        case GCVipPrivilegeTypeVideo:
            [self layoutVideoView];
            break;
        case GCVipPrivilegeTypeDaShan:
            [self layoutDaShanView];
            break;
        case GCVipPrivilegeTypeVisitHistory:
            [self layoutHistoryView];
            break;
        case GCVipPrivilegeTypeRecommend:
            [self layoutRecommendView];
            break;
        case GCVipPrivilegeTypeHotMoment:
            [self layoutHotMomentView];
            break;
        case GCVipPrivilegeTypeSpecialColor:
            [self layoutColorView];
            break;
        case GCVipPrivilegeTypeSpecialTag:
            [self layoutSpecialView];
            break;
        default:
            [self layOutChatView];
            break;
    }
}


- (void)layOutChatView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 25;
    
   
    UIImage *image = [GCMineModuleService imageNamed:@"vip_chat_dis_bg"];
    
    CGFloat imgH = 100;
   
    float rate = image.size.width/image.size.height;
    CGFloat imgW = imgH*rate;
    
    
    self.placeholderImg.image = image;

    //self.placeholderImg.backgroundColor = UIColor.blueColor;
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(imgH));
        make.width.equalTo(@(imgW));
    }];
    
    
    float disRateX = imgW/337.0f;
    float disRateY = imgH/210.0f;
    
    
    CGFloat disTopY = 40*disRateY;
    CGFloat disRightX = 160*disRateX;
    
    CGFloat disH = 40;
   // self.disImg.backgroundColor = [UIColor redColor];
    
    [self.disImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.placeholderImg.mas_top).offset(-disTopY);
        make.left.equalTo(self.placeholderImg.mas_right).offset(-disRightX);
//        make.top.equalTo(superView.mas_top).offset(-disTopY);
//        make.left.equalTo(superView.mas_right).offset(-disRightX);
        make.height.width.equalTo(@(disH));
       
    }];
    
    [self.disLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.disImg);
    }];
    self.disLb.text = @"5折";
    self.disLb.transform = CGAffineTransformMakeRotation(30 * M_PI / 180.0);
    
    
    CGFloat portraitImgH = 50;
    [self.portraitImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.placeholderImg.mas_top).offset(10);
        make.right.equalTo(self.placeholderImg.mas_left).offset(-5);
        make.height.width.equalTo(@(portraitImgH));
    }];
    self.portraitImg.layer.cornerRadius = portraitImgH/2.0f;
    self.portraitImg.clipsToBounds = YES;
    
    
    CGFloat oppositeImgH = 40;
    [self.oppositeImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.placeholderImg.mas_bottom).offset(-0);
        make.left.equalTo(self.placeholderImg.mas_right).offset(0);
        make.height.width.equalTo(@(oppositeImgH));
    }];
    //self.oppositeImg.layer.cornerRadius = oppositeImgH/2.0f;
    
    
    GCUserModel *userModel = MWCache.user;
    
    [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    
    self.oppositeImg.image = (userModel.gender == GCGenderTypeFemale) ? [GCMineModuleService imageNamed:@"vip_chat_male_head"] : [GCMineModuleService imageNamed:@"vip_chat_female_head"];
    
    
    self.placeholderImg.hidden = NO;
    self.portraitImg.hidden = NO;
    self.portraitContainer.hidden = YES;
    self.portraitTag.hidden = YES;
    self.oppositeImg.hidden = NO;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = NO;
    self.disImg.hidden = NO;
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = YES;
    self.recPortraitContainer.hidden = YES;
    self.recLoveImg.hidden = YES;
    self.nickNameLb.hidden = YES;
    
    
}



- (void)layoutVideoView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 45;
    UIImage *image = [GCMineModuleService imageNamed:@"vip_vedio_line"];
    
    CGFloat placeHolderH = 40;
    float rate = image.size.width/image.size.height;
    CGFloat placeHolderW = placeHolderH*rate;
    
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(placeHolderH));
        make.width.equalTo(@(placeHolderW));
    }];
    
    self.placeholderImg.image = image;
    // 折扣显示
    
    CGFloat disH = 40;
   // self.disImg.backgroundColor = [UIColor redColor];
    
    [self.disImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.placeholderImg.mas_centerX).offset(5);
        make.bottom.equalTo(self.placeholderImg.mas_top).offset(2);
        make.height.width.equalTo(@(disH));
    }];
    [self.disLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.disImg);
    }];
    self.disLb.text = @"8折";
    self.disLb.transform = CGAffineTransformMakeRotation(30 * M_PI / 180.0);
    
    
    float placeRateX = placeHolderW/241.0f;
    float placeRateY = placeHolderH/81.0f;
    
    CGFloat portraitLeft = placeRateX*45;
    CGFloat portraitContainerH = 78;
    
    
    [self.portraitContainer mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.placeholderImg.mas_bottom).offset(10);
        make.right.equalTo(self.placeholderImg.mas_left).offset(portraitLeft);
        make.height.width.equalTo(@(portraitContainerH));
    }];
    self.portraitContainer.image = [GCMineModuleService imageNamed:@"vip_portrait"];
    
    CGFloat portraitImgH = portraitContainerH -15;
    
    [self.portraitImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.portraitContainer.mas_centerX);
        make.centerY.equalTo(self.portraitContainer.mas_centerY);
        make.height.width.equalTo(@(portraitImgH));
    }];
    
    self.portraitImg.layer.cornerRadius = (portraitImgH)/2.0f;
    self.portraitImg.clipsToBounds = YES;
    

    
    GCUserModel *userModel = MWCache.user;
    [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];

   
    
    // 异性头像
    
    CGFloat oppositeH = 55;
    
    CGFloat oppositeRight = placeRateX*45;
    [self.oppositeContainer mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.portraitContainer.mas_centerY);
        make.left.equalTo(self.placeholderImg.mas_right).offset(-oppositeRight);
        make.height.width.equalTo(@(oppositeH));
    }];
    self.oppositeContainer.image = [GCMineModuleService imageNamed:@"vip_portrait"];
    [self.oppositeImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.oppositeContainer.mas_centerX);
        make.centerY.equalTo(self.oppositeContainer.mas_centerY);
        make.height.width.equalTo(@(oppositeH-3));
    }];
    
    self.oppositeImg.image = (userModel.gender == GCGenderTypeFemale) ? [GCMineModuleService imageNamed:@"vip_chat_male_head"] : [GCMineModuleService imageNamed:@"vip_chat_female_head"];
    
    

    self.placeholderImg.hidden = NO;
    self.portraitImg.hidden = NO;
    self.portraitContainer.hidden = NO;
    self.portraitTag.hidden = YES;
    self.oppositeImg.hidden = NO;
    self.oppositeContainer.hidden = NO;
    self.disLb.hidden = NO;
    self.disImg.hidden = NO;
    
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = YES;
    self.recPortraitContainer.hidden = YES;
    self.recLoveImg.hidden = YES;
    self.nickNameLb.hidden = YES;
}


- (void)layoutDaShanView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 10;
    GCUserModel *userModel = MWCache.user;
    
    UIImage *image = (userModel.gender == GCGenderTypeFemale) ? [GCMineModuleService imageNamed:@"vip_dasha_male"] : [GCMineModuleService imageNamed:@"vip_dasha_female"];
    
    CGFloat placeHolderH = 130;
    float rate = image.size.width/image.size.height;
    CGFloat placeHolderW = placeHolderH*rate;
    
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(placeHolderH));
        make.width.equalTo(@(placeHolderW));
    }];
    
    self.placeholderImg.image = image;
    
    self.placeholderImg.hidden = NO;
    self.portraitImg.hidden = YES;
    self.portraitContainer.hidden = YES;
    self.portraitTag.hidden = YES;
    self.oppositeImg.hidden = YES;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = YES;
    self.disImg.hidden = YES;
    
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = YES;
    self.recPortraitContainer.hidden = YES;
    self.recLoveImg.hidden = YES;
    self.nickNameLb.hidden = YES;
    
}



- (void)layoutHistoryView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 15;
    GCUserModel *userModel = MWCache.user;
    
    UIImage *image = (userModel.gender == GCGenderTypeFemale) ? [GCMineModuleService imageNamed:@"vip_history_male"] : [GCMineModuleService imageNamed:@"vip_history_female"];
    
    CGFloat placeHolderH = 110;
    float rate = image.size.width/image.size.height;
    CGFloat placeHolderW = placeHolderH*rate;
    
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(placeHolderH));
        make.width.equalTo(@(placeHolderW));
    }];
    self.placeholderImg.image = image;
    
    CGFloat portraitContainerH = 65;
    
    
    [self.portraitContainer mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.placeholderImg.mas_centerX);
        make.centerY.equalTo(self.placeholderImg.mas_centerY);
        make.height.width.equalTo(@(portraitContainerH));
    }];
    self.portraitContainer.image = [GCMineModuleService imageNamed:@"vip_portrait"];
    
    CGFloat portraitImg = portraitContainerH - 15;
    [self.portraitImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.portraitContainer.mas_centerX);
        make.centerY.equalTo(self.portraitContainer.mas_centerY);
        make.height.width.equalTo(@(portraitImg));
    }];
    
    [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    
    [self.portraitTag mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.portraitContainer.mas_centerX);
        make.top.equalTo(self.portraitContainer.mas_bottom).offset(-15);
        make.height.equalTo(@(20));
        make.width.equalTo(@(35));
    }];
    
    
    self.portraitImg.layer.cornerRadius = (portraitImg)/2.0f;
    self.portraitImg.clipsToBounds = YES;
    
    
    
    
    self.placeholderImg.hidden = NO;
    self.portraitImg.hidden = NO;
    self.portraitContainer.hidden = NO;
    self.portraitTag.hidden = NO;
    self.oppositeImg.hidden = YES;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = YES;
    self.disImg.hidden = YES;
    
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = YES;
    self.recPortraitContainer.hidden = YES;
    self.recLoveImg.hidden = YES;
    self.nickNameLb.hidden = YES;
    
}



- (void)layoutRecommendView
{
   
    UIView *superView = self.contentView;
    
    CGFloat oppositeImgH = 100;
    CGFloat oppositeImgW = 0.78 *oppositeImgH;
    CGFloat topY = 20;
    [self.recOppositeImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(topY);
        make.left.equalTo(superView.mas_centerX);
        make.height.equalTo(@(oppositeImgH));
        make.width.equalTo(@(oppositeImgW));
    }];
    self.recOppositeImg.transform = CGAffineTransformMakeRotation(20 * M_PI / 180.0);
    
    GCUserModel *userModel = MWCache.user;
    self.recOppositeImg.image = (userModel.gender == 11) ? [GCMineModuleService imageNamed:@"vip_recommend_male"] :   [GCMineModuleService imageNamed:@"vip_recommend_female"];
    
    [self.recPortraitContainer mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(topY);
        make.right.equalTo(superView.mas_centerX);
        make.height.equalTo(@(oppositeImgH));
        make.width.equalTo(@(oppositeImgW));
    }];
    
    self.recPortraitContainer.image =  [GCMineModuleService imageNamed:@"vip_special_bg"];
    
    self.recPortraitContainer.transform = CGAffineTransformMakeRotation(-20 * M_PI / 180.0);
    CGFloat portraitH = oppositeImgH -15;
    
    [self.recPortraitImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.recPortraitContainer.mas_centerX);
        make.centerY.equalTo(self.recPortraitContainer.mas_centerY);
        make.height.equalTo(@(portraitH));
        make.width.equalTo(@(oppositeImgW-15));
    }];
    
    self.recPortraitImg.contentMode = UIViewContentModeScaleAspectFill;
    self.recPortraitImg.layer.cornerRadius = 10;
    self.recPortraitImg.clipsToBounds = YES;
    self.recPortraitImg.transform = CGAffineTransformMakeRotation(-20 * M_PI / 180.0);
    [self.recPortraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    
    
    self.recLoveImg.image = [GCMineModuleService imageNamed:@"vip_recommend_love"];
    
    [self.recLoveImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.recPortraitContainer.mas_bottom).offset(-20);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(21));
        make.width.equalTo(@(25));
    }];
    
    [self.portraitTag mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.portraitContainer.mas_top).offset(10);
        make.right.equalTo(superView.mas_centerX).offset(-15);
        make.height.equalTo(@(20));
        make.width.equalTo(@(35));
    }];
    
    
    self.placeholderImg.hidden = YES;
    self.portraitImg.hidden = YES;
    self.portraitContainer.hidden = YES;
    self.portraitTag.hidden = NO;
    self.oppositeImg.hidden = YES;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = YES;
    self.disImg.hidden = YES;
    
    
    self.recOppositeImg.hidden = NO;
    self.recPortraitImg.hidden = NO;
    self.recPortraitContainer.hidden = NO;
    self.recLoveImg.hidden = NO;
    self.nickNameLb.hidden = YES;
    
}


- (void)layoutHotMomentView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 15;
    GCUserModel *userModel = MWCache.user;
    
    UIImage *image = (userModel.gender == GCGenderTypeFemale) ? [GCMineModuleService imageNamed:@"vip_hot_bg_male"] : [GCMineModuleService imageNamed:@"vip_hot_bg_female"];
    
    CGFloat placeHolderH = 110;
    float rate = image.size.width/image.size.height;
    CGFloat placeHolderW = placeHolderH*rate;
    
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(placeHolderH));
        make.width.equalTo(@(placeHolderW));
    }];
    self.placeholderImg.image = image;
    
    
    
    float placeHRate = placeHolderH/195.0f;
    
    float placeWRate = placeHolderW/444.0f;
    
    
    float portraitY = placeHRate * 70;
    float portraitX = placeWRate *30;
    
    CGFloat portraitH = 50;
    
    [self.portraitImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.placeholderImg.mas_top).offset(portraitY);
        make.left.equalTo(self.placeholderImg.mas_left).offset(portraitX);
        make.height.width.equalTo(@(portraitH));
    }];
    
    self.portraitImg.clipsToBounds = YES;
    self.portraitImg.layer.cornerRadius = portraitH/2.0f;
    
    [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    

    self.placeholderImg.hidden = NO;
    self.portraitImg.hidden = NO;
    self.portraitContainer.hidden = YES;
    self.portraitTag.hidden = YES;
    self.oppositeImg.hidden = YES;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = YES;
    self.disImg.hidden = YES;
    
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = YES;
    self.recPortraitContainer.hidden = YES;
    self.recLoveImg.hidden = YES;
    self.nickNameLb.hidden = YES;
}


- (void)layoutColorView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 20;
    GCUserModel *userModel = MWCache.user;
    
    UIImage *image = [GCMineModuleService imageNamed:@"vip_nickname_bg"];
    
    CGFloat placeHolderH = 90;
    float rate = image.size.width/image.size.height;
    CGFloat placeHolderW = placeHolderH*rate;
    
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(placeHolderH));
        make.width.equalTo(@(placeHolderW));
    }];
    self.placeholderImg.image = image;
    
    float placeHRate = placeHolderH/154.0f;
    
    float placeWRate = placeHolderW/373.0f;
    
    float portraitY = placeHRate * 80;
    float portraitX = placeWRate *36;
    
    CGFloat portraitH = 50;
    
    [self.portraitImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.placeholderImg.mas_top).offset(portraitY);
        make.left.equalTo(self.placeholderImg.mas_left).offset(portraitX);
        make.height.width.equalTo(@(portraitH));
    }];
    
    self.portraitImg.clipsToBounds = YES;
    self.portraitImg.layer.cornerRadius = portraitH/2.0f;
    
    [self.portraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    
    // 昵称
    
    self.nickNameLb.text = userModel.nickname;
    
    CGFloat nickOffsetX = 142.0f*placeWRate;
    [self.nickNameLb mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.portraitImg.mas_top);
        make.left.equalTo(self.placeholderImg.mas_left).offset(nickOffsetX);
        make.right.equalTo(self.placeholderImg.mas_right).offset(-20);
        make.height.equalTo(@(20));
    }];
    
    
    self.placeholderImg.hidden = NO;
    self.portraitImg.hidden = NO;
    self.portraitContainer.hidden = YES;
    self.portraitTag.hidden = YES;
    self.oppositeImg.hidden = YES;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = YES;
    self.disImg.hidden = YES;
    
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = YES;
    self.recPortraitContainer.hidden = YES;
    self.recLoveImg.hidden = YES;
    self.nickNameLb.hidden = NO;

}

- (void)layoutSpecialView
{
    UIView *superView = self.contentView;
    CGFloat offsetY = 0;
    
    UIImage *image = [GCMineModuleService imageNamed:@"vip_special_bg2"];
    
    CGFloat placeHolderH = 150;
    float rate = image.size.width/image.size.height;
    CGFloat placeHolderW = placeHolderH*rate;
    
    [self.placeholderImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(superView.mas_top).offset(offsetY);
        make.centerX.equalTo(superView.mas_centerX);
        make.height.equalTo(@(placeHolderH));
        make.width.equalTo(@(placeHolderW));
    }];
    self.placeholderImg.image = image;
    
    CGFloat portraitContainerW = placeHolderW/2.0f +5;
    CGFloat portraitContainerH = portraitContainerW*1.4;
    [self.recPortraitContainer mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.placeholderImg.mas_top).offset(20);
        make.right.equalTo(self.placeholderImg.mas_centerX).offset(25);
        make.height.equalTo(@(portraitContainerH));
        make.width.equalTo(@(portraitContainerW));
    }];
    
    self.recPortraitContainer.image =  [GCMineModuleService imageNamed:@"vip_special_bg"];
    self.recPortraitContainer.transform = CGAffineTransformMakeRotation(-20 * M_PI / 180.0);
    
    CGFloat portraitH = portraitContainerH -15;
    
    [self.recPortraitImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.recPortraitContainer.mas_centerX);
        make.centerY.equalTo(self.recPortraitContainer.mas_centerY);
        make.height.equalTo(@(portraitH));
        make.width.equalTo(@(portraitContainerW-15));
    }];
    
    GCUserModel *userModel = MWCache.user;
    
    self.recPortraitImg.contentMode = UIViewContentModeScaleAspectFill;
    self.recPortraitImg.layer.cornerRadius = 10;
    self.recPortraitImg.clipsToBounds = YES;
    self.recPortraitImg.transform = CGAffineTransformMakeRotation(-20 * M_PI / 180.0);
    [self.recPortraitImg sd_setImageWithURL:[NSURL URLWithString:userModel.avatar]];
    
    //
    
    self.recLoveImg.image = [GCMineModuleService imageNamed:@"vip_personal_tag"];
    
    [self.recLoveImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.recPortraitContainer.mas_bottom).offset(-20);
        make.centerX.equalTo(self.recPortraitContainer.mas_right);
        make.height.equalTo(@(25));
        make.width.equalTo(@(26));
    }];
    
    self.placeholderImg.hidden = NO;
   // self.portraitImg.hidden = NO;
    //self.portraitContainer.hidden = NO;
    self.portraitTag.hidden = YES;
    self.oppositeImg.hidden = YES;
    self.oppositeContainer.hidden = YES;
    self.disLb.hidden = YES;
    self.disImg.hidden = YES;
    
    
    self.recOppositeImg.hidden = YES;
    self.recPortraitImg.hidden = NO;
    self.recPortraitContainer.hidden = NO;
    self.recLoveImg.hidden = NO;
    self.nickNameLb.hidden = YES;
}

#pragma mark - getter

- (UILabel *)titleLabel
{
    if(!_titleLabel){
        _titleLabel = UILabel.new;
        _titleLabel.font = GCFont_Bold(20);
        _titleLabel.textAlignment = NSTextAlignmentCenter;
        _titleLabel.textColor = GCColor_Text1;
    }
    return _titleLabel;
}

- (UILabel *)desLabel
{
    if(!_desLabel){
        _desLabel = UILabel.new;
        _desLabel.font = GCFont_Regular(14);
        _desLabel.textAlignment = NSTextAlignmentCenter;
        _desLabel.textColor = GCColor_Text4;
    }
    return _desLabel;
}

- (UIImageView *)portraitImg
{
    if(!_portraitImg){
        _portraitImg = UIImageView.new;
    }
    return _portraitImg;
}

- (UIImageView *)placeholderImg
{
    if(!_placeholderImg){
        _placeholderImg = UIImageView.new;
    }
    return _placeholderImg;
}

- (UIImageView *)portraitContainer
{
    if(!_portraitContainer){
        _portraitContainer = UIImageView.new;
        //vip_portrait@3x
       
    }
    return _portraitContainer;
}


- (UIImageView *)disImg
{
    if(!_disImg){
        _disImg = UIImageView.new;
        _disImg.image = [GCMineModuleService imageNamed:@"vip_chat_anise"];
    }
    return _disImg;
}

- (UILabel *)disLb
{
    if(!_disLb){
        _disLb = UILabel.new;
        _disLb.font = GCFont_Bold(14);
        _disLb.textAlignment = NSTextAlignmentCenter;
        _disLb.textColor = UIColor.whiteColor;
    }
    return _disLb;
}

- (UIImageView *)oppositeImg
{
    if(!_oppositeImg){
        _oppositeImg = UIImageView.new;
        
    }
    return _oppositeImg;
}

- (UIImageView *)oppositeContainer
{
    if(!_oppositeContainer){
        _oppositeContainer = UIImageView.new;
        //vip_portrait@3x
       
    }
    return _oppositeContainer;
}



- (UIImageView *)portraitTag
{
    if(!_portraitTag){
        _portraitTag = UIImageView.new;
        _portraitTag.image = [GCMineModuleService imageNamed:@"vip_history_tag"];
        _portraitTag.hidden = YES;
    }
    return _portraitTag;
}

#pragma mark - 优先推荐
- (UIImageView *)recOppositeImg
{
    if(!_recOppositeImg){
        _recOppositeImg = UIImageView.new;
    }
    return _recOppositeImg;
}

- (UIImageView *)recPortraitImg
{
    if(!_recPortraitImg){
        _recPortraitImg = UIImageView.new;
        //_recOppositeImg.contentMode = UIViewContentModeScaleAspectFit;
        
    }
    return _recPortraitImg;
}

- (UIImageView *)recPortraitContainer
{
    if(!_recPortraitContainer){
        _recPortraitContainer = UIImageView.new;
    }
    return _recPortraitContainer;
}

- (UIImageView *)recLoveImg
{
    if(!_recLoveImg){
        _recLoveImg = UIImageView.new;
    }
    return _recLoveImg;
}


- (UILabel *)nickNameLb
{
    if(!_nickNameLb){
        _nickNameLb = UILabel.new;
        _nickNameLb.font = GCFont(14);
        _nickNameLb.textColor = [UIColor redColor];
    }
    return _nickNameLb;
}

@end
