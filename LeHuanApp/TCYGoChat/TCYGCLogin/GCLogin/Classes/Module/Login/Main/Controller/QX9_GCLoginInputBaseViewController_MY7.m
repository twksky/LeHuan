//
//  QX9_GCLoginInputBaseViewController_MY7.m
//  GCLogin
//
//  Created by pst on 2022/1/13.
//

#import "QX9_GCLoginInputBaseViewController_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCLoginInputBaseViewController_MY7 ()

@end

@implementation QX9_GCLoginInputBaseViewController_MY7

- (void)viewDidLoad {
    [super viewDidLoad];
    [self configView];
}

#pragma mark -- UI

-(void)configView{
    [self mainLab];
    [self subLab];
}


#pragma mark -- lazy

/** 主标题 */
-(UILabel *)mainLab{
    if (!_mainLab) {
        _mainLab = [UILabel new];
        _mainLab.textColor = GCColor_Text1;
        _mainLab.font = GCFont_Semibold(24);
        [self.view addSubview:_mainLab];
        [_mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.top.mas_equalTo(42+NaviBar_H);
            make.height.mas_equalTo(42);
        }];
    }
    return _mainLab;
}
/** 副标题 */
-(UILabel *)subLab{
    if (!_subLab) {
        _subLab = [UILabel new];
        _subLab.textColor = GCColor_Text4;
        _subLab.font = GCFont_Regular(14);
        [self.view addSubview:_subLab];
        [_subLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(32);
            make.right.mas_equalTo(-32);
            make.top.equalTo(self.mainLab.mas_bottom).mas_offset(4);
            make.height.mas_equalTo(20);
        }];
    }
    return _subLab;
}

@end
