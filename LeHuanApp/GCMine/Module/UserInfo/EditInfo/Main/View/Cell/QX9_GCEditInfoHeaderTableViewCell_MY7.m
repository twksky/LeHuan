//
//  GCEditInfoHeaderTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoHeaderTableViewCell_MY7.h"
#import "GCPublic.h"
#import "MWCache+MemoryAndDisk.h"

@interface QX9_GCEditInfoHeaderTableViewCell_MY7 ()
/** 头像 */
@property (nonatomic, strong) UIImageView *headerImg;

@property (nonatomic ,strong) UIView *uploadImgV;
@end

@implementation QX9_GCEditInfoHeaderTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        self.backgroundColor = [UIColor whiteColor];
        self.contentView.backgroundColor = [UIColor whiteColor];
        
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

- (void)configSubviews
{
    [self.contentView addSubview:self.headerImg];
    CGFloat imgH = 90;
    CGFloat topOffsetY = 20;
    [self.headerImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(topOffsetY);
        make.centerX.offset(0);
        make.width.height.mas_equalTo(imgH);
        make.bottom.offset(-50);
    }];
    
    GCViewRadius(_headerImg, imgH/2.0f);
    [self.contentView addSubview:self.uploadImgV];
    
    CGFloat uploadImgW = 74;
    CGFloat uploadImgH = 20;
    
    [self.uploadImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(_headerImg.mas_bottom).offset(0);
        make.centerX.offset(0);
        make.width.equalTo(@(uploadImgW));
        make.height.equalTo(@(uploadImgH));
    }];
    GCViewRadius(self.uploadImgV, uploadImgH/2.0f);
    
    [self.contentView addSubview:self.awardLab];
    
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.uploadImgV.mas_bottom).offset(10);
        make.centerX.offset(0);
        make.height.mas_equalTo(20);
    }];
    
    [self.contentView addSubview:self.subLab];
    
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.equalTo(self.uploadImgV.mas_centerX);
        make.centerY.equalTo(self.uploadImgV.mas_centerY);
       // make.height.equalTo(@(uploadImgH));
       // make.width.equalTo(@(uploadImgW));
        
    }];
   // [self.contentView bringSubviewToFront:self.subLab];
    
}



-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    
    self.mainLab.hidden = YES;
    
    if (itemModel.avatar) {
        // 头像
        [self.headerImg sd_setImageWithURL:[NSURL URLWithString:itemModel.avatar] placeholderImage:nil];
    }else{
        NSString *avatarUrl = MWCache.user.isMale ? @"https://oss-pic.gxqingmeng.cn/user/icon/male_1009.jpg": @"https://oss-pic.gxqingmeng.cn/user/icon/female_1009.jpg";
        [self.headerImg sd_setImageWithURL:[NSURL URLWithString:avatarUrl] placeholderImage:nil];
    }
    
    // 奖励
    self.awardLab.text = itemModel.award;
    // 审核状态
    self.subLab.textColor = UIColor.whiteColor;
    self.subLab.text = itemModel.subTitle;
    
    self.uploadImgV.hidden = (itemModel.subTitle.length <=0);
    
    self.awardLab.backgroundColor = [UIColor clearColor];
   // self.subLab.backgroundColor = [UIColor redColor];
}
#pragma mark -- lazy

/** headerImg */
-(UIImageView *)headerImg{
    if (!_headerImg) {
        _headerImg = [UIImageView new];
        _headerImg.contentMode = UIViewContentModeScaleAspectFill;
        _headerImg.layer.borderColor = Color(@"#9F3AFF").CGColor;
        _headerImg.layer.borderWidth = 1.0f;
       
        //[self.contentView addSubview:_headerImg];
    }
    return _headerImg;
}

- (UIView *)uploadImgV
{
    if (!_uploadImgV) {
        _uploadImgV = UIView.new;
        _uploadImgV.backgroundColor = [UIColor colorWithWhite:0 alpha:0.7];
        /*
        UILabel *titleLb = UILabel.new;
        titleLb.font = Fnt(12);
        titleLb.textColor = UIColor.whiteColor;
        titleLb.textAlignment = NSTextAlignmentCenter;
        [_uploadImgV addSubview:titleLb];
        [titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.offset(0);
            make.centerY.offset(0);
        }];*/
    }
    return _uploadImgV;
}

@end
