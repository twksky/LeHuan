//
//  GCMessageStatusView.m
//  GCIM
//
//  Created by alfie on 2022/1/19.
//

#import "QX9_GCMessageStatusView_MY7.h"
#import <KVOController/KVOController.h>
#import <GCPublic/GCMessage.h>
#import <MWUIKit/MWProgressView.h>

@interface QX9_GCMessageStatusView_MY7 ()

/** 记录消息 */
@property (nonatomic, strong) GCMessage         *data;

/** 发送中转圈 */
@property (strong, nonatomic) MWProgressView    *progressView;

/** 状态按钮，根据不同状态展示不同样式（重新发送、已读、金币消息） */
@property (nonatomic, strong) UIButton          *statusBtn;

/** 状态 */
@property (nonatomic, assign) GCMessageStatus     msgStatus;

/** 是否已读 */
@property (nonatomic, assign) BOOL                isRead;

/** 金币状态 */
@property (nonatomic, assign) GCMessageCoinStatus coinStatus;

@end


@implementation QX9_GCMessageStatusView_MY7


#pragma mark - Getter
/// 进度
- (MWProgressView *)progressView {
    if (!_progressView) {
        _progressView = [MWProgressView animationView:[GCModuleService imageNamed:@"icon_progress_white"]];
        [self addSubview:_progressView];
        [_progressView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.offset(0);
//            make.left.offset(10);
            make.right.offset(-10);
            make.width.height.offset(22);
        }];
    }
    return _progressView;
}

- (UIButton *)statusBtn {
    if (!_statusBtn) {
        _statusBtn = UIButton.new;
        [_statusBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        [_statusBtn addTarget:self action:@selector(statusBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [_statusBtn setTitle:@"" forState:UIControlStateNormal];
        _statusBtn.titleLabel.font = GCFont_Regular(11);
        [self addSubview:_statusBtn];
    }
    return _statusBtn;
}


#pragma mark - 点击事件
- (void)statusBtnAction {
    /// 点击失败按钮，重新发送
    if ([self.delegate respondsToSelector:@selector(didSelectedFailedBtn)]) {
        [self.delegate didSelectedFailedBtn];
    }
}


#pragma mark - 绑定消息
- (void)attachData:(GCMessage *)data {
    
    self.data = data;
    [self updateStatus];
    [self.KVOController unobserveAll];
    __weak typeof(self) weakSelf = self;
    [self.KVOController observe:data keyPath:@"status" options:(NSKeyValueObservingOptionNew) block:^(id observer, GCMessage *object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (weakSelf.msgStatus != object.status) {
            [weakSelf updateStatus];
        }
    }];
    [self.KVOController observe:data keyPath:@"isRead" options:(NSKeyValueObservingOptionNew) block:^(id observer, GCMessage *object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (weakSelf.isRead != object.isRead) {
            [weakSelf updateStatus];
        }
    }];
    [self.KVOController observe:data keyPath:@"coinStatus" options:(NSKeyValueObservingOptionNew) block:^(id observer, GCMessage *object, NSDictionary<NSString *,id> * _Nonnull change) {
        if (weakSelf.coinStatus != object.coinStatus) {
            [weakSelf updateStatus];
        }
    }];
}


#pragma mark - 更新状态
- (void)updateStatus {
    
    self.msgStatus = self.data.status;
    self.coinStatus = self.data.coinStatus;
    self.isRead = self.data.isRead;
    
    dispatch_main_async_safe(^{
        switch (self.msgStatus) {
                // 发送中
            case GCMessageStatusLoading:
                [self.progressView startAnimating];
                self->_statusBtn.hidden = YES;
//                [self mas_updateConstraints:^(MASConstraintMaker *make) {
//                    make.width.offset(42);
//                }];
                break;
                
                // 发送失败
            case GCMessageStatusFailed:
            case GCMessageStatusForbid:
                [self->_progressView stopAnimating];
                
                [self.statusBtn setTitle:@"重发" forState:UIControlStateNormal];
                self.statusBtn.userInteractionEnabled = YES;
                if (self.msgStatus == GCMessageStatusForbid) {
                    [self.statusBtn setTitle:@"失败" forState:UIControlStateNormal];
                    self.statusBtn.userInteractionEnabled = NO;
                }
                [self.statusBtn setImage:nil forState:(UIControlStateNormal)];
                self.statusBtn.backgroundColor = [GCColor_Main colorWithAlphaComponent:0.3];
                [self.statusBtn roundCornerRadius:3 borderWidth:0 borderColor:nil];
                self.statusBtn.hidden = NO;
                [self.statusBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                    make.left.offset(10);
                    make.right.offset(-10);
                    make.centerY.offset(0);
                    make.width.mas_equalTo(30);
                    make.height.offset(18);
                }];
//                [self mas_updateConstraints:^(MASConstraintMaker *make) {
//                    make.width.offset(50);
//                }];
                break;
                
                // 发送成功，展示已读、金币消息或隐藏
            default:
                [self->_progressView stopAnimating];
                if (self.data.isSender) {
                    // 单聊发送方，展示已读或隐藏
                    if (self.data.isRead && self.data.conversationType == GCConversationTypeChat) {
                        [self.statusBtn setImage:nil forState:(UIControlStateNormal)];
                        [self.statusBtn setTitle:@"已读" forState:UIControlStateNormal];
                        self.statusBtn.backgroundColor = [UIColor.whiteColor colorWithAlphaComponent:0.3];
                        [self.statusBtn roundCornerRadius:3 borderWidth:0 borderColor:nil];
                        [self.statusBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                            make.left.offset(10);
                            make.right.offset(-10);
                            make.centerY.offset(0);
                            make.width.mas_equalTo(30);
                            make.height.offset(18);
                        }];
//                        [self mas_updateConstraints:^(MASConstraintMaker *make) {
//                            make.width.offset(50);
//                        }];
                        self.statusBtn.hidden = NO;
                        self.statusBtn.userInteractionEnabled = NO;
                    } else {
                        self->_statusBtn.hidden = YES;
                    }
                    
                } else {
                    // 接收方，展示金币消息或隐藏
                    if (self.data.coinStatus != GCMessageCoinStatusNone) {
                        [self.statusBtn setImage:[GCIMModuleService imageNamed:@"im_chat_message_redpacket_28"] forState:(UIControlStateNormal)];
                        self.statusBtn.backgroundColor = nil;
                        [self.statusBtn setTitle:@"" forState:UIControlStateNormal];
                        [self.statusBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                            make.left.offset(4);
                            make.right.offset(-4);
                            make.centerY.offset(0);
                            make.width.mas_equalTo(28);
                            make.height.offset(28);
                        }];
//                        [self mas_updateConstraints:^(MASConstraintMaker *make) {
//                            make.width.offset(36);
//                        }];
                        self.statusBtn.hidden = NO;
                        self.statusBtn.userInteractionEnabled = NO;
                    } else {
                        self->_statusBtn.hidden = YES;
                    }
                }
                break;
        }
    });
}


@end
