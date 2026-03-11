//
//  GCAudioRoomChatBar.m
//  GCRoom
//
//  Created by alfie on 2022/3/27.
//

#import "QX9_GCAudioRoomChatBar_MY7.h"
#import <GCPublic/GCPublic.h>
#import "GCAudioRoomViewModel.h"
#import <GCPublic/QX9_GCInputView_MY7.h>

@interface QX9_GCAudioRoomChatBar_MY7 () <QX9_GCInputViewDelegate_MY7>

/** 底部容器 */
@property (nonatomic, strong) UIView       *contentView;

/** 键盘收起状态的输入框按钮（假输入框） */
@property (nonatomic, strong) UIButton     *inputBtn;

/** 记录申请列表按钮 */
@property (nonatomic, weak) UIButton       *onMicRequestsBtn;

/** 未处理数量展示 */
@property (nonatomic, strong) UILabel      *badgeView;

/** 按钮容器 */
@property (nonatomic, strong) UIStackView  *btnView;

/** ViewModel */
@property (nonatomic, strong) GCAudioRoomViewModel  *data;

@end


@implementation QX9_GCAudioRoomChatBar_MY7
static CGFloat StackView_H = 34;
static CGFloat AnimationDuration = 0.25;

#pragma mark - 生命周期

- (void)dealloc {
    [NSNotificationCenter.defaultCenter removeObserver:self];
}

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardWillShow:) name:UIKeyboardWillShowNotification object:nil];
        [NSNotificationCenter.defaultCenter addObserver:self selector:@selector(keyboardWillHide:) name:UIKeyboardWillHideNotification object:nil];
    }
    return self;
}

- (void)didMoveToSuperview {
    [super didMoveToSuperview];
    self.superview ? [self.superview insertSubview:self.contentView belowSubview:self] : [_contentView removeFromSuperview];
}


#pragma mark - Getter
/// 容器
- (UIView *)contentView {
    if (!_contentView) {
        _contentView = [[UIView alloc] initWithFrame:(CGRectMake(0, self.data.room_H -  self.data.chatBarVm.chatBar_H + 10, Screen_W, StackView_H))];
    }
    return _contentView;
}

/// 输入框
- (UIButton *)inputBtn {
    if (!_inputBtn) {
        _inputBtn = UIButton.new;
        _inputBtn.backgroundColor = [[UIColor colorWithHexString:@"#211E24"] colorWithAlphaComponent:0.3];
        [_inputBtn roundCornerRadius:17 borderWidth:0 borderColor:nil];
        [_inputBtn addTarget:self action:@selector(inputBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        _inputBtn.contentEdgeInsets = UIEdgeInsetsMake(0, 12, 0, 10);
        _inputBtn.contentHorizontalAlignment = UIControlContentHorizontalAlignmentLeft;
        [self.contentView addSubview:_inputBtn];
    }
    return _inputBtn;
}

/// 按钮容器
- (UIStackView *)btnView {
    if (!_btnView) {
        _btnView = [[UIStackView alloc] initWithFrame:(CGRectMake(0, 0, Screen_W - 20, StackView_H))];
        _btnView.distribution = UIStackViewDistributionFillEqually;
        _btnView.alignment = UIStackViewAlignmentCenter;
        [self.contentView addSubview:_btnView];
    }
    return _btnView;
}

/// 键盘弹起时的输入框
- (QX9_GCInputView_MY7 *)inputView {
    if (!_inputView) {
        _inputView = [[QX9_GCInputView_MY7 alloc] initWithFrame:(CGRectMake(0, 0, Screen_W, 49))];
        _inputView.delegate = self;
        [self addSubview:_inputView];
    }
    return _inputView;
}

/// 未处理数量
- (UILabel *)badgeView {
    if (!_badgeView) {
        _badgeView = [[UILabel alloc] init];
        _badgeView.font = GCFont_GilroyMedium(9);
        _badgeView.textColor = GCColor_Main;
        _badgeView.backgroundColor = UIColor.whiteColor;
        _badgeView.layer.masksToBounds = YES;
        _badgeView.layer.cornerRadius = 6;
        _badgeView.textAlignment = NSTextAlignmentCenter;
    }
    return _badgeView;
}

#pragma mark - UI
/// 创建按钮
- (UIButton *)createBtnWithItem:(GCAudioRoomChatBarItemModel *)model {
    UIButton *btn = UIButton.new;
    btn.size = CGSizeMake(34, 34);
    btn.tag = model.type;
    if (model.image) [btn setImage:model.image forState:(UIControlStateNormal)];
    if (model.selectedImage) [btn setImage:model.selectedImage forState:(UIControlStateSelected)];
    if (model.title) [btn setTitle:model.title forState:(UIControlStateNormal)];
    if (model.selectedTitle) [btn setTitle:model.selectedTitle forState:(UIControlStateSelected)];
    [btn addTarget:self action:@selector(btnAction:) forControlEvents:(UIControlEventTouchUpInside)];
    [self.btnView addArrangedSubview:btn];
    switch (model.type) {
        case GCAudioRoomChatBarItemTypeMute:
            btn.selected = self.data.localMember.mic.isMute;
            break;
            // 上下麦按钮
        case GCAudioRoomChatBarItemTypeMic: {
            // 暂离按钮展示为上麦
            if (self.data.localMember.isLeave) {
                btn.selected = NO;
            } else {
                btn.selected = self.data.localMember.mic;
            }
        }
            break;
        case GCAudioRoomChatBarItemTypeOnMicRequests:
            self.onMicRequestsBtn = btn;
            break;
        default:
            break;
    }
    return btn;
}


#pragma mark - KVO
/// 监听KVO
- (void)addKVO {
    __weak typeof(self) weakSelf = self;
    [self.KVOController unobserveAll];
    GCRoomMicModel *mic = self.data.localMember.mic;
    // 监听静音状态
    [self.KVOController observe:mic keyPath:MWProperty(mic, isMute) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCRoomMicModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
        [weakSelf updateMuteStatus];
    }];
    // 监听上麦申请数量变化，只有房主和管理员可见，不考虑主持人
    if (self.onMicRequestsBtn && self.data.localMember.isOwnerOrAdmin) {
        [self.KVOController observe:self.data keyPath:MWProperty(self.data, onMicRequestsNum) options:(NSKeyValueObservingOptionNew) block:^(id  _Nullable observer, GCAudioRoomViewModel *object, NSDictionary<NSString *,id> * _Nonnull change) {
            [weakSelf updateOnMicRequestsNum];
        }];
    }
}

/// 更新静音按钮状态
- (void)updateMuteStatus {
    UIButton *muteBtn = [self.btnView viewWithTag:GCAudioRoomChatBarItemTypeMute];
    muteBtn.selected = self.data.localMember.mic.isMute;
}

- (void)updateOnMicRequestsNum {
    if (self.data.onMicRequestsNum > 0 && self.data.localMember.isOwnerOrAdmin && self.onMicRequestsBtn) {
        self.badgeView.text = [NSString stringWithFormat:@"%lld", self.data.onMicRequestsNum];
        [self.onMicRequestsBtn addSubview:self.badgeView];
        CGSize size = [self.badgeView.text boundingRectWithSize:CGSizeMake(MAXFLOAT, MAXFLOAT)
                                                  options:NSStringDrawingUsesLineFragmentOrigin
                                               attributes:@{NSFontAttributeName : self.badgeView.font}
                                                  context:nil].size;
        CGFloat min_W = fmax(size.width + 6, 12);
        [self.badgeView mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.equalTo(self.onMicRequestsBtn.mas_right).offset(-3);
            make.top.offset(0);
            make.height.offset(12);
            make.width.offset(min_W);
        }];
    } else {
        MWRemoveView(_badgeView);
    }
}


#pragma mark - 数据
/// 绑定数据
- (void)attachData:(GCAudioRoomViewModel *)data {
    self.data = data;
    MWRemoveView(_btnView);
    for (GCAudioRoomChatBarItemModel *model in data.chatBarVm.items) {
        [self createBtnWithItem:model];
    }
    
    // 输入框内容
    [self setInputBtnText:_inputView.textView.text];
    // 更新未处理数量
    [self updateOnMicRequestsNum];
    // 添加监听
    [self addKVO];
    
    // 更新布局
    CGFloat stack_W = 40 * data.chatBarVm.items.count - 6;
    self.inputBtn.frame = CGRectMake(10, 0, Screen_W - stack_W - 26, StackView_H);
    self.btnView.frame = CGRectMake(Screen_W - stack_W - 10, 0, stack_W, StackView_H);
}

/// 更新状态
- (void)setStatus:(GCAudioRoomChatBarStatus)status {
 
    if (_status == status) return;
    _status = status;
    BOOL endEditing = YES;
    switch (status) {
            // 收起键盘
        case GCAudioRoomChatBarStatusNormal:
            // 同步输入框内容
            [self setInputBtnText:_inputView.textView.text];
            self.data.chatBarVm.supplement_H = SafeArea_H;
            self.inputView.emojiBtn.selected = NO;
//            _emojiView.frame = CGRectMake(0, self.headerView.height + self.supplement_H, Screen_W, Emoji_Supplement_H);
            break;
            
            // 弹出键盘
        case GCAudioRoomChatBarStatusKeyboard:
            endEditing = NO;
            self.inputView.emojiBtn.selected = NO;
            break;
            
            // 输入表情状态
        case GCAudioRoomChatBarStatusEmoji:
            self.inputView.emojiBtn.selected = YES;
            self.data.chatBarVm.supplement_H = Emoji_Supplement_H + SafeArea_H;
            self.inputView.emojiView.frame = CGRectMake(0, self.inputView.height, Screen_W, self.data.chatBarVm.supplement_H);
            [self insertSubview:self.inputView.emojiView belowSubview:self.inputView];
            break;
            
        default:
            break;
    }
    
    if (endEditing) {
        if (self.inputView.textView.isFirstResponder) {
            [self.inputView.textView endEditing:YES];
        } else {
            [self updateFrameWithAnimationDuration:AnimationDuration];
        }
    } else {
        if (!self.inputView.textView.isFirstResponder) {
            [self.inputView.textView becomeFirstResponder];
        }
    }
    if ([self.delegate respondsToSelector:@selector(chatBar:didChangeStatus:)]) {
        [self.delegate chatBar:self didChangeStatus:status];
    }
}

/// 更新Frame
- (void)updateFrameWithAnimationDuration:(NSTimeInterval)duration {
    CGFloat height = self.inputView.height + self.data.chatBarVm.supplement_H;
    CGRect frame = CGRectMake(0, self.status == GCAudioRoomChatBarStatusNormal ? self.data.room_H : self.data.room_H - height, Screen_W, height);
    if (duration > 0) {
        [UIView animateWithDuration:duration animations:^{
            self.frame = frame;
            if (self.status == GCAudioRoomChatBarStatusEmoji) {
                self.inputView.emojiView.y = self.inputView.height;
            }
            if ([self.delegate respondsToSelector:@selector(chatBar:didChangeFrame:)]) {
                [self.delegate chatBar:self didChangeFrame:frame];
            }
        }];
    } else {
        self.frame = frame;
        if (_status == GCAudioRoomChatBarStatusEmoji) {
            self.inputView.emojiView.y = self.inputView.height;
        }
        if ([self.delegate respondsToSelector:@selector(chatBar:didChangeFrame:)]) {
            [self.delegate chatBar:self didChangeFrame:frame];
        }
    }
}



#pragma mark - GCInputViewDelegate
/// 输入框变化回调
- (void)inputView:(QX9_GCInputView_MY7 *)inputView didChangeFrame:(CGRect)frame {
    self.data.chatBarVm.input_H = frame.size.height;
    [self updateFrameWithAnimationDuration:0];
}

/// 点击发送按钮
- (void)inputView:(QX9_GCInputView_MY7 *)inputView sendTextMessage:(NSString *)text {
    if ([self.delegate respondsToSelector:@selector(chatBar:sendTextMessage:)]) {
        [self.delegate chatBar:self sendTextMessage:text];
    }
}

/// 点击表情按钮
- (void)emojiActionOnInputView:(QX9_GCInputView_MY7 *)inputView {
    if ([self.delegate respondsToSelector:@selector(emojiActionOnChatBar:)]) {
        [self.delegate emojiActionOnChatBar:self];
    }
}


#pragma mark - 按钮事件
/// 点击输入框
- (void)inputBtnAction {
    if ([self.delegate respondsToSelector:@selector(inputActionOnChatBar:)]) {
        [self.delegate inputActionOnChatBar:self];
    }
}

/// 点击按钮
- (void)btnAction:(UIButton *)btn {
    switch (btn.tag) {
            // 礼物
        case GCAudioRoomChatBarItemTypeGift:
            if ([self.delegate respondsToSelector:@selector(giftActionOnChatBar:)]) {
                [self.delegate giftActionOnChatBar:self];
            }
            break;
            
            // 静音
        case GCAudioRoomChatBarItemTypeMute:
            if ([self.delegate respondsToSelector:@selector(muteActionOnChatBar:)]) {
                [self.delegate muteActionOnChatBar:self];
            }
            break;
            
            // 上麦申请列表
        case GCAudioRoomChatBarItemTypeOnMicRequests:
            if ([self.delegate respondsToSelector:@selector(onMicRequestsActionOnChatBar:)]) {
                [self.delegate onMicRequestsActionOnChatBar:self];
            }
            break;

            // 上下麦
        case GCAudioRoomChatBarItemTypeMic:
            if ([self.delegate respondsToSelector:@selector(micActionOnChatBar:)]) {
                [self.delegate micActionOnChatBar:self];
            }
            break;
            
            // 更多
        case GCAudioRoomChatBarItemTypeMore:
            if ([self.delegate respondsToSelector:@selector(moreActionOnChatBar:)]) {
                [self.delegate moreActionOnChatBar:self];
            }
            break;
            
        default:
            break;
    }
}


#pragma mark - 输入框
/// 获取输入框内容
- (NSString *)inputText {
    return self.inputView.textView.text;
}

/// 设置输入框内容
- (void)setInputText:(NSString *)inputText {
    self.inputView.textView.text = inputText;
    [self setInputBtnText:inputText];
}

/// 设置假输入框的内容
- (void)setInputBtnText:(NSString *)inputText {
    if (inputText.length) {
        [self.inputBtn setTitle:inputText forState:(UIControlStateNormal)];
        [self.inputBtn setTitleColor:[UIColor colorWithWhite:1 alpha:0.4] forState:(UIControlStateNormal)];
        self.inputBtn.titleLabel.font = GCFont_Regular(14);
    } else {
        [self.inputBtn setTitle:@"说点什么..." forState:(UIControlStateNormal)];
        [self.inputBtn setTitleColor:[UIColor colorWithWhite:1 alpha:0.4] forState:(UIControlStateNormal)];
        self.inputBtn.titleLabel.font = GCFont_Regular(14);
    }
}


#pragma mark - 键盘
- (void)keyboardWillShow:(NSNotification *)noti {
    // 页面刚出现时，禁止弹出键盘（iOS14无效，需要在viewDidAppear在隐藏一次）
    if (!self.keyboardEnable) {
        [UIApplication.sharedApplication.delegate.window endEditing:YES];
        return;
    }
    if (!self.inputView.textView.isFirstResponder) {
        return;
    }
    CGRect keyboardFrame = [noti.userInfo[@"UIKeyboardFrameEndUserInfoKey"] CGRectValue];
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    self.data.chatBarVm.supplement_H = keyboardFrame.size.height;
    if (self.status != GCAudioRoomChatBarStatusKeyboard) {
        self.status = GCAudioRoomChatBarStatusKeyboard;
    }
    [self updateFrameWithAnimationDuration:duration];
}

- (void)keyboardWillHide:(NSNotification *)noti {
    
    if (self.status == GCAudioRoomChatBarStatusKeyboard) {
        self.status = GCAudioRoomChatBarStatusNormal;
    }
    double duration = [noti.userInfo[@"UIKeyboardAnimationDurationUserInfoKey"] doubleValue];
    [self updateFrameWithAnimationDuration:duration];
}

@end

