//
//  GCVoiceMessageTableViewCell.m
//  GCIM
//
//  Created by alfie on 2022/1/18.
//

#import "QX9_GCVoiceMessageTableViewCell_MY7.h"
#import <YYCategories/NSObject+YYAddForKVO.h>

@interface QX9_GCVoiceMessageTableViewCell_MY7 ()

@property (nonatomic, strong) UILabel *duraLab;///语音时间
@property (nonatomic, strong) UIImageView *wavImgV;
@property (nonatomic, strong) MOAnimationView *animationView;
@property (nonatomic, strong) UIButton *voiceInvalidBtn;

@end

@implementation QX9_GCVoiceMessageTableViewCell_MY7

- (UIButton *)voiceInvalidBtn {
    if (!_voiceInvalidBtn) {
        _voiceInvalidBtn = [UIButton new];
        [_voiceInvalidBtn setImage:[GCIMModuleService imageNamed:@"im_chat_voice_excl"] forState:UIControlStateNormal];
        [_voiceInvalidBtn setTitle:@"音频暂不可用" forState:UIControlStateNormal];
        [_voiceInvalidBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _voiceInvalidBtn.titleLabel.font = GCFont_Regular(14);
        _voiceInvalidBtn.userInteractionEnabled = NO;
        [_voiceInvalidBtn setTitleEdgeInsets:UIEdgeInsetsMake(0, 4, 0, 0)];
        [_voiceInvalidBtn setContentEdgeInsets:UIEdgeInsetsMake(10, 14, 10, 14)];
        [self.contentView addSubview:_voiceInvalidBtn];
        [self.voiceInvalidBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.boxView);
            make.width.mas_equalTo(132);
        }];
    }
    return _voiceInvalidBtn;
}

#pragma mark - 构造Cell
- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    if (self = [super initWithStyle:style reuseIdentifier:reuseIdentifier]) {
        
        _duraLab = [UILabel new];
//        _duraLab.font = [UIFont systemFontOfSize:14 weight:UIFontWeightMedium];
        _duraLab.font = [UIFont fontWithName:@"HelveticaNeue" size:14];//等宽数字
        
        [self.boxView addSubview:_duraLab];
        [_duraLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
        }];
        
        _wavImgV = [UIImageView new];
        [self.boxView addSubview:_wavImgV];
    
    }
    return self;
}

- (void)attachData:(GCMessage *)data atIndexPath:(NSIndexPath *)indexPath {
    [super attachData:data atIndexPath:indexPath];
    [self updateSubviews];
}

- (void)updateSubviews {
    GCVoiceMessageContent *content = self.data.content;
    if (self.data.reviewStatus == GCMessageReviewStatusDisapproved) {
        self.voiceInvalidBtn.hidden = NO;
        self.duraLab.hidden = YES;
        self.wavImgV.hidden = YES;
        [self showAnimationView:NO];

        [self.voiceInvalidBtn.superview bringSubviewToFront:self.voiceInvalidBtn];
        if (self.data.isSender) {
            [self.voiceInvalidBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
            [self.voiceInvalidBtn setImage:[GCIMModuleService imageNamed:@"im_chat_voice_excl"] forState:UIControlStateNormal];
        } else {
            [self.voiceInvalidBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
            [self.voiceInvalidBtn setImage:[GCIMModuleService imageNamed:@"im_chat_voice_excl_red"] forState:UIControlStateNormal];
        }
    } else {
        self.duraLab.hidden = NO;
        self.wavImgV.hidden = NO;
        if (_voiceInvalidBtn) {
            [_voiceInvalidBtn removeFromSuperview];
            _voiceInvalidBtn = nil;
        }
        if ((self.chatVm.playVoiceMsg && self.chatVm.playVoiceMsg.msgId == self.data.msgId)) {
            [self setDuraLabWithTime:self.chatVm.playVoiceMsg.leftTime];
        } else {
            [self setDuraLabWithTime:content.duration];
        }

        if (self.data.isSender) {
            self.wavImgV.image = [GCIMModuleService imageNamed:@"im_chat_message_wave_white"];
            self.duraLab.textColor = UIColor.whiteColor;
            [_duraLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.offset(0);
                make.left.offset(16);
            }];
            [self.wavImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(_duraLab.mas_right).offset(12);
                make.width.mas_equalTo(22);
                make.height.mas_equalTo(12);
                make.centerY.offset(0);
                make.right.offset(-16);
            }];
        } else {
            self.wavImgV.image = [GCIMModuleService imageNamed:@"im_chat_message_wave_black"];
            self.duraLab.textColor = GCColor_Text3;
            [_duraLab mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.centerY.offset(0);
                make.right.offset(-16);
            }];
            [self.wavImgV mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.right.equalTo(_duraLab.mas_left).offset(-12);
                make.width.mas_equalTo(22);
                make.height.mas_equalTo(12);
                make.centerY.offset(0);
                make.left.offset(16);
            }];
        }
        [self showAnimationView:(self.chatVm.playVoiceMsg && self.chatVm.playVoiceMsg.msgId == self.data.msgId)];
        [self observeChatVmPlayVoiceMsg];

    }}

- (void)setDuraLabWithTime:(int64_t)dura {
    self.duraLab.text = [NSString stringWithFormat:@"%.0f''",ceil(dura/1000.0)];
}

- (void)observeChatVmPlayVoiceMsg {
    //    [self.KVOController unobserveAll];
    [self.KVOController unobserve:self.chatVm keyPath:@"playVoiceMsg"];
    if (self.chatVm.playVoiceMsg) {
        [self.KVOController unobserve:self.chatVm.playVoiceMsg];
        if (self.data.msgId == self.chatVm.playVoiceMsg.msgId) {
            [self observeDurationChange];
        }
    }
    
    WeakSelf(self);
    [self.KVOController observe:self.chatVm keyPath:@"playVoiceMsg" options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCChatViewModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        dispatch_async(dispatch_get_main_queue(), ^{
            BOOL play = (object.playVoiceMsg && object.playVoiceMsg.msgId == weakself.data.msgId);
            GCVoiceMessageContent *contentPlay = weakself.data.content;
            [weakself showAnimationView:play];
            if (play) {
                [weakself observeDurationChange];
            } else {
                if (weakself.chatVm.playVoiceMsg) {
                    [weakself.KVOController unobserve:weakself.chatVm.playVoiceMsg];
                }
                [weakself setDuraLabWithTime:contentPlay.duration];
            }
        });
    }];
}

- (void)observeDurationChange {
    WeakSelf(self);
    if (self.chatVm.playVoiceMsg) {
        [self.KVOController unobserve:self.chatVm.playVoiceMsg];
    }
//    NSLog(@" -------------------- playvoicemsg = %@",self.chatVm.playVoiceMsg);
    [self.KVOController observe:self.chatVm.playVoiceMsg keyPaths:@[GCKeyPath(self.chatVm.playVoiceMsg, playStatus),GCKeyPath(self.chatVm.playVoiceMsg, leftTime)] options:NSKeyValueObservingOptionNew block:^(id  _Nullable observer, GCChatVoicePlayModel *  _Nonnull object, NSDictionary<NSString *,id> * _Nonnull change) {
        dispatch_async(dispatch_get_main_queue(), ^{
            GCVoiceMessageContent *content = weakself.data.content;
            if (weakself.data.msgId == object.msgId) {
                [weakself setDuraLabWithTime:object.leftTime];
                if (object.playStatus == MWPlayerStatusBlock) {
                    weakself.data.reviewStatus = GCMessageReviewStatusDisapproved;
                    [weakself updateSubviews];
                }
            } else {
                [weakself setDuraLabWithTime:content.duration];
            }
        });
    }];
}


- (void)showAnimationView:(BOOL)isShow {
    if (isShow) {
        if (self.data.isSender) {
            [self.animationView makeAnimationWithName:@"im_chat_voice_white" subdirectory:@"Json" bundle:[GCIMModuleService assetsBundle]];
        } else {
            [self.animationView makeAnimationWithName:@"im_chat_voice_black" subdirectory:@"Json" bundle:[GCIMModuleService assetsBundle]];
        }
        [self.animationView playWithPlayTimes:0 completeBlock:^(BOOL complete) {}];
        self.wavImgV.hidden = YES;
    } else {
        if (_animationView) {
            [_animationView stop];
            [_animationView removeFromSuperview];
            _animationView = nil;
        }
        self.wavImgV.hidden = self.data.reviewStatus == GCMessageReviewStatusDisapproved ? YES : NO;
    }
}


#pragma mark -

- (MOAnimationView *)animationView {
    if (!_animationView) {
        _animationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        [_animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_animationView makeContentModel:UIViewContentModeScaleAspectFit];
        [_animationView makeAnimationWithName:@"im_chat_voice_white" subdirectory:@"Json" bundle:[GCIMModuleService assetsBundle]];
//        [_animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
        _animationView.backgroundColor = [UIColor clearColor];
        _animationView.userInteractionEnabled = NO;
        [self.contentView addSubview:_animationView];
        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.equalTo(self.wavImgV);
        }];
    }
    return _animationView;
}
@end
