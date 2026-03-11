//
//  GCChatRecordView.m
//  GCIM
//
//  Created by xqh on 2022/1/25.
//
//  消息-按住说话-录制语音


#import "QX9_GCChatRecordView_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/QX9_GCFileTool_MY7.h>
#import <GCPublic/GCDataSource.h>

//手指是否在指定区域外，point根据window
static inline BOOL checkTouchOutside(CGPoint point) {
    return point.y < (Screen_H - SafeArea_H - 130);
}

@interface QX9_GCChatRecordView_MY7 ()<MWAmrRecordDelegate>

///录音主容器
@property (nonatomic, strong) UIView *containView;
///头像
@property (nonatomic, strong) UIImageView *avatarImgV;
///录制时间
@property (nonatomic, strong) UILabel *recordTimeLab;
///提示-松开手指，取消发送/。。。
@property (nonatomic, strong) UILabel *tipsLab;
///手指是否在指定区域外
@property (nonatomic, assign) BOOL isOutside;
///是否可录制
@property (nonatomic, assign,getter=isEnableRecord) BOOL enableRecord;
///录制语音
@property (nonatomic, strong) MWAmrRecord *amrRecorder;

@property (nonatomic, assign) BOOL isRtc;
@end

@implementation QX9_GCChatRecordView_MY7

- (instancetype)initWithFrame:(CGRect)frame
{
    self = [super initWithFrame:frame];
    if (self) {
        [self configSubviews];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(rtcStart:) name:GCNotification_RtcCallStart object:nil];
    }
    return self;
}

- (void)configSubviews {
    
    self.containView = [[UIView alloc] initWithFrame:CGRectMake(0, Screen_H, Screen_W, 257 + SafeArea_H)];
    self.containView.backgroundColor = [UIColor.blackColor colorWithAlphaComponent:0.6];
    [self addSubview:self.containView];
        
    self.avatarImgV = [UIImageView new];//头像90，边框2
    self.avatarImgV.backgroundColor = GCColor_Background;
    [self.avatarImgV roundCornerRadius:94.0/2.0 borderWidth:2 borderColor:UIColor.whiteColor];
    self.avatarImgV.contentMode = UIViewContentModeScaleAspectFill;
    [self.containView addSubview:self.avatarImgV];
    [self.avatarImgV sd_setImageWithURL:[NSURL URLWithString:[MWCache.user.avatar gc_imageUrlWithQuality:40]]];
    
    self.recordTimeLab = [UILabel new];
    self.recordTimeLab.textColor = [UIColor whiteColor];
    self.recordTimeLab.font = GCFont_GilroyBold(30);
    self.recordTimeLab.text = @"00:00";
    [self.containView addSubview:self.recordTimeLab];
    
    self.tipsLab = [UILabel new];
    self.tipsLab.font = GCFont_Regular(16);
    self.tipsLab.text = @"手指上滑，取消发送";
    self.tipsLab.textColor = [UIColor whiteColor];
    [self.containView addSubview:self.tipsLab];
    
    [self.avatarImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.centerX.offset(0);
        make.centerY.equalTo(self.containView.mas_top);
        make.width.height.mas_equalTo(94);
    }];
    
    [self.recordTimeLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.avatarImgV.mas_bottom).offset(20);
        make.centerX.offset(0);
    }];
    
    [self.tipsLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.recordTimeLab.mas_bottom).offset(12);
        make.centerX.offset(0);
    }];
    
}

- (void)dealloc {
    [self endRecorder];
}

- (void)hide {
    if (!self.isEnableRecord) {
        return;
    }
    self.enableRecord = NO;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.y = Screen_H;
    } completion:^(BOOL finished) {
        self.hidden = YES;
        self.recordTimeLab.text = @"00:00";
        self.tipsLab.text = @"手指上滑，取消发送";
        self.tipsLab.textColor = UIColor.whiteColor;
    }];
}

- (void)showInView:(UIView *)view {
    if (self.isHidden) {
        self.hidden = NO;
        [view bringSubviewToFront:self];
    } else {
        [view addSubview:self];
        [view bringSubviewToFront:self];
    }
    float h = self.containView.height;
    self.enableRecord = YES;
    [UIView animateWithDuration:0.15
                          delay:0.0
                        options:UIViewAnimationOptionCurveEaseOut
                     animations:^{
        self.containView.y -= h;
    } completion:^(BOOL finished) {
        [self startRecorder];
    }];
}

#pragma mark - notification

- (void)rtcStart:(NSNotification *)noti {
    ///后期开放取消录制
    
    [self.amrRecorder stopRecording];
    self.isRtc = YES;
}


#pragma mark -

- (void)touchShowWithPoint:(CGPoint)point inView:(UIView * _Nullable)view {
    if (view) {
        [self showInView:view];
    }
    self.isOutside = checkTouchOutside(point);
}

- (void)touchChangeWithPoint:(CGPoint)point {
    if (!self.isEnableRecord) {
        return;
    }
    [self touchDragOutside:checkTouchOutside(point)];
    self.isOutside = checkTouchOutside(point);
}

- (void)touchEndWithPoint:(CGPoint)point {
    if (!self.isEnableRecord) {
        return;
    }
    self.isOutside = checkTouchOutside(point);
    [self hide];
    [self endRecorder];
}

///手指是否移动到指定区域外部
- (void)touchDragOutside:(BOOL)outside {
    if (outside) {
        self.tipsLab.text = @"松开手指，取消发送";
        self.tipsLab.textColor = GCColor_Red;
    } else {
        self.tipsLab.text = @"手指上滑，取消发送";
        self.tipsLab.textColor = UIColor.whiteColor;
    }
}

#pragma mark - recorder

- (void)startRecorder {
    if (!self.isEnableRecord) {
        return;
    }
    [self.amrRecorder startRecordingWithFilePath:[QX9_GCFileTool_MY7 createIMPathWithType:GCFileTypeVoice]];
}

- (void)endRecorder {
    if (_amrRecorder) {
        [_amrRecorder stopRecording];
    }
}

#pragma mark - amrRecorder delegate
- (void)amrRecordDidStartRecord:(MWAmrRecord *)record {

}

- (void)amrRecord:(MWAmrRecord *)record recordingProgress:(CGFloat)progress recordTime:(float)recordTime volumeLevel:(float)level {
    NSString *minute = [NSString stringWithFormat:@"%ld",lround(recordTime)/60];
    if (minute.length == 1) {
        minute = [NSString stringWithFormat:@"0%ld",lround(recordTime)/60];
    }
    NSString *sec = [NSString stringWithFormat:@"%ld",lround(recordTime)%60];
    if (sec.length == 1) {
        sec = [NSString stringWithFormat:@"0%ld",lround(recordTime)%60];
    }

    self.recordTimeLab.text = [NSString stringWithFormat:@"%@:%@",minute,sec];
    
}

//结束会存在手动结束，时间到达最大值自动结束
- (void)amrRecordDidStopRecord:(MWAmrRecord *)record error:(NSError *)error {
    if (!error) {
        [self hide];
        if (!self.isOutside) {
            if (self.isRtc) {
                [self.amrRecorder deleteRecordPath];
                return;
            }
            if (self.delegate && [self.delegate respondsToSelector:@selector(chatRecordView:finishRecordFilePath:duration:)]) {
                [self.delegate chatRecordView:self finishRecordFilePath:self.amrRecorder.wavRecordPath duration:(int)(self.amrRecorder.finishRecordDuration * 1000)];
            }
        } else {
            if (_amrRecorder) {
                [self.amrRecorder deleteRecordPath];
            }
        }
        return;
    }
    if (!self.isOutside) {
        if (error.code == MWAmrRecordFinishErrorCode_TimeShort) {
            MWToast.show(@"音频不得低于1s哦，请重新录制吧~");
        } else {
            MWToast.showMsg(error.description);
        }
    }
//    NSLog(@"%s ----- error = %@",__FUNCTION__,error);
    [self hide];
}

#pragma mark - lazy

- (MWAmrRecord *)amrRecorder {
    if (!_amrRecorder) {
        _amrRecorder = [MWAmrRecord new];
        _amrRecorder.delegate = self;
        
        MWAmrRecordConfig *config = [MWAmrRecordConfig new];
        config.recordMinDura = 1;
        config.recordMaxDura = 60;
        config.progressDuration = 0.5;
        config.recordChildPath = @"GoChat/Chat/Voice";
        _amrRecorder.recordConfig = config;
    }
    return _amrRecorder;
}

     




/*
// Only override drawRect: if you perform custom drawing.
// An empty implementation adversely affects performance during animation.
- (void)drawRect:(CGRect)rect {
    // Drawing code
}
*/

@end
