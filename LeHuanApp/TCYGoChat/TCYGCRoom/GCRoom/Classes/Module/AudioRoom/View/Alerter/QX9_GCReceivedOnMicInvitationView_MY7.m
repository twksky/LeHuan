//
//  GCReceivedOnMicInvitationView.m
//  GCRoom
//
//  Created by alfie on 2022/4/24.
//

#import "QX9_GCReceivedOnMicInvitationView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCReceivedOnMicInvitationView_MY7 ()

/** 头像 */
@property (nonatomic, strong) UIImageView    *imageView;

/** 标题 */
@property (nonatomic, strong) UILabel        *titleLb;

/** 内容文本 */
@property (nonatomic, strong) UILabel        *msgLb;

/** 左按钮 */
@property (nonatomic, strong) UIButton             *leftBtn;

/** 右按钮 */
@property (nonatomic, strong) UIButton             *rightBtn;

@end


@implementation QX9_GCReceivedOnMicInvitationView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    if (self = [super initWithFrame:frame]) {
        self.backgroundColor = UIColor.whiteColor;
        CGFloat btn_W = (Screen_W - 52)/2.0;
        [self.leftBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(20);
            make.width.offset(btn_W);
            make.height.offset(44);
            make.bottom.offset(-10-SafeArea_H);
        }];
        [self.rightBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            make.width.height.bottom.equalTo(self.leftBtn);
            make.right.offset(-20);
        }];
    }
    return self;
}


#pragma mark - Getter
/// 头像
- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = UIImageView.new;
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        [_imageView roundCornerRadius:28 borderWidth:0 borderColor:nil];
        [self addSubview:_imageView];
        [_imageView mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.offset(GCLessScaleFloat(50));
            make.top.offset(38);
            make.width.height.offset(56);
        }];
    }
    return _imageView;
}

/// 标题
- (UILabel *)titleLb {
    if (!_titleLb) {
        _titleLb = UILabel.new;
        [_titleLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisVertical)];
        _titleLb.textAlignment = NSTextAlignmentLeft;
        _titleLb.numberOfLines = 0;
        _titleLb.textColor = GCColor_Text1;
        _titleLb.font = GCFont_Semibold(20);
        [self addSubview:_titleLb];
        [_titleLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.equalTo(self.imageView.mas_right).offset(GCLessScaleFloat(30));
            make.right.offset(-GCLessScaleFloat(50));
            make.top.equalTo(self.imageView);
        }];
    }
    return _titleLb;
}

/// 副标题
- (UILabel *)msgLb {
    if (!_msgLb) {
        _msgLb = UILabel.new;
        [_msgLb setContentCompressionResistancePriority:(UILayoutPriorityDefaultHigh) forAxis:(UILayoutConstraintAxisVertical)];
        _msgLb.textAlignment = NSTextAlignmentLeft;
        _msgLb.numberOfLines = 0;
        _msgLb.textColor = GCColor_Text4;
        _msgLb.font = GCFont_Regular(14);
        [self addSubview:_msgLb];
        [_msgLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.left.right.equalTo(self.titleLb);
            make.top.equalTo(self.titleLb.mas_bottom).offset(5);
        }];
    }
    return _msgLb;
}

/// 取消按钮
- (UIButton *)leftBtn {
    if (!_leftBtn) {
        _leftBtn = [UIButton new];
        [_leftBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_leftBtn setTitleColor:GCColor_Text1 forState:(UIControlStateNormal)];
        _leftBtn.titleLabel.font = GCFont_Regular(16);
        _leftBtn.backgroundColor = GCColor_Line;
        [_leftBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
        [_leftBtn addTarget:self action:@selector(leftBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_leftBtn];
    }
    return _leftBtn;
}

/// 同意按钮
- (UIButton *)rightBtn {
    if (!_rightBtn) {
        _rightBtn = [UIButton new];
        [_rightBtn setTitle:@"同意" forState:UIControlStateNormal];
        [_rightBtn setTitleColor:UIColor.whiteColor forState:(UIControlStateNormal)];
        _rightBtn.titleLabel.font = GCFont_Regular(16);
        _rightBtn.backgroundColor = GCColor_Main;
        [_rightBtn roundCornerRadius:10 borderWidth:0 borderColor:nil];
        [_rightBtn addTarget:self action:@selector(rightBtnAction) forControlEvents:(UIControlEventTouchUpInside)];
        [self addSubview:_rightBtn];
    }
    return _rightBtn;
}


#pragma mark - 按钮事件
/// 点击取消
- (void)leftBtnAction {
    if ([self.delegate respondsToSelector:@selector(cancelActionOnInvitationView:)]) {
        [self.delegate cancelActionOnInvitationView:self];
    }
}

/// 点击同意
- (void)rightBtnAction {
    if ([self.delegate respondsToSelector:@selector(acceptActionOnMicInvitationView:)]) {
        [self.delegate acceptActionOnMicInvitationView:self];
    }
}


#pragma mark - 绑定数据
- (void)attachData:(GCMessage *)data {
    self.msg = data;
    self.titleLb.text = @"邀请你上麦";
    self.msgLb.text = [NSString stringWithFormat:@"管理员 %@ 邀请你上麦一起聊天", data.ext.nickname];
    [self.imageView sd_setImageWithURL:MWURL(data.ext.avatar) placeholderImage:PlaceholderImage_UserAvatar];
}

/// 更新倒计时
- (void)updateTime:(int)time {
    [self.rightBtn setTitle:[NSString stringWithFormat:@"同意 %d", time] forState:UIControlStateNormal];
}

@end
