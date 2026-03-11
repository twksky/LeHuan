//
//  GCHomeListItemGreetView.m
//  AFBrowser
//
//  Created by pst on 2022/2/15.
//

#import "QX9_GCHomeListItemGreetView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCDataSource.h>

@interface QX9_GCHomeListItemGreetView_MY7 ()
/* btn */
@property(nonatomic,strong)UIButton *greetBtn;

@end

@implementation QX9_GCHomeListItemGreetView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- data
-(void)setModel:(GCHomeListItemModel *)model{
    if (model.user.liked) {
        [self.greetBtn setTitle:@"私信" forState:UIControlStateNormal];
        [self.greetBtn setBackgroundColor:GCColorFromString(@"2C7AEF")];
    }
    else{
        [self.greetBtn setTitle:@"搭讪" forState:UIControlStateNormal];
        [self.greetBtn setBackgroundColor:GCColor_Main];
    }
}

#pragma mark -- UI

-(void)configSubviews{
    [self greetBtn];
}

-(UIButton *)greetBtn{
    if (!_greetBtn) {
        _greetBtn = [UIButton new];
        [_greetBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _greetBtn.userInteractionEnabled = NO;
        [_greetBtn setBackgroundColor:GCColor_Main];
        _greetBtn.titleLabel.font = GCFont_Medium(12);
        GCViewRadius(_greetBtn, 13);
        [self addSubview:_greetBtn];
        [_greetBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self);
        }];
    }
    return _greetBtn;
}
@end
