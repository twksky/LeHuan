//
//  GCGuardAngelView.m
//  GCMine
//
//  Created by pst on 2022/2/28.
//

#import "QX9_GCGuardAngelView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCGuardAngelView_MY7()
/* 背景渐变色图片 */
@property(nonatomic,strong)UIImageView *bgImg;
/* 守护天使 */
@property(nonatomic,strong)UILabel *guardLab;
/* 等级 */
@property(nonatomic,strong)UILabel *levelLab;
@end

@implementation QX9_GCGuardAngelView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
-(void)setGuardianModel:(GCGuardianModel *)guardianModel{
    _guardianModel = guardianModel;
    if (guardianModel) {
        if (guardianModel.level.level < 1) {
            self.levelLab.hidden = YES;
        }
        else{
            self.levelLab.hidden = NO;
            self.levelLab.text = [NSString stringWithFormat:@"Lv%d %@",guardianModel.level.level,guardianModel.level.name];
        }
    }
    else{
        self.levelLab.hidden = NO;
        self.levelLab.text = @"等待守护";
    }
    
}

#pragma mark - UI

-(void)configSubview{
    [self bgImg];
    [self guardLab];
    [self levelLab];
}
#pragma mark - lazy
// 背景渐变色
- (UIImageView *)bgImg {
   if (!_bgImg) {
       _bgImg = [[UIImageView alloc] init];
       _bgImg.image = [UIImage mwui_imageWithGradientColors:[NSArray arrayWithObjects: GCColorFromStringA(@"#F53A72",1),GCColorFromStringA(@"#F53A50", 1),GCColorFromStringA(@"#FFCBBA", 1), nil] type:MWUIImageGradientTypeVertical locations:@[@0.2,@0.5,@1.0] size:CGSizeMake(68, 24) cornerRadiusArray:@[@13,@13,@13,@13]];
       _bgImg.contentMode = UIViewContentModeScaleToFill;
       _bgImg.userInteractionEnabled = NO;
       [self addSubview:_bgImg];
       [_bgImg mas_makeConstraints:^(MASConstraintMaker *make) {
           make.edges.equalTo(self);
       }];
   }
   return _bgImg;
}
-(UILabel *)guardLab{
    if (!_guardLab) {
        _guardLab = [UILabel new];
        _guardLab.textColor = UIColor.whiteColor;
        _guardLab.text = @"守护天使";
        _guardLab.textAlignment = 1;
        _guardLab.font = GCFont_Semibold(12);
        [self.bgImg addSubview:_guardLab];
        [_guardLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(2);
            make.height.mas_equalTo(12);
            make.left.mas_equalTo(5);
            make.right.mas_equalTo(-5);
        }];
    }
    return _guardLab;
}
-(UILabel *)levelLab{
    if (!_levelLab) {
        _levelLab = [UILabel new];
        _levelLab.textColor = UIColor.whiteColor;
        _levelLab.font = GCFont_Regular(7);
        _levelLab.textAlignment = 1;
        [self.bgImg addSubview:_levelLab];
        [_levelLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(-2);
            make.height.mas_equalTo(8);
            make.left.mas_equalTo(5);
            make.right.mas_equalTo(-5);
        }];
    }
    return _levelLab;
}
@end
