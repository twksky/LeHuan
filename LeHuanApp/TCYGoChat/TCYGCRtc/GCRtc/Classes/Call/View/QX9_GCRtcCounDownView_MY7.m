//
//  QX9_GCRtcCounDownView_MY7.m
//  GCPublic
//
//  Created by Apple on 2023/7/8.
//

#import "QX9_GCRtcCounDownView_MY7.h"
#import <GCPublic/QX9_GCStrokeLabel_MY7.h>
#import <GCPublic/GCPublic.h>

@interface QX9_GCRtcCounDownView_MY7 ()

@property (nonatomic,strong)QX9_GCStrokeLabel_MY7 *titleLabel;

@property (nonatomic,strong)QX9_GCStrokeLabel_MY7 *timeLb;


@end

@implementation QX9_GCRtcCounDownView_MY7

- (instancetype)init
{
    self = [super init];
    if(self){
        
        [self initUI];
    }
    return self;
}


- (void)initUI
{
    [self addSubview:self.titleLabel];
    [self addSubview:self.timeLb];
    
    [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {

        make.top.equalTo(self.mas_top);
        make.left.equalTo(self.mas_left);
        make.height.equalTo(@(20));
        
    }];
    
    [self.timeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.titleLabel.mas_bottom).offset(5);
        make.left.equalTo(self.mas_left);
        make.height.equalTo(@(20));
    }];
}

#pragma mark -getter

- (QX9_GCStrokeLabel_MY7 *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[QX9_GCStrokeLabel_MY7.new makeFont:GCFont_Regular(18)] makeTextColor:UIColor.whiteColor];
        _titleLabel.strokeWidth = 1;
        _titleLabel.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _titleLabel.shadowOffset = CGSizeMake(1, 1);
        _titleLabel.text = @"通话倒计时";
    }
    return _titleLabel;
}

/// 通话计时
- (QX9_GCStrokeLabel_MY7 *)timeLb {
    if (!_timeLb) {
        _timeLb = [[QX9_GCStrokeLabel_MY7.new makeFont:GCFont_Regular(18)] makeTextColor:UIColor.whiteColor];
        _timeLb.strokeWidth = 1;
        _timeLb.strokeColor = [UIColor.blackColor colorWithAlphaComponent:0.3];
        _timeLb.shadowOffset = CGSizeMake(1, 1);
       
    }
    return _timeLb;
}

- (void)setTimeLbText:(NSString *)text
{
    self.timeLb.text = text;
}

@end
