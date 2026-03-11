//
//  QX9_GCCallUserInfoView_MY7.m
//  GCRtc
//
//  Created by Apple on 2023/7/7.
//

#import "QX9_GCCallUserInfoView_MY7.h"
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import <GCPublic/GCPublic.h>

#import <GCPublic/GCUserModel.h>
static CGFloat lbSpaceY = 6;

@interface QX9_GCCallUserInfoView_MY7 ()

/** 对方昵称 */
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *remoteNickNameLb;

/** 对方城市 */
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *remoteCityLb;

/** 对方年龄 */
@property (nonatomic, strong) QX9_GCStrokeLabel_MY7      *remoteAgeLb;

@end

@implementation QX9_GCCallUserInfoView_MY7


- (instancetype)init
{
    self = [super init];
    if(self){
        
        [self configUI];
    }
    return self;
}

- (void)configUI
{
    [self addSubview:self.remoteNickNameLb];
    [self addSubview:self.remoteCityLb];
    [self addSubview:self.remoteAgeLb];
    
    CGFloat spaceY = lbSpaceY;
    CGFloat smallLbH = 14;
    
    
    [self.remoteNickNameLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mas_top);
        make.left.right.equalTo(self);
        make.height.equalTo(@(16));
    }];
    
    [self.remoteCityLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.remoteNickNameLb.mas_bottom).offset(spaceY);
        make.left.right.equalTo(self);
        make.height.equalTo(@(14));
    }];
    
    [self.remoteAgeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.remoteNickNameLb.mas_bottom).offset(spaceY*2+smallLbH);
        make.left.right.equalTo(self);
        make.height.equalTo(@(14));
    }];
    
}


- (void)updateUserInfo:(GCUserModel *)remoteUser
{
    self.remoteNickNameLb.text = remoteUser.nickname ?: @"";
    NSString *age = [NSDate getAgeWithTimeStap:remoteUser.birthDay];
    self.remoteAgeLb.text  = [NSString stringWithFormat:@"%@岁",age];
    self.remoteCityLb.text = remoteUser.loc.city;
    
    if([remoteUser isFemale]){
        // 女性用户
        self.remoteCityLb.hidden = YES;
        [self.remoteAgeLb mas_updateConstraints:^(MASConstraintMaker *make) {
            make.top.equalTo(self.remoteNickNameLb.mas_bottom).offset(lbSpaceY);
        }];
    }else{
        // 男性用户
        
        self.remoteCityLb.hidden = (remoteUser.loc.city.length <=0);
        
        if(self.remoteCityLb.hidden){
            [self.remoteAgeLb mas_updateConstraints:^(MASConstraintMaker *make) {
                make.top.equalTo(self.remoteNickNameLb.mas_bottom).offset(lbSpaceY);
            }];
        }
    }
    
}

#pragma mark - Getter

- (QX9_GCStrokeLabel_MY7 *)remoteNickNameLb
{
    if(!_remoteNickNameLb){
        
        _remoteNickNameLb = [[[QX9_GCStrokeLabel_MY7 new] makeFont:GCFont_Semibold(16)] makeTextColor:UIColor.whiteColor];
        _remoteNickNameLb.strokeWidth = 1;
        _remoteNickNameLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _remoteNickNameLb.shadowOffset = CGSizeMake(1, 1);
        _remoteNickNameLb.textAlignment = NSTextAlignmentCenter;
       
    }
    return _remoteNickNameLb;
}

- (QX9_GCStrokeLabel_MY7 *)remoteCityLb
{
    if(!_remoteCityLb){
        _remoteCityLb = [[[QX9_GCStrokeLabel_MY7 new] makeFont:GCFont_Regular(14)] makeTextColor:UIColor.whiteColor];
        _remoteCityLb.strokeWidth = 1;
        _remoteCityLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _remoteCityLb.shadowOffset = CGSizeMake(1, 1);
        _remoteCityLb.textAlignment = NSTextAlignmentCenter;
    }
    return _remoteCityLb;
}

- (QX9_GCStrokeLabel_MY7 *)remoteAgeLb
{
    if(!_remoteAgeLb){
        _remoteAgeLb = [[[QX9_GCStrokeLabel_MY7 new] makeFont:GCFont_Regular(14)] makeTextColor:UIColor.whiteColor];
        _remoteAgeLb.textAlignment = NSTextAlignmentCenter;
        _remoteAgeLb.strokeWidth = 1;
        _remoteAgeLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _remoteAgeLb.shadowOffset = CGSizeMake(1, 1);
    }
    return _remoteAgeLb;
}

@end
