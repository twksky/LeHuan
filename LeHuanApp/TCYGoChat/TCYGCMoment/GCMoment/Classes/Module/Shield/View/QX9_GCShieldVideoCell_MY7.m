//
//  GCShieldVideoCell.m
//  GCMoment
//
//  Created by Yufei on 2022/1/29.
//

#import "QX9_GCShieldVideoCell_MY7.h"

#import <GCPublic/GCPublic.h>
#import <GCPublic/NSDate+Extension.h>
 
#import <AFNetworking/UIButton+AFNetworking.h>

@interface QX9_GCShieldVideoCell_MY7 ()

/// 内容
@property (nonatomic, strong) UILabel * contentLab;

/// 视频
@property (nonatomic, strong) UIButton * videoV;


@end


@implementation QX9_GCShieldVideoCell_MY7

- (void)setCellData:(GCShieldMomentItem *)data {
    [super setCellData:data];
    
    self.contentLab.text = data.moment.text;
    [self.videoV setImageForState:UIControlStateNormal withURL:[NSURL URLWithString:[data.moment.video.cover gc_imageUrlWithQuality:60]]];
    
    GCPhotoModel * video = [GCPhotoModel new];
    video.width = data.moment.video.width;
    video.height = data.moment.video.height;
    CGSize oneImgSize = [self.class photoContentSizeWithItem:video];
    //只有一张图片时
    [self.videoV mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(58);
        make.top.equalTo(self.contentLab.mas_bottom).offset(10);
        make.width.mas_equalTo(oneImgSize.width);
        make.height.mas_equalTo(oneImgSize.height);
    }];
    
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        [self setupView];
    }
    return self;
}

//布局
- (void)setupView {
    [super setupView];
    
    [self.contentView addSubview:self.contentLab];
    [self.contentLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.nameLab);
        make.right.offset(-35);
        make.top.equalTo(self.nameLab.mas_bottom).offset(10);
    }];
  
    [self.contentView addSubview:self.videoV];
    [self.videoV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(134);
        make.height.mas_equalTo(182);
        make.left.offset(58);
        make.top.equalTo(self.contentLab.mas_bottom).offset(10);
    }];
    
    
    [self.contentView addSubview:self.cancelBlockBtn];
    [self.cancelBlockBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.videoV.mas_bottom).offset(10);
        make.right.offset(-16);
        make.bottom.offset(-16);
        make.height.mas_equalTo(26);
    }];
}

#pragma mark- Event

#pragma mark- Getting
- (UIButton *)videoV {
    if (!_videoV) {
        _videoV = [[UIButton alloc] init];
        _videoV.imageView.contentMode = UIViewContentModeScaleAspectFill;
        _videoV.layer.cornerRadius = 6;
        _videoV.clipsToBounds = YES;
        UIImageView * iconV = [UIImageView new];
        iconV.image = [GCMomentModuleService imageNamed:@"moment_icon_video_indicator"];
        [_videoV addSubview:iconV];
        [iconV mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(44);
            make.center.equalTo(_videoV);
        }];
        
        WeakSelf(self);
        
        [_videoV handleControlEvent:UIControlEventTouchUpInside withBlock:^{
            StrongSelf(self);
            !self.videoPlayBlk?:self.videoPlayBlk(self.moment.moment.video);
        }];
    }
    return _videoV;
}

- (UILabel *)contentLab {
    if (!_contentLab) {
        _contentLab = [[UILabel alloc] init];
        _contentLab.textColor = GCColor_Text1;
        _contentLab.font = GCFont_Regular(14);
        _contentLab.numberOfLines = 0;
    }
    return _contentLab;
}


@end
