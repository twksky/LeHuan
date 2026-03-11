//
//  QX9_GCHomeEnterCollectionCell_MY7.m
//  GCHome
//
//  Created by Apple on 2023/12/4.
//

#import "QX9_GCHomeEnterCollectionCell_MY7.h"
#import <GCPublic/GCDataSource.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCHomeEnterCollectionCell_MY7 ()
@property (nonatomic, strong) UIImageView *iconImg;
@property (nonatomic, strong) UIView *visitMeView;

@end

@implementation QX9_GCHomeEnterCollectionCell_MY7



- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

- (void)configSubview
{
    [self.contentView addSubview:self.iconImg];
    [self.iconImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.contentView);
    }];
    
}

- (UIImageView *)iconImg
{
    if(!_iconImg){
        _iconImg = UIImageView.new;
    }
    return _iconImg;
}



-(void)updateWithModel:(GCGlobalConfigIndexItem *)model
{
    NSString *imgName = nil;
    switch (model.itemId) {
        case GCHomeHeaderEnterTypeVideo:
            imgName = @"home_header_video";
            break;
        case GCHomeHeaderEnterTypeVoice:
            imgName = @"home_header_voice";
            break;
        case GCHomeHeaderEnterTypeShare:
            imgName = @"home_header_share";
            break;
        case GCHomeHeaderEnterTypeVisiteMe:
            imgName = @"home_header_visit2";
            break;
        case GCHomeHeaderEnterTypeFreeChat:
            imgName = @"home_header_freechat";
            break;
        case GCHomeHeaderEnterTypeTask:
            imgName = @"home_header_task";
            break;
        case GCHomeHeaderEnterActiveData:
            imgName = @"home_header_active_data";
            break;
        default:
            imgName = @"";
            break;
    }
    self.iconImg.image = [GCHomeModuleService imageNamed:imgName];
}



- (void)updateVisiteView:(NSArray *)array
{
    if(array.count >= 3){
        self.iconImg.image = [GCHomeModuleService imageNamed:@"home_header_visit"];
        [self visitMeView];
        
        UIImageView *centerView = [self.visitMeView viewWithTag:100];
        
        UIImageView *leftImgV = [self.visitMeView viewWithTag:101];
        UIImageView *rightImgV = [self.visitMeView viewWithTag:102];
        
        [centerView sd_setImageWithURL:[NSURL URLWithString:[array.firstObject gc_imageUrlWithQuality:40]]];
        [leftImgV sd_setImageWithURL:[NSURL URLWithString:[array[1] gc_imageUrlWithQuality:40]]];
        [rightImgV sd_setImageWithURL:[NSURL URLWithString:[array[2] gc_imageUrlWithQuality:40]]];
        
    }else{
        MWRemoveView(_visitMeView);
        self.iconImg.image = [GCHomeModuleService imageNamed:@"home_header_visit2"];
    }
}

#pragma mark - getter

- (UIView *)visitMeView
{
    if(!_visitMeView){
        _visitMeView = UIView.new;
        _visitMeView.backgroundColor = [UIColor clearColor];
        CGFloat smallW = 30;
        CGFloat bigW = 37;
        UIImageView *iconImgLeft = [self commonImgView];
        iconImgLeft.layer.cornerRadius = smallW/2.0f;
        iconImgLeft.tag = 101;
        UIImageView *iconImgRight = [self commonImgView];
        iconImgRight.tag = 102;
        iconImgRight.layer.cornerRadius = smallW/2.0f;
        UIImageView *centerView = [self commonImgView];
        centerView.tag = 100;
        centerView.layer.cornerRadius = bigW/2.0f;
        
        
        
        [_visitMeView addSubview:iconImgLeft];
        [_visitMeView addSubview:iconImgRight];
        [_visitMeView addSubview:centerView];
        
        [iconImgLeft mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(_visitMeView.mas_centerY);
            make.right.equalTo(_visitMeView.mas_centerX).offset(-2);
            make.width.height.equalTo(@(smallW));
        }];
        
        [iconImgRight mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(_visitMeView.mas_centerY);
            make.left.equalTo(_visitMeView.mas_centerX).offset(2);
            make.width.height.equalTo(@(smallW));
        }];
        [centerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(_visitMeView.mas_centerY);
            make.centerX.equalTo(_visitMeView.mas_centerX);
            make.width.height.equalTo(@(bigW));
        }];
        [self.iconImg addSubview:_visitMeView];
        
        [_visitMeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.iconImg.mas_top).offset(14);
            make.left.equalTo(self.iconImg.mas_left);
            make.right.equalTo(self.iconImg.mas_right);
            make.height.equalTo(@(bigW));
        }];
        
    }
    return _visitMeView;
}


- (UIImageView *)commonImgView
{
    UIImageView *imgV = UIImageView.new;
   // imgV.backgroundColor = [UIColor redColor];
    imgV.clipsToBounds = YES;
    imgV.layer.borderColor = UIColor.whiteColor.CGColor;
    imgV.layer.borderWidth = 1.0f;
    return imgV;
}


@end
