//
//  GCHotChatEnergyRegularView.m
//  GCIM
//
//  Created by pst on 2022/4/13.
//

#import "QX9_GCHotChatEnergyRegularView_MY7.h"
#import <GCPublic/GCPublic.h>
@interface QX9_GCHotChatEnergyRegularView_MY7()
/* 背景图 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 标题 */
@property(nonatomic,strong)UILabel *titLab;
/** scrollview */
@property (nonatomic, strong) UIScrollView *scView;
/** 活动规则图片 */
@property (nonatomic, strong) UIImageView *regularImg;
/* 关闭按钮 */
@property(nonatomic,strong)UIButton *closeBtn;

/* 图片的宽 */
@property(nonatomic,assign)CGFloat imgW;

@end
@implementation QX9_GCHotChatEnergyRegularView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}

#pragma mark - data
-(void)setImageUrl:(NSString *)imageUrl{
    _imageUrl = imageUrl;
    
    WeakSelf(self);
    [self.regularImg sd_setImageWithURL:[NSURL URLWithString:imageUrl] completed:^(UIImage * _Nullable image, NSError * _Nullable error, SDImageCacheType cacheType, NSURL * _Nullable imageURL) {
        StrongSelf(self);
//        self.regularImg.image = [GCIMModuleService imageNamed:@"im_regular_temp"];
//        [self.scView layoutIfNeeded];
        self.scView.contentSize = CGSizeMake(0, [self imgContentHeightWithImg:image]);
        [self.regularImg mas_updateConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo([self imgContentHeightWithImg:image]);
        }];
        GCLog(@"%@",self.scView);
        GCLog(@"%f",[self imgContentHeightWithImg:image]);
    }];
}

#pragma mark - UI

-(void)configSubview{
    // 背景图 315 * 368
    self.imgW = Screen_W - 30 * 2 - 26 * 2;
    CGFloat width = Screen_W - 30 * 2 ;
    [self addSubview:self.bgImg];
    [self.bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.mas_equalTo(width);
        make.height.mas_equalTo(width * (368.0/315.0));
        make.centerX.offset(0);
        make.top.offset(0);
    }];
    // 关闭按钮
    [self addSubview:self.closeBtn];
    [self.closeBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.width.height.mas_equalTo(36);
        make.top.equalTo(self.bgImg.mas_bottom).mas_offset(9);
        make.centerX.offset(0);
    }];
    // 标题
    [self.bgImg addSubview:self.titLab];
    [self.titLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(26);
        make.top.mas_equalTo(14);
        make.height.mas_equalTo(30);
        make.right.mas_equalTo(-26);
    }];
    // 滚动图
    [self.bgImg addSubview:self.scView];
    [self.scView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(26);
        make.right.mas_equalTo(-26);
        make.top.mas_equalTo(52);
        make.bottom.mas_equalTo(-20);
    }];
    // 活动规则长图
    [self.scView addSubview:self.regularImg];
    [self.regularImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.left.equalTo(self.scView);
        make.width.mas_equalTo(self.imgW);
        make.height.mas_equalTo(0);
    }];
}

#pragma mark - lazy
-(UIImageView *)bgImg{
    if (!_bgImg) {
        _bgImg = [[UIImageView alloc] init];
        _bgImg.userInteractionEnabled = YES;
        _bgImg.contentMode = UIViewContentModeScaleAspectFill;
        _bgImg.image = [GCIMModuleService imageNamed:@"hotchat_energy_list_bg"];
    }
    return _bgImg;
}
-(UIButton *)closeBtn{
    if (!_closeBtn) {
        _closeBtn = [UIButton new];
        [_closeBtn setImage:[GCIMModuleService imageNamed:@"hotchat_energy_close"] forState:0];
        [_closeBtn addTarget:self action:@selector(closeClicked:) forControlEvents:UIControlEventTouchUpInside];
    }
    return _closeBtn;
}
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = UIColor.whiteColor;
        _titLab.font = GCFont_Semibold(20);
        _titLab.text = @"活动规则";
    }
    return _titLab;
}
-(UIScrollView *)scView{
    if (!_scView) {
        _scView = [UIScrollView new];
        _scView.contentInset = UIEdgeInsetsZero;
        _scView.scrollEnabled = YES;
    }
    return _scView;
}
-(UIImageView *)regularImg{
    if (!_regularImg) {
        _regularImg = [UIImageView new];
        _regularImg.contentMode = UIViewContentModeScaleAspectFit;
    }
    return _regularImg;
}
#pragma mark - event

// 关闭
-(void)closeClicked:(UIButton *)button{
    !self.closeActionHandler ?: self.closeActionHandler();
}

// 图片高度
-(CGFloat)imgContentHeightWithImg:(UIImage *)img{
    //获取图片高度
    if (!img) {
        return 0;
    }
    CGFloat imgHeight = img.size.height * 1.0;
    CGFloat imgWidth = img.size.width * 1.0;
    CGFloat imgH = imgHeight / imgWidth * self.imgW;
    return imgH;
}
@end
