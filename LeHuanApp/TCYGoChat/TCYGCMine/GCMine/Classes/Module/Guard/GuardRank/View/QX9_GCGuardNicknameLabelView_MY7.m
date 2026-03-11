//
//  GCGuardNicknameLabelView.m
//  GCMine
//
//  Created by pst on 2022/2/28.
//

#import "QX9_GCGuardNicknameLabelView_MY7.h"
#import <GCPublic/QX9_GCSignView_MY7.h>

@interface QX9_GCGuardNicknameLabelView_MY7()
/* 背景 */
@property(nonatomic,strong)UIView *bgView;
/* 昵称  */
@property(nonatomic,strong)UILabel *nicknameLab;
/* 性别 */
@property(nonatomic,strong)QX9_GCSignView_MY7 *sexAgeView;
/* 贵族 */
@property(nonatomic,strong)QX9_GCSignView_MY7 *nobleView;
@end

@implementation QX9_GCGuardNicknameLabelView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
- (void)setUserModel:(GCUserModel *)userModel{
    _userModel = userModel;
    // 昵称贵族红名
    if ([userModel getRedNameRights]) {
        self.nicknameLab.textColor = GCColor_Main;
    }
    else{
        self.nicknameLab.textColor = GCColor_Text1;
    }
    self.nicknameLab.text = userModel.disPlayName;
    if (userModel.disPlayName.length > 6) {
        NSString *nickname = [userModel.disPlayName substringToIndex:6];
        self.nicknameLab.text = [NSString stringWithFormat:@"%@...",nickname];
    }
    // 性别年龄
    GCSignViewType ageType = userModel.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    NSString *age = [NSDate getAgeWithTimeStap:userModel.birthDay];
    [self.sexAgeView setDataWithType:ageType level:age iconUrl:@""];
    // 贵族
    if (userModel.noble) {
        
        [self.sexAgeView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_right).mas_offset(2);
            make.centerY.equalTo(self.bgView.mas_centerY);
        }];
        
        [self.bgView addSubview:self.nobleView];
        [self.nobleView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexAgeView.mas_right).mas_offset(2);
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.right.equalTo(self.bgView.mas_right);
        }];
        [self.nobleView setDataWithType:GCSignViewTypeNoble level:userModel.noble.name iconUrl:userModel.noble.icon.length ? userModel.noble.icon : @""];
    }
    else{
        [self.sexAgeView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nicknameLab.mas_right).mas_offset(2);
            make.centerY.equalTo(self.bgView.mas_centerY);
            make.right.equalTo(self.bgView.mas_right);
        }];
        [self.bgView addSubview:self.nobleView];
        [self.nobleView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(0);
            make.centerY.equalTo(self.bgView.mas_centerY);
        }];
    }
    
}
#pragma mark - UI

-(void)configSubview{
    [self bgView];
    [self nicknameLab];
    [self sexAgeView];
    [self nobleView];
}
-(UIView *)bgView{
    if (!_bgView) {
        _bgView = [UIView new];
        _bgView.userInteractionEnabled = YES;
        UITapGestureRecognizer *singleTap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(didTapToUserDertail)];
        [_bgView addGestureRecognizer:singleTap];
        [self addSubview:_bgView];
        [_bgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerX.equalTo(self.mas_centerX);
            make.top.equalTo(self.mas_top);
            make.bottom.equalTo(self.mas_bottom);
        }];
    }
    return _bgView;
}
-(UILabel *)nicknameLab{
    if (!_nicknameLab) {
        _nicknameLab = [UILabel new];
        _nicknameLab.userInteractionEnabled = NO;
        _nicknameLab.textColor = GCColor_Text1;
        _nicknameLab.font = GCFont_Regular(16);
        [self.bgView addSubview:_nicknameLab];
        [_nicknameLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.bottom.equalTo(self.bgView);
        }];
    }
    return _nicknameLab;
}
- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
        _sexAgeView.userInteractionEnabled = NO;
        [self.bgView addSubview:_sexAgeView];
    }
    return _sexAgeView;
}
- (QX9_GCSignView_MY7 *)nobleView {
    if (!_nobleView) {
        _nobleView.userInteractionEnabled = NO;
        _nobleView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _nobleView;
}
#pragma mark - action
// 点击用户详情
-(void)didTapToUserDertail{
    !self.didUserDetailActionHandler ?: self.didUserDetailActionHandler(self.userModel.userId);
}
@end
