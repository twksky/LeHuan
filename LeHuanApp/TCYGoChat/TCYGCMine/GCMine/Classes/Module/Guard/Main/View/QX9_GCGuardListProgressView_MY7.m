//
//  GCGuardListProgressView.m
//  AFBrowser
//
//  Created by pst on 2022/3/1.
//

#import "QX9_GCGuardListProgressView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCGuardListProgressView_MY7()
/* bgView */
@property(nonatomic,strong)UIView *bgView;
/* 进度img */
@property(nonatomic,strong)UIImageView *proImg;
/* 亲密度 */
@property(nonatomic,strong)UILabel *intimacyLab;
@end


@implementation QX9_GCGuardListProgressView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
/*
 * 更新data
 * fullWidth:总长度
 * guardianModel:守护信息
 */
-(void)updateWithFullWith:(CGFloat)fullWidth guardianModel:(GCGuardianModel *)guardianModel{
    // 进度条
    CGFloat width;
    // 正在守护我的
    if (guardianModel.inGuard == YES) {
        width = fullWidth * (guardianModel.intimacy * 1.0/guardianModel.level.nextLevelExp);
        self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%lld/%lld",guardianModel.intimacy/100,guardianModel.level.nextLevelExp/100];
        // 终身守护
        if (guardianModel.level.level == 11) {
            width = fullWidth;
            self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%lld/%lld",guardianModel.intimacy/100,guardianModel.intimacy/100];
        }
    }
    else{
        // 曾经守护过我的
        if (guardianModel.hasGuard == YES) {
            width = fullWidth * (guardianModel.intimacy * 1.0/guardianModel.threshold);
            self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%lld/%lld",guardianModel.intimacy/100,guardianModel.threshold/100];
        }
        // 未守护过我的
        else{
            width = fullWidth * (guardianModel.intimacy * 1.0/guardianModel.threshold);
            self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%lld/%lld",guardianModel.intimacy/100,guardianModel.threshold/100];
        }
    }
    [self.proImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.top.height.equalTo(self.bgView);
        make.width.mas_equalTo(width);
    }];
    self.proImg.image = [UIImage mwui_imageWithGradientColors:[NSArray arrayWithObjects: GCColorFromStringA(@"#FFDEE9",1),GCColorFromStringA(@"FF70D3", 1), nil] type:MWUIImageGradientTypeHorizontal locations:@[@0,@1.0] size:CGSizeMake(width, 12) cornerRadiusArray:@[@6,@6,@6,@6]];
    // 亲密度
    [self.intimacyLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.bgView);
    }];
}
#pragma mark - UI

-(void)configSubview{
    [self bgView];
    [self proImg];
    [self intimacyLab];
}
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = GCColorFromString(@"D4C7E0");
        GCViewRadius(_bgView, 6);
        [self addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _bgView;
}
-(UILabel *)intimacyLab{
    if (!_intimacyLab) {
        _intimacyLab = [UILabel new];
        _intimacyLab.textColor = UIColor.whiteColor;
        _intimacyLab.font = GCFont_Regular(9);
        _intimacyLab.textAlignment = 1;
        [self.bgView addSubview:_intimacyLab];
    }
    return _intimacyLab;
}
-(UIImageView *)proImg{
    if (!_proImg) {
        _proImg = [UIImageView new];
        _proImg.contentMode = UIViewContentModeScaleToFill;
        _proImg.userInteractionEnabled = NO;
        [self.bgView addSubview:_proImg];
    }
    return _proImg;
}
@end
