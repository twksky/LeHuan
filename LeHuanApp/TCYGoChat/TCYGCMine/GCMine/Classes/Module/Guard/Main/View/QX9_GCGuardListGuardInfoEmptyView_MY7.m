//
//  GCGuardListGuardInfoEmptyView.m
//  AFBrowser
//
//  Created by pst on 2022/3/1.
//

#import "QX9_GCGuardListGuardInfoEmptyView_MY7.h"


@interface QX9_GCGuardListGuardInfoEmptyView_MY7()
/* titLab */
@property(nonatomic,strong)UILabel *titLab;
/* desLab */
@property(nonatomic,strong)UILabel *desLab;

@end
@implementation QX9_GCGuardListGuardInfoEmptyView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubview];
    }
    return self;
}
#pragma mark - data
-(void)setType:(GCGuardianType)type{
    _type = type;
    // 我守护
    if (type == GCGuardianTypeMyGuardian) {
        self.titLab.text = @"还没有守护的人哦";
        self.desLab.text = @"和人聊天，送礼物成为Ta的守护天使";
    }
    // 守护我
    else{
        self.titLab.text = @"暂时没人守护";
        self.desLab.text = @"和人聊天，送礼物成为Ta的守护天使";
    }
}
#pragma mark - UI

-(void)configSubview{
    [self titLab];
    [self desLab];
}
#pragma mark - lazy
-(UILabel *)titLab{
    if (!_titLab) {
        _titLab = [UILabel new];
        _titLab.textColor = GCColor_Text1;
        _titLab.font = GCFont_Semibold(18);
        [self addSubview:_titLab];
        [_titLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.right.equalTo(self);
            make.height.mas_equalTo(30);
        }];
    }
    return _titLab;
}
-(UILabel *)desLab{
    if (!_desLab) {
        _desLab = [UILabel new];
        _desLab.textColor = GCColor_Text3;
        _desLab.font = GCFont_Regular(12);
        [self addSubview:_desLab];
        [_desLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.bottom.right.equalTo(self);
            make.height.mas_equalTo(22);
        }];
    }
    return _desLab;
}
@end
