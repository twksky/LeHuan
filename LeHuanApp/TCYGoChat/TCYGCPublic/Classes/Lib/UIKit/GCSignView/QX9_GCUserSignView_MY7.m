//
//  GCUserSignView.m
//  GCPublic
//
//  Created by xqh on 2022/3/4.
//

#import "QX9_GCUserSignView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCUserSignView_MY7 ()

//性别+年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;
//魅力等级
@property (nonatomic, strong) QX9_GCSignView_MY7 *charmLevelView;

@property (nonatomic, strong) QX9_GCSignView_MY7 *nobleLevelView;

@property (nonatomic, strong) GCUserModel *user;

@end

@implementation QX9_GCUserSignView_MY7


- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubViews];
    }
    return self;
}

- (void)configSubViews {
    [self addSubview:self.sexAgeView];
    [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(0);
        make.top.offset(0);
        make.bottom.offset(0);
    }];
    
    [self addSubview:self.charmLevelView];
    [self.charmLevelView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.sexAgeView.mas_right).offset(2);
        make.top.offset(0);
        make.bottom.offset(0);
        make.right.offset(0).priority(500);
    }];

    [self addSubview:self.nobleLevelView];
    [self.nobleLevelView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.charmLevelView.mas_right).offset(2);
        make.top.offset(0);
        make.bottom.offset(0);
        make.right.offset(0).priority(1000);
    }];
}


- (void)attachData:(GCUserModel *)user {
    if (_user.userId != user.userId ||
        _user.noble.nobleId != user.noble.nobleId ||
        _user.gender != user.gender ||
        _user.birthDay != user.birthDay ||
        _user.wealth.level != user.wealth.level ||
        _user.charm.level != user.charm.level) {
        _user = user;
        
        GCSignViewType ageType = user.gender == GCGenderTypeMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
        NSString *age = [NSDate getAgeWithTimeStap:user.birthDay];
        [self.sexAgeView setDataWithType:ageType level:age iconUrl:@""];
        
        GCSignViewType charmType = user.gender == GCGenderTypeMale ? GCSignViewTypeRich : GCSignViewTypeFavorite;
        NSString *level = [NSString stringWithFormat:@"%d",user.gender == GCGenderTypeMale ? user.wealth.level : user.charm.level];
        [self.charmLevelView setDataWithType:charmType level:level iconUrl:@""];
        
        
        if (user.noble.nobleId > 0) {
            [self.nobleLevelView setDataWithType:GCSignViewTypeNoble level:user.noble.name iconUrl:user.noble.icon];
            [self.nobleLevelView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.charmLevelView.mas_right).offset(2);
                make.top.offset(0);
                make.bottom.offset(0);
                make.right.offset(0).priority(1000);
            }];
        } else {
            [self.nobleLevelView mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.charmLevelView.mas_right).offset(2);
                make.width.mas_equalTo(0);
                make.top.offset(0);
                make.bottom.offset(0);
                make.right.offset(0).priority(1000);
            }];
        }
    }
}


#pragma mark - lazy

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
        _sexAgeView.userInteractionEnabled = YES;
    }
    return _sexAgeView;
}
- (QX9_GCSignView_MY7 *)charmLevelView {
    if (!_charmLevelView) {
        _charmLevelView = [[QX9_GCSignView_MY7 alloc] init];
        _charmLevelView.userInteractionEnabled = YES;

    }
    return _charmLevelView;
}

- (QX9_GCSignView_MY7 *)nobleLevelView {
    if (!_nobleLevelView) {
        _nobleLevelView = [[QX9_GCSignView_MY7 alloc] init];
        _charmLevelView.userInteractionEnabled = YES;

    }
    return _nobleLevelView;
}

@end
