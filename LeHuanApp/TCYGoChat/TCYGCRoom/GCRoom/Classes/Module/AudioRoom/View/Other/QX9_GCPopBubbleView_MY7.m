//
//  GCPopBubbleView.m
//  GCRoom
//
//  Created by xqh on 2022/6/22.
//

#import "QX9_GCPopBubbleView_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCPopBubbleView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
    }
    return self;
}

- (void)configSubviews {
    self.titleBtn = [UIButton new];
    [self.titleBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
    [self.titleBtn setContentEdgeInsets:UIEdgeInsetsMake(4, 6, 4, 6)];
    self.titleBtn.titleLabel.font = GCFont_Semibold(11);
    self.titleBtn.backgroundColor = UIColor.whiteColor;
    [self.titleBtn roundCornerRadius:6 borderWidth:0 borderColor:nil];
    [self addSubview:self.titleBtn];
    
    self.arrowImgV = [UIImageView new];
    self.arrowImgV.image = [GCRoomModuleService imageNamed:@"room_paipai_triangleD"];
    [self addSubview:self.arrowImgV];

    
    [self.titleBtn mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.top.right.offset(0);
        make.width.mas_greaterThanOrEqualTo(17);
    }];
    
    [self.arrowImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleBtn.mas_bottom);
        make.left.equalTo(self.titleBtn.mas_left).offset(16);
        make.height.mas_equalTo(5);
        make.width.mas_equalTo(10);
        make.bottom.offset(0);
    }];

    
}

- (void)setTitle:(NSString *)title {
    _title = title;
    [self.titleBtn setTitle:title forState:UIControlStateNormal];
}

@end
