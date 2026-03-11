//
//  GCShieldBaseCell.m
//  GCMoment
//
//  Created by Yufei on 2022/2/28.
//

#import "QX9_GCShieldBaseCell_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCShieldBaseCell_MY7 ()

@property (nonatomic, strong) GCShieldMomentItem * moment;
@property (nonatomic, strong) GCUserModel * userInfo;



@end

@implementation QX9_GCShieldBaseCell_MY7

- (void)awakeFromNib {
    [super awakeFromNib];
    // Initialization code
}

- (void)setSelected:(BOOL)selected animated:(BOOL)animated {
    [super setSelected:selected animated:animated];

    // Configure the view for the selected state
}

- (void)setCellData:(GCShieldMomentItem *)data {
    self.moment = data;
    self.userInfo = data.moment.owner;
    
    [self.headV sd_setImageWithURL:[NSURL URLWithString:[data.moment.owner.avatar gc_imageUrlWithQuality:20]] forState:UIControlStateNormal];
    [self.nameLab setTitle:data.moment.owner.nickname forState:UIControlStateNormal];

    GCSetRedUserName(data.moment.owner, self.nameLab);
}

//布局
- (void)setupView {
    [self.contentView addSubview:self.headV];
    [self.headV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(40);
        make.left.offset(16);
        make.top.offset(10);
    }];
    self.headV.layer.cornerRadius = 20;
    self.headV.clipsToBounds = YES;
    
    [self.contentView addSubview:self.nameLab];
    [self.nameLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.headV.mas_right).offset(6);
        make.right.offset(-16);
        make.top.equalTo(self.headV);
        make.height.mas_equalTo(15);
    }];
}

#pragma mark- Event
/// 头部点击
- (void)headerAction {
    !self.goUserInfoBlk?:self.goUserInfoBlk(self.userInfo.userId);
}
//取消屏蔽
- (void)cancelBlockAction {
    !self.cancelBlockBlk?:self.cancelBlockBlk(self.moment);
}

#pragma mark- Getting
- (UIButton *)headV {
    if (!_headV) {
        _headV = [UIButton new];
        _headV.backgroundColor = GCColor_Background;
        [_headV addTarget:self action:@selector(headerAction)  forControlEvents:UIControlEventTouchUpInside];
        _headV.imageView.contentMode = UIViewContentModeScaleAspectFill;
        _headV.contentHorizontalAlignment= UIControlContentHorizontalAlignmentFill;//水平方向拉伸
        _headV.contentVerticalAlignment = UIControlContentVerticalAlignmentFill;//垂直方向拉伸
    }
    return _headV;
}
        
 
- (UIButton *)nameLab {
    if (!_nameLab) {
        _nameLab = [UIButton new];
        [_nameLab addTarget:self action:@selector(headerAction)  forControlEvents:UIControlEventTouchUpInside];
        [_nameLab setTitleColor:GCColor_Text3 forState:UIControlStateNormal];
        _nameLab.titleLabel.font = GCFont_Regular(12);
        _nameLab.titleLabel.textAlignment = NSTextAlignmentLeft;
        _nameLab.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
    }
    return _nameLab;
}
   

- (UIButton *)cancelBlockBtn {
  if (!_cancelBlockBtn) {
      _cancelBlockBtn = [UIButton new];
      [_cancelBlockBtn setBackgroundImage:[UIImage imageWithColor:GCColorFromStringA(@"#F53A67", 0.05)] forState:UIControlStateNormal];
      [_cancelBlockBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
      [_cancelBlockBtn setTitle:@"取消屏蔽" forState:UIControlStateNormal];
      _cancelBlockBtn.titleLabel.font = GCFont_Regular(12);
      [_cancelBlockBtn addTarget:self action:@selector(cancelBlockAction)  forControlEvents:UIControlEventTouchUpInside];
      [_cancelBlockBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 8, 0, 8)];
      _cancelBlockBtn.layer.cornerRadius = 13;
      _cancelBlockBtn.clipsToBounds = YES;
  }
  return _cancelBlockBtn;
}

#pragma mark-
/// 当张图片视频显示区域大小
+ (CGSize)photoContentSizeWithItem:(GCPhotoModel *)photo {

    CGFloat radio = photo.width*1.0 / photo.height;
    if (radio > 1) {
        return CGSizeMake(182, 182 / radio);
    } else if (radio < 1) {
        return CGSizeMake(182 * radio, 182);
    } else {
        return CGSizeMake(182, 182);
    }

    return CGSizeZero;
}

@end
