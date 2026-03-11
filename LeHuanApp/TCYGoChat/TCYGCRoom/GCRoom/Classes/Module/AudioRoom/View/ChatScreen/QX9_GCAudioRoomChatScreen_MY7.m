//
//  GCAudioRoomChatScreen.m
//  GCRoom
//
//  Created by alfie on 2022/3/29.
//

#import "QX9_GCAudioRoomChatScreen_MY7.h"
#import <GCPublic/GCPublic.h>
#import <GCPublic/GCGiftModuleService.h>

@interface QX9_GCAudioRoomChatScreen_MY7 ()

/** 渐变layer */
@property (nonatomic, strong) CAGradientLayer *gradientLayer;

/** 新消息提示 */
@property (nonatomic, strong) UIButton          *newMsgBtn;


@property (nonatomic, strong) UIView        *comboAnimationView;

@end

@implementation QX9_GCAudioRoomChatScreen_MY7
static UIView *gradientView;
#pragma mark - 生命周期
- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        
        
        self.backgroundColor = UIColor.clearColor;
        
        // 添加渐变透明层
        _gradientView = UIView.new;
//        _gradientView.clipsToBounds = NO;
        [self addSubview:_gradientView];
        
        _gradientLayer = CAGradientLayer.layer;
        _gradientLayer.frame = _gradientView.bounds;
        _gradientLayer.backgroundColor = [UIColor clearColor].CGColor;
        _gradientLayer.colors = @[(__bridge id)[UIColor.whiteColor colorWithAlphaComponent:0.0].CGColor,
                                 (__bridge id)[UIColor.whiteColor colorWithAlphaComponent:1.0].CGColor];
        _gradientLayer.startPoint = CGPointMake(0, 0);
        _gradientLayer.endPoint = CGPointMake(0, 60.0/frame.size.height);
        _gradientView.layer.mask = _gradientLayer;
        [_gradientView addSubview:self.tableView];
        
        [self comboAnimationView];
    }
    return self;
}

/// 布局
- (void)layoutSubviews {
    [super layoutSubviews];
    _gradientView.frame = self.bounds;
    _gradientLayer.frame = _gradientView.bounds;
}


#pragma mark - Getter
/// tableView
- (UITableView *)tableView {
    if (!_tableView) {
        _tableView = [[UITableView alloc] initWithFrame:self.bounds style:UITableViewStylePlain];
        _tableView.separatorStyle = UITableViewCellSeparatorStyleNone;
        _tableView.backgroundColor = UIColor.clearColor;
        _tableView.sectionHeaderHeight = 0.001;
        _tableView.sectionFooterHeight = 0.001;
        _tableView.showsVerticalScrollIndicator = NO;
        _tableView.tableFooterView = [UIView new];
        if (@available(iOS 11.0, *)) {
            _tableView.estimatedRowHeight = 0;
            _tableView.estimatedSectionHeaderHeight = 0;
            _tableView.estimatedSectionFooterHeight = 0;
            _tableView.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever;
            if (@available(iOS 15.0, *)) {
                _tableView.sectionHeaderTopPadding = 0;
            }
        }
    }
    return _tableView;
}

/// 新消息提示
- (UIButton *)newMsgBtn {
    if (!_newMsgBtn) {
        _newMsgBtn = UIButton.new;
        _newMsgBtn.alpha = 0;
        [_newMsgBtn setImage:[GCRoomModuleService imageNamed:@"room_chatScreen_newMsg"] forState:(UIControlStateNormal)];
        [_newMsgBtn addTarget:self action:@selector(newMsgBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_newMsgBtn];
        _newMsgBtn.frame = CGRectMake(10, self.height - 24, 72, 24);
    }
    return _newMsgBtn;
}

- (UIView *)comboAnimationView {
    if (!_comboAnimationView) {
        _comboAnimationView = [GCGiftModuleService getComboAnimationViewWithPositionY:0 itemMaxCount:1 conversationId:0 conversationType:GCConversationTypeAudioRoom];
        [self addSubview:_comboAnimationView];
    }
    return _comboAnimationView;
}

#pragma mark - UI
/// 展示/隐藏 新消息提示按钮
- (void)showNewMsgBtn:(BOOL)show {
    if (show) {
        if (self.newMsgBtn.x != 10) {
            [UIView animateWithDuration:0.25 animations:^{
                self.newMsgBtn.x = 10;
                self.newMsgBtn.alpha = 1;
            }];
        }
    } else {
        if (self.newMsgBtn.x != -self.newMsgBtn.width) {
            [UIView animateWithDuration:0.25 animations:^{
                self.newMsgBtn.x = -self.newMsgBtn.width;
                self.newMsgBtn.alpha = 0;
            }];
        }
    }
}


#pragma mark - 点击事件
/// 点击新消息提示
- (void)newMsgBtnAction {
    if ([self.delegate respondsToSelector:@selector(newMsgActionOnChatScreen:)]) {
        [self.delegate newMsgActionOnChatScreen:self];
    }
}


@end
