//
//  GCGuardListGuardInfoView.m
//  AFBrowser
//
//  Created by pst on 2022/3/1.
//

#import "QX9_GCGuardListGuardInfoView_MY7.h"
#import "QX9_GCGuardListProgressView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCGuardListGuardInfoView_MY7()
/* 已守护 */
@property(nonatomic,strong)UILabel *guardLab;
/* 守护天 */
@property(nonatomic,strong)UILabel *dayLab;
/* 天 */
@property(nonatomic,strong)UILabel *dayKeyLab;
/* 进度条 */
@property(nonatomic,strong)QX9_GCGuardListProgressView_MY7 *proView;
/* 亲密度等级 */
@property(nonatomic,strong)UIButton *levelBtn;
@end


@implementation QX9_GCGuardListGuardInfoView_MY7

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
    // 天数
    self.dayLab.text = [NSString stringWithFormat:@"%d",guardianModel.days];
    // 亲密度
    [self.proView updateWithFullWith:148 guardianModel:guardianModel];
    // 亲密度等级，小于30度，为0级，不显示
    if (guardianModel.level.level < 1) {
        self.levelBtn.hidden = YES;
    }
    else{
        self.levelBtn.hidden = NO;
        [self.levelBtn setTitle:[NSString stringWithFormat:@"Lv%d %@",guardianModel.level.level,guardianModel.level.name] forState:0];
    }
    
}
#pragma mark - UI

-(void)configSubview{
    [self guardLab];
    [self dayLab];
    [self dayKeyLab];
    [self proView];
    [self levelBtn];
}

#pragma mark - lazy
-(UILabel *)guardLab{
    if (!_guardLab) {
        _guardLab = [UILabel new];
        _guardLab.textColor = GCColor_Text1;
        _guardLab.font = GCFont_Semibold(12);
        _guardLab.text = @"已守护：";
        [self addSubview:_guardLab];
        [_guardLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.mas_left);
            make.top.mas_equalTo(8);
            make.height.mas_equalTo(22);
        }];
    }
    return _guardLab;
}
-(UILabel *)dayLab{
    if (!_dayLab) {
        _dayLab = [UILabel new];
        _dayLab.textColor = GCColor_Text1;
        _dayLab.font = GCFont_GilroyBold(30);
        [self addSubview:_dayLab];
        [_dayLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.guardLab.mas_right).mas_offset(2);
            make.top.equalTo(self);
            make.height.mas_equalTo(30);
        }];
    }
    return _dayLab;
}
-(UILabel *)dayKeyLab{
    if (!_dayKeyLab) {
        _dayKeyLab = [UILabel new];
        _dayKeyLab.textColor = GCColor_Text1;
        _dayKeyLab.font = GCFont_Semibold(12);
        _dayKeyLab.text = @"天";
        [self addSubview:_dayKeyLab];
        [_dayKeyLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.dayLab.mas_right).mas_offset(2);
            make.top.equalTo(self.guardLab.mas_top);
            make.height.mas_equalTo(22);
        }];
    }
    return _dayKeyLab;
}

- (QX9_GCGuardListProgressView_MY7 *)proView {
    if (!_proView) {
        _proView = [[QX9_GCGuardListProgressView_MY7 alloc] init];
        [self addSubview:_proView];
        [_proView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self);
            make.height.mas_equalTo(12);
            make.width.mas_equalTo(148);
            make.top.equalTo(self.guardLab.mas_bottom).mas_offset(9);
        }];
    }
    return _proView;
}
-(UIButton *)levelBtn{
    if (!_levelBtn) {
        _levelBtn = [UIButton new];
        [_levelBtn setTitleColor:GCColor_Main forState:UIControlStateNormal];
        [_levelBtn setBackgroundColor:GCColorFromString(@"FFF4F8")];
        _levelBtn.titleLabel.font = GCFont_Regular(9);
        GCViewRadius(_levelBtn, 5);
        _levelBtn.userInteractionEnabled = NO;
        _levelBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 5, 0, 5);
        [self addSubview:_levelBtn];
        [_levelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self);
            make.height.mas_equalTo(12);
            make.top.equalTo(self.proView.mas_bottom).mas_offset(9);
        }];
    }
    return _levelBtn;
}
@end
