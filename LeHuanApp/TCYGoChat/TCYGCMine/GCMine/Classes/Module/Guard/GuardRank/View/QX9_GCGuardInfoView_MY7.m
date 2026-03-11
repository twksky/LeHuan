//
//  GCGuardInfoView.m
//  GCMine
//
//  Created by pst on 2022/2/28.
//

#import "QX9_GCGuardInfoView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>
#import "QX9_GCGuardIntimacyProgressView_MY7.h"

@interface QX9_GCGuardInfoView_MY7()
/* 亲密度进度条 */
@property(nonatomic,strong)QX9_GCGuardIntimacyProgressView_MY7 *proView;
/* 守护天数 */
@property(nonatomic,strong)UILabel *dayLab;
/* 亲密度 */
@property(nonatomic,strong)UILabel *intimacyLab;
/* 还没有守护的人 */
@property(nonatomic,strong)UILabel *emptyLab;
/* 切换守护按钮 */
@property(nonatomic,strong)UIButton *guardBtn;
@end

@implementation QX9_GCGuardInfoView_MY7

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
 * targetUser:目标用户信息
 * guardianModel:守护信息
 */
-(void)updateWithTargetUser:(GCUserModel *)targetUser guardianModel:(GCGuardianModel *)guardianModel{
    int64_t targetUserId = targetUser.userId;
    // 没有守护的人
    if (!guardianModel) {
        // 还没有守护的人
        self.emptyLab.hidden = NO;
        self.proView.hidden = YES;
        self.dayLab.hidden = YES;
        self.intimacyLab.hidden = YES;
        [self.emptyLab mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.right.top.equalTo(self);
            make.height.mas_equalTo(22);
        }];
        // 按钮
        [self.guardBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(92);
            make.height.mas_equalTo(30);
            make.top.mas_equalTo(self.emptyLab.mas_bottom).mas_offset(12);
            make.centerX.mas_equalTo(self.mas_centerX);
        }];
        NSString *sex = targetUser.gender == GCGenderTypeMale ? @"他" : @"她";
        [self.guardBtn setTitle:[NSString stringWithFormat:@"我来守护%@",sex] forState:0];
    }
    else{
        self.emptyLab.hidden = YES;
        // 守护者是我 || 目标用户是我
        if (guardianModel.user.userId == MWCache.user.userId || targetUser.userId == MWCache.user.userId) {
            // 展示守护天数、亲密度、进度条 按钮
            self.proView.hidden = NO;
            self.dayLab.hidden = NO;
            self.intimacyLab.hidden = YES;
            // 进度条
            [self.proView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self);
                make.width.mas_equalTo(149);
                make.height.mas_equalTo(12);
                make.centerX.equalTo(self.mas_centerX);
            }];
            [self.proView updateWithTargetUserId:targetUserId guardianModel:guardianModel];
            
            // 守护天数
            [self.dayLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(self.proView.mas_bottom).mas_offset(6);
                make.height.mas_equalTo(16);
                make.centerX.equalTo(self.mas_centerX);
            }];
            self.dayLab.text = [NSString stringWithFormat:@"已守护：%d天",guardianModel.days];
        }
        else{
            // 展示守护天数、亲密度值
            self.proView.hidden = YES;
            self.dayLab.hidden = NO;
            self.intimacyLab.hidden = NO;
            // 守护天数
            [self.dayLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.mas_top);
                make.height.mas_equalTo(16);
                make.right.mas_equalTo(self.mas_centerX).mas_offset(-8);
            }];
            self.dayLab.text = [NSString stringWithFormat:@"已守护：%d天",guardianModel.days];
            // 亲密度
            [self.intimacyLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.mas_top);
                make.height.mas_equalTo(16);
                make.left.mas_equalTo(self.mas_centerX).mas_offset(8);
            }];
            self.intimacyLab.text = [NSString stringWithFormat:@"亲密度：%.f",floorf(guardianModel.intimacy/100.0)];
            
        }
        // 按钮
        // 守护者是我
        if (guardianModel.user.userId == MWCache.user.userId) {
            // 按钮
            [self.guardBtn setTitle:@"提升亲密度" forState:0];
        }
        // 守护者不是我 && 目标用户是我
        else if (targetUserId == MWCache.user.userId && guardianModel.user.userId != MWCache.user.userId){
            NSString *sex = targetUser.gender == GCGenderTypeMale ? @"他" : @"她";
            [self.guardBtn setTitle:[NSString stringWithFormat:@"换我来守护%@",sex] forState:0];
        }
        // 守护者不是我 && 目标用户也不是我
        else if (targetUserId != MWCache.user.userId && guardianModel.user.userId != MWCache.user.userId){
            NSString *sex = targetUser.gender == GCGenderTypeMale ? @"他" : @"她";
            [self.guardBtn setTitle:[NSString stringWithFormat:@"换我来守护%@",sex] forState:0];
        }
        
        // 按钮
        [self.guardBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.mas_equalTo(106);
            make.height.mas_equalTo(30);
            make.top.mas_equalTo(self.dayLab.mas_bottom).mas_offset(12);
            make.centerX.mas_equalTo(self.mas_centerX);
        }];
    }
    
}
#pragma mark - UI

-(void)configSubview{
    
}
#pragma mark - lazy

// 进度条
- (QX9_GCGuardIntimacyProgressView_MY7 *)proView{
    if (!_proView) {
        _proView = [QX9_GCGuardIntimacyProgressView_MY7 new];
        [self addSubview:_proView];
    }
    return _proView;
}
// 守护按钮
-(UIButton *)guardBtn{
    if (!_guardBtn) {
        _guardBtn = [UIButton new];
        [_guardBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_guardBtn setBackgroundColor:GCColor_Main];
        _guardBtn.titleLabel.font = GCFont_Regular(14);
        GCViewRadius(_guardBtn, 8);
        [_guardBtn addTarget:self action:@selector(guardClicked:) forControlEvents:UIControlEventTouchUpInside];
        [self addSubview:_guardBtn];
    }
    return _guardBtn;
}
// 还没有守护的人
-(UILabel *)emptyLab{
    if (!_emptyLab) {
        _emptyLab = [UILabel new];
        _emptyLab.textColor = GCColor_Text1;
        _emptyLab.font = GCFont_Regular(16);
        _emptyLab.textAlignment = 1;
        _emptyLab.text = @"还没有守护的人";
        [self addSubview:_emptyLab];
    }
    return _emptyLab;
}
-(UILabel *)dayLab{
    if (!_dayLab) {
        _dayLab = [UILabel new];
        _dayLab.textColor = GCColor_Text4;
        _dayLab.font = GCFont_Regular(12);
        [self addSubview:_dayLab];
    }
    return _dayLab;
}
-(UILabel *)intimacyLab{
    if (!_intimacyLab) {
        _intimacyLab = [UILabel new];
        _intimacyLab.textColor = GCColor_Text4;
        _intimacyLab.font = GCFont_Regular(12);
        [self addSubview:_intimacyLab];
    }
    return _intimacyLab;
}

#pragma mark - action
// 切换守护
-(void)guardClicked:(UIButton *)button{
    !self.didGuardBtnActionHandler ?: self.didGuardBtnActionHandler();
}

@end
