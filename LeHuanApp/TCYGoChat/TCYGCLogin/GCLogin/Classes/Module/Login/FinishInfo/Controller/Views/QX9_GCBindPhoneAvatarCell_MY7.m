//
//  QX9_GCBindPhoneAvatarCell_MY7.m
//  GCLogin
//
//  Created by Apple on 2023/10/26.
//

#import "QX9_GCBindPhoneAvatarCell_MY7.h"
#import "QX9_GCLoginFinishInfoModel_MY7.h"
#import <GCPublic/GCPublic.h>
#import "GCUserModel.h"


@interface QX9_GCBindPhoneAvatarCell_MY7 ()
@property (nonatomic,strong)UIImageView *avtarImgView;
@property (nonatomic,strong)QX9_GCLoginFinishInfoModel_MY7 *infoModel;
@end

@implementation QX9_GCBindPhoneAvatarCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self configSubViews];
    }
    return self;
}


- (void)configSubViews
{
    [self.contentView addSubview:self.avtarImgView];
    CGFloat imgH = 80;
    [self.avtarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerY.equalTo(self.contentView.mas_centerY);
        make.centerX.equalTo(self.contentView.mas_centerX);
        make.width.height.equalTo(@(imgH));
    }];
    
}


#pragma mark - getter

-(UIImageView *)avtarImgView{
    if (!_avtarImgView) {
        _avtarImgView = [UIImageView new];
        _avtarImgView.contentMode = UIViewContentModeScaleAspectFill;
        _avtarImgView.backgroundColor = UIColor.clearColor;
        _avtarImgView.layer.cornerRadius = 10;
        _avtarImgView.clipsToBounds = YES;
    
        _avtarImgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(singleTapAction)];
        [_avtarImgView addGestureRecognizer:singleTap];
        [self.contentView addSubview:_avtarImgView];
        
    }
    return _avtarImgView;
}


- (void)updateItems:(QX9_GCLoginFinishInfoModel_MY7 *)model
          userModel:(GCUserModel*)userModel
{
    _infoModel = model;
    
    if(userModel.avatar){
        NSString *avatarString = userModel.avatar;
        // 第三方图片资源，不需要质量分
        if ([userModel.avatar containsString:@"qxfile1.biaoliapp.cn"]) {
            avatarString = [userModel.avatar gc_imageUrlWithQuality:20];
        }
        [self.avtarImgView sd_setImageWithURL:[NSURL URLWithString:avatarString] placeholderImage:PlaceholderImage_UserAvatar];
    }else{
        [self.avtarImgView sd_setImageWithURL:[NSURL URLWithString:[self getAvatarUrl]] placeholderImage:PlaceholderImage_UserAvatar];
    }
}

- (NSString *)getAvatarUrl
{
    if(self.infoModel.gender == GCGenderTypeMale){
        return AppDefaultMaleAvatarUrl;
    }else{
        return AppDefaultFeMaleAvatarUrl;
    }
}



#pragma mark - actions

- (void)singleTapAction
{
    if(self.tapImageHandler){
        self.tapImageHandler();
    }
}

@end
