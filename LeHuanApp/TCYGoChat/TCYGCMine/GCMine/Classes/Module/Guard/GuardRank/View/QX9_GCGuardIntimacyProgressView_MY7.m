//
//  GCGuardIntimacyProgressView.m
//  GCMine
//
//  Created by pst on 2022/2/28.
//

#import "QX9_GCGuardIntimacyProgressView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCGuardIntimacyProgressView_MY7()


/* bgView */
@property(nonatomic,strong)UIView *bgView;
/* 进度img */
@property(nonatomic,strong)UIImageView *proImg;
/* 亲密度 */
@property(nonatomic,strong)UILabel *intimacyLab;

@end

@implementation QX9_GCGuardIntimacyProgressView_MY7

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
 * targetUserId:目标用户信息
 * guardianModel:守护信息
 */
-(void)updateWithTargetUserId:(int64_t)targetUserId guardianModel:(GCGuardianModel *)guardianModel{
    
    // 进度条
    CGFloat width = 149 * (guardianModel.intimacy * 1.0/guardianModel.level.nextLevelExp);
    self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%lld/%lld",guardianModel.intimacy/100,guardianModel.level.nextLevelExp/100];
    // 终身守护
    if (guardianModel.level.level == 11) {
        width = 149;
        self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%lld/%lld",guardianModel.intimacy/100,guardianModel.intimacy/100];
    }
    [self.bgView addSubview:self.proImg];
    [self.proImg mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.left.top.height.equalTo(self.bgView);
        make.width.mas_equalTo(width);
    }];
    self.proImg.image = [UIImage mwui_imageWithGradientColors:[NSArray arrayWithObjects: GCColorFromStringA(@"#FFDEE9",1),GCColorFromStringA(@"FF70D3", 1), nil] type:MWUIImageGradientTypeHorizontal locations:@[@0,@1.0] size:CGSizeMake(width, 12) cornerRadiusArray:@[@6,@6,@6,@6]];
    // 亲密度
    [self.bgView addSubview:self.intimacyLab];
    [self.intimacyLab mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.edges.equalTo(self.bgView);
    }];
    
}

#pragma mark - UI

-(void)configSubview{
    [self bgView];
}
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.backgroundColor = [UIColor whiteColor];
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
        _intimacyLab.textColor = GCColorFromStringA(@"2F2F31", 0.75);
        _intimacyLab.font = GCFont_Regular(9);
        _intimacyLab.textAlignment = 1;
    }
    return _intimacyLab;
}
-(UIImageView *)proImg{
    if (!_proImg) {
        _proImg = [UIImageView new];
        _proImg.contentMode = UIViewContentModeScaleToFill;
        _proImg.userInteractionEnabled = NO;
    }
    return _proImg;
}
@end
