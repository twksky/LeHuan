//
//  GCAudioRoomMicLeaveView.m
//  GCRoom
//
//  Created by alfie on 2022/6/23.
//

#import "QX9_GCAudioRoomMicLeaveView_MY7.h"
#import <GCPublic/GCPublic.h>

@implementation QX9_GCAudioRoomMicLeaveView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        // 背景
        self.backgroundColor = [GCColor_Text1 colorWithAlphaComponent:0.6];
        
        // icon
        _leaveImgView = UIImageView.new;
        _leaveImgView.image = [GCRoomModuleService imageNamed:@"room_mic_leave"];
        [self addSubview:_leaveImgView];
        
        // 布局
        [_leaveImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.top.offset(14);
            make.width.height.offset(12);
        }];
        
    }
    return self;
}

// 时间
- (UILabel *)timeLb {
    if (!_timeLb) {
        _timeLb = [[[UILabel.new makeFont:GCFont_GilroyMedium(10)] makeTextColor:[UIColor colorWithWhite:1 alpha:0.9]] makeAlignment:(NSTextAlignmentCenter)];
        [self addSubview:_timeLb];
        [_timeLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.offset(0);
            make.bottom.offset(-14);
        }];
    }
    return _timeLb;
}

/// 更新离开时间
- (void)updateLeaveTime:(NSString *)time {
    self.timeLb.text = time;
}

/// 展示暂离状态，没有离开时间
- (void)attachLeaveStatus {
    _timeLb.text = @"";
    [self.leaveImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.center.offset(0);
        make.width.height.offset(12);
    }];
}

@end
