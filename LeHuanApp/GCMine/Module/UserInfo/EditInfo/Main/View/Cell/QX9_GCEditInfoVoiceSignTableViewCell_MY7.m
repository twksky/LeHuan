//
//  GCEditInfoVoiceSignTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoVoiceSignTableViewCell_MY7.h"
#import "QX9_GCEditInfoVoiceSignView_MY7.h"
#import "QX9_GCNewEditInfoVoiceSignView_MY7.h"
@interface QX9_GCEditInfoVoiceSignTableViewCell_MY7 ()
/** 录音view */
//@property (nonatomic, strong) QX9_GCEditInfoVoiceSignView_MY7 *voiceView;

@property (nonatomic, strong) QX9_GCNewEditInfoVoiceSignView_MY7 *voiceView;

@end

@implementation QX9_GCEditInfoVoiceSignTableViewCell_MY7

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier{
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        [self configSubviews];
    }
    return self;
}

#pragma mark -- UI

-(void)configSubviews{
    
    UIView *cornerView = self.cornerView;
    GCViewRadius(cornerView, 6);
   // CGFloat lineOffsetX = 10;
    CGFloat cornerOffsetX = 10;
    
    
    
    // 主标题
    self.mainLab.font = Fnt(16);
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(16);
        make.left.offset(16);
        make.height.mas_equalTo(20);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    
    [self.contentView addSubview:self.lineImgV];
    [self.contentView sendSubviewToBack:self.lineImgV];
    [self.lineImgV mas_makeConstraints:^(MASConstraintMaker *make) {
        make.bottom.equalTo(self.mainLab.mas_bottom);
        make.centerX.equalTo(self.mainLab.mas_centerX);
        make.width.equalTo(@(68));
        make.height.equalTo(@(5));
    }];

    [self.contentView addSubview:self.awardLab];
    
    self.awardLab.backgroundColor = [UIColor clearColor];
    self.awardLab.layer.borderColor = Color(@"#9F3AFF").CGColor;
    self.awardLab.layer.borderWidth = 1.0f;
    GCViewRadius(self.awardLab, 10);
    
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(10);
       // make.right.offset(-16);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    
    [cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.equalTo(self.mainLab.mas_bottom).offset(5);
        make.left.offset(cornerOffsetX);
        make.right.offset(-cornerOffsetX);
       // make.height.equalTo(@(40));
        make.bottom.offset(0);
    }];
    
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(40);
        make.top.offset(0);
       // make.centerY.equalTo(cornerView.mas_centerY);
    }];
    
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.subLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    
    CGFloat voiceH = self.voiceView.frame.size.height;
    
    [cornerView addSubview:self.voiceView];
    
    // 录音
    [self.voiceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(40);
        make.height.mas_equalTo(voiceH);
        make.left.offset(0);
        make.right.offset(0);
        make.bottom.offset(0);
       // make.right.mas_equalTo(-40);
    }];
    
    [cornerView addSubview:self.placeLb];
    
    [self.placeLb mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.offset(10);
       // make.centerY.offset(0);
        make.centerY.equalTo(self.subLab.mas_centerY);
    }];
    
    self.placeLb.text = @"录制语音签名,让你更受关注";

}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    CGFloat voiceH = self.voiceView.frame.size.height;
    
    // 副标题
    self.subLab.text = itemModel.subTitle;
    self.subLab.textColor = GCColor_Text4;
    if (itemModel.voiceSignature.length <= 0 && !itemModel.isReview) {
        self.subLab.textColor = GCColor_Main_GradientEnd;
    }
    
    // 审核中 && 没有语音
    if (itemModel.isReview && kStringIsEmpty(itemModel.voiceSignature)) {
        self.voiceView.hidden = YES;
        self.subLab.hidden = NO;
        // 录音
        [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(40);
            make.height.mas_equalTo(0);
            make.left.offset(0);
            make.right.offset(0);
            make.bottom.offset(0);
        }];
        
    }
    else if (itemModel.isReview && !kStringIsEmpty(itemModel.voiceSignature)) {
        self.voiceView.hidden = NO;
        self.subLab.hidden = NO;
        
        [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(40);
            make.height.mas_equalTo(voiceH);
            make.left.offset(0);
            make.right.offset(0);
            make.bottom.offset(0);
        }];
    }else{
        
        self.voiceView.hidden = NO;
        self.subLab.hidden = YES;
    }
    
    CGFloat voiceRealH = 0;
   
    if (!self.voiceView.hidden) {
        voiceRealH = voiceH;
        [self.voiceView updateVoiceUrl:itemModel.voiceSignature voiceLen:itemModel.voiceLen];
    }
    
    [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.top.offset(40);
        make.height.mas_equalTo(voiceRealH);
        make.left.offset(0);
        make.right.offset(0);
        make.bottom.offset(0);
    }];
    
    
    self.awardLab.text = [NSString stringWithFormat:@"  %@  ",itemModel.award?:@""];
}

#pragma mark -- lazy

/*
- (QX9_GCEditInfoVoiceSignView_MY7 *)voiceView {
   if (!_voiceView) {
       _voiceView = [[QX9_GCEditInfoVoiceSignView_MY7 alloc] init];
       [self.contentView addSubview:_voiceView];
       
   }
   return _voiceView;
}*/

- (QX9_GCNewEditInfoVoiceSignView_MY7 *)voiceView
{
    if (!_voiceView) {
        _voiceView = [[QX9_GCNewEditInfoVoiceSignView_MY7 alloc] init];
        //[self.contentView addSubview:_voiceView];
        
    }
    return _voiceView;
}
  


@end
