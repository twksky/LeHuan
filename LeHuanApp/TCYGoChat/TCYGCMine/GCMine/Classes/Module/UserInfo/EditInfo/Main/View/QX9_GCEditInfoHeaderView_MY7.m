//
//  GCEditInfoHeaderView.m
//  GCMine
//
//  Created by pst on 2022/2/7.
//

#import "QX9_GCEditInfoHeaderView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCEditInfoHeaderView_MY7 ()
/** bigPicImg */
@property (nonatomic, strong) UIImageView *bigPicImg;
/** bigLab */
@property (nonatomic, strong) UILabel *bigLab;
/** bigIconImg */
@property (nonatomic, strong) UIImageView *bigIconImg;
@end

@implementation QX9_GCEditInfoHeaderView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}
#pragma mark -- UI

-(void)configSubviews{
    [self bigPicImg];
    [self bigLab];
    [self bigIconImg];
    [self createThreeUI];
}

#pragma mark -- lazy

/** bigPicImg */
-(UIImageView *)bigPicImg{
    if (!_bigPicImg) {
        _bigPicImg = [UIImageView new];
        _bigPicImg.contentMode = UIViewContentModeScaleAspectFill;
        GCViewRadius(_bigPicImg, 6);
        _bigPicImg.image = [GCMineModuleService imageNamed:@"mine_editinfo_header_temp"];
        [self addSubview:_bigPicImg];
        [_bigPicImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(26);
            make.top.mas_equalTo(self);
            make.width.height.mas_equalTo(120);
        }];
    }
    return _bigPicImg;
}
/** bigLab */
-(UILabel *)bigLab{
    if (!_bigLab) {
        _bigLab = [UILabel new];
        _bigLab.textAlignment = 1;
        _bigLab.textColor = GCColor_Text1;
        _bigLab.text = @"清晰居中正脸照";
        _bigLab.font = GCFont_Regular(12);
        [self addSubview:_bigLab];
        [_bigLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.right.equalTo(self.bigPicImg);
            make.height.mas_equalTo(16);
            make.top.equalTo(self.bigPicImg.mas_bottom).mas_offset(5);
        }];
    }
    return _bigLab;
}
/** bigIconImg */
-(UIImageView *)bigIconImg{
    if (!_bigIconImg) {
        _bigIconImg = [UIImageView new];
        _bigIconImg.contentMode = UIViewContentModeScaleAspectFill;
        _bigIconImg.image = [GCMineModuleService imageNamed:@"mine_editinfo_true"];
        [self addSubview:_bigIconImg];
        [_bigIconImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.bigPicImg);
            make.top.mas_equalTo(self.bigLab.mas_bottom).mas_offset(5);
            make.width.height.mas_equalTo(22);
        }];
    }
    return _bigIconImg;
}
// 创建三个错误样式的图
-(void)createThreeUI{
    NSArray *labTextArr = @[@"不露正脸",@"模糊不清",@"涉黄引诱"];
    for (int i = 0; i < labTextArr.count; i ++) {
        // 图片
        CGFloat spaceW = (Screen_W - (26 * 2 + 120 + 56 * 3))/3.0;
        UIImageView *img = [[UIImageView alloc] initWithFrame:CGRectMake(120 + 26 + spaceW * (i + 1) + 56 * i, 120 - 56, 56, 56)];
        GCViewRadius(img, 6);
        img.contentMode = UIViewContentModeScaleAspectFill;
        img.image = [GCMineModuleService imageNamed:[NSString stringWithFormat:@"mine_editinfo_%d",i]];
        [self addSubview:img];
        // lab
        UILabel *lab = [[UILabel alloc] initWithFrame:CGRectMake(120 + 26 + spaceW * (i + 1) + 56 * i, 120 + 5, 56, 16)];
        lab.textAlignment = 1;
        lab.text = labTextArr[i];
        lab.textColor = GCColor_Text1;
        lab.font = GCFont_Regular(12);
        [self addSubview:lab];
        // icon
        CGFloat imgTempX = img.frame.origin.x;
        UIImageView *icon = [[UIImageView alloc] initWithFrame:CGRectMake(imgTempX + (56 - 22)/2.0, 120 + 5 + 16 + 5, 22, 22)];
        GCViewRadius(img, 6);
        icon.contentMode = UIViewContentModeScaleAspectFill;
        icon.image = [GCMineModuleService imageNamed:@"mine_editinfo_false"];
        [self addSubview:icon];
    }
}
@end
