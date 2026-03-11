//
//  GCEditInfoVoiceSignTableViewCell.m
//  GCMine
//
//  Created by pst on 2022/1/28.
//

#import "QX9_GCEditInfoVoiceSignTableViewCell_MY7.h"
#import "QX9_GCEditInfoVoiceSignView_MY7.h"

@interface QX9_GCEditInfoVoiceSignTableViewCell_MY7 ()
/** 录音view */
@property (nonatomic, strong) QX9_GCEditInfoVoiceSignView_MY7 *voiceView;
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
    // 主标题
    self.mainLab.font = GCFont_Semibold(16);
    [self.mainLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.top.mas_equalTo(16);
        make.bottom.mas_equalTo(-16);
        make.height.mas_equalTo(22);
        make.width.mas_lessThanOrEqualTo(100);
    }];
    // 副标题
    [self.subLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-40);
        make.height.mas_equalTo(20);
        make.centerY.equalTo(self.mainLab.mas_centerY);
    }];
    // 奖励
    [self.awardLab mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(self.mainLab.mas_right).mas_offset(14);
        make.height.mas_equalTo(20);
        make.centerY.mas_equalTo(self.mainLab.mas_centerY);
        make.right.mas_lessThanOrEqualTo(-(104 + 4));
    }];
    // 分割线
    [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.left.mas_equalTo(16);
        make.height.mas_equalTo(0.5);
        make.bottom.right.mas_equalTo(self.contentView);
    }];
    // 箭头
    [self.arrowImg mas_makeConstraints:^(MASConstraintMaker *make) {
        make.right.mas_equalTo(-16);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.width.height.mas_equalTo(22);
    }];
    // 录音
    [self.voiceView mas_makeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(18);
        make.width.mas_equalTo(43);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.right.mas_equalTo(-40);
    }];
}

#pragma mark -- 数据
-(void)setItemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel{
    [super setItemModel:itemModel];
    
//    // 语音签名view
//    if (itemModel.voiceLen >= 10) {
//        [self.voiceView mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.width.mas_equalTo(43);
//        }];
//    }
//    else{
//        [self.voiceView mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.width.mas_equalTo(38);
//        }];
//    }
    
    [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
        make.height.mas_equalTo(18);
        make.width.mas_equalTo(itemModel.voiceLen >= 10?43:38);
        make.centerY.equalTo(self.mainLab.mas_centerY);
        make.right.mas_equalTo(-40);
    }];
    
    [self.voiceView updateVoiceUrl:itemModel.voiceSignature voiceLen:itemModel.voiceLen];
    // 副标题
    self.subLab.text = itemModel.subTitle;
    self.subLab.textColor = GCColor_Text4;
    if (itemModel.voiceSignature.length <= 0 && !itemModel.isReview) {
        self.subLab.textColor = GCColor_Main;
    }
    
    // 审核中 && 没有语音
    if (itemModel.isReview && kStringIsEmpty(itemModel.voiceSignature)) {
        self.voiceView.hidden = YES;
        self.subLab.hidden = NO;
    }
    else if (itemModel.isReview && !kStringIsEmpty(itemModel.voiceSignature)) {
        self.voiceView.hidden = NO;
        self.subLab.hidden = NO;
        [self.voiceView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(18);
            make.width.mas_equalTo(itemModel.voiceLen >= 10?43:38);
            make.centerY.equalTo(self.mainLab.mas_centerY);
            make.right.equalTo(self.subLab.mas_left).offset(-5);
        }];
    }else{
        self.voiceView.hidden = NO;
        self.subLab.hidden = YES;
    }
}

#pragma mark -- lazy

- (QX9_GCEditInfoVoiceSignView_MY7 *)voiceView {
   if (!_voiceView) {
       _voiceView = [[QX9_GCEditInfoVoiceSignView_MY7 alloc] init];
       [self.contentView addSubview:_voiceView];
       
   }
   return _voiceView;
}
  
@end
