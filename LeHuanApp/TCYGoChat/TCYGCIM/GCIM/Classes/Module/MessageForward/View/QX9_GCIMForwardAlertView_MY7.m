//
//  GCIMForwardAlertView.m
//  Pods
//
//  Created by HuanZheng on 2022/2/23.
//

#import "QX9_GCIMForwardAlertView_MY7.h"
#import <GCPublic/GCPublic.h>


@interface QX9_GCIMForwardAlertView_MY7 ()
//标题
@property (nonatomic, strong) UILabel *titleLabel;
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//昵称
@property (nonatomic, strong) UILabel *nameLabel;
//文本
@property (nonatomic, strong) UILabel *textLabel;
//图片
@property (nonatomic, strong) UIImageView *imageView;
//视频标识
@property (nonatomic, strong) UIImageView *videoMarkView;
//取消
@property (nonatomic, strong) UIButton *cancelBtn;
//发送
@property (nonatomic, strong) UIButton *sendBtn;
@end

@implementation QX9_GCIMForwardAlertView_MY7

- (instancetype)initWithFrame:(CGRect)frame viewModel:(QX9_GCIMForwardAlertViewModel_MY7 *)viewModel {
    self = [super initWithFrame:frame];
    if (self) {
        self.viewModel = viewModel;
        self.layer.masksToBounds = YES;
        self.layer.cornerRadius = 16.f;
        self.backgroundColor = UIColor.whiteColor;
       
        [self addSubview:self.titleLabel];
        [self.titleLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(26);
            make.left.mas_equalTo(26);
            make.height.mas_equalTo(22);
        }];
        [self addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(36, 36));
            make.left.mas_equalTo(26);
            make.top.mas_equalTo(58);
        }];
        [self.avatarView sd_setImageWithURL:[NSURL URLWithString:viewModel.avatarUrl] placeholderImage:PlaceholderImage_UserAvatar];
        
        [self addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.height.mas_equalTo(22);
            make.centerY.equalTo(self.avatarView.mas_centerY);
            make.right.mas_lessThanOrEqualTo(-26);
            make.left.mas_equalTo(68);
        }];
        self.nameLabel.text = viewModel.nickName;
        
        [self addSubview:self.cancelBtn];
        [self.cancelBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(89, 44));
            make.left.mas_equalTo(26);
            make.bottom.mas_equalTo(-26);
        }];
        [self addSubview:self.sendBtn];
        [self.sendBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(89, 44));
            make.right.mas_equalTo(-26);
            make.left.mas_equalTo(125);
            make.bottom.mas_equalTo(-26);
        }];
        if (viewModel.contentModel.contentType == GCIMForwardContentTypeText) {
            [self addSubview:self.textLabel];
            [self.textLabel mas_makeConstraints:^(MASConstraintMaker *make) {
                make.top.mas_equalTo(110);
                make.bottom.mas_equalTo(-90);
                make.left.mas_equalTo(26);
                make.right.mas_equalTo(-26);
            }];
            self.textLabel.text = viewModel.contentModel.text;
        } else {
            [self addSubview:self.imageView];
            CGSize size = [viewModel photoSizeForShow];
            [self.imageView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.size.mas_equalTo(size);
                make.top.mas_equalTo(110);
                make.bottom.mas_equalTo(-90);
                make.centerX.mas_equalTo(0);
            }];
            [self.imageView sd_setImageWithURL:[NSURL URLWithString:[viewModel imageUrl]]];
            if (viewModel.contentModel.contentType == GCIMForwardContentTypeVideo) {
                [self.imageView addSubview:self.videoMarkView];
                [self.videoMarkView mas_makeConstraints:^(MASConstraintMaker *make) {
                    make.size.mas_equalTo(CGSizeMake(26, 26));
                    make.left.mas_equalTo(4);
                    make.bottom.mas_equalTo(-4);
                }];
            }
        }
    }
    return self;
}

#pragma mark - Action

/// 取消
- (void)cancelAction {
    !self.viewModel.clickActionHandler ?: self.viewModel.clickActionHandler(0);
}

/// 发送
- (void)sendAction {
    !self.viewModel.clickActionHandler ?: self.viewModel.clickActionHandler(1);
}

#pragma mark - Getter

- (UILabel *)titleLabel {
    if (!_titleLabel) {
        _titleLabel = [[UILabel alloc] init];
        _titleLabel.font = GCFont_Bold(16);
        _titleLabel.textColor = GCColor_Text1;
        _titleLabel.textAlignment = NSTextAlignmentLeft;
        _titleLabel.text = @"发送给";
    }
    return _titleLabel;
}

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 8.f;
    }
    return _avatarView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(12);
        _nameLabel.textColor = GCColor_Text4;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (UILabel *)textLabel {
    if (!_textLabel) {
        _textLabel = [[UILabel alloc] init];
        _textLabel.font = GCFont_Regular(14);
        _textLabel.textColor = GCColor_Text1;
        _textLabel.textAlignment = NSTextAlignmentLeft;
        _textLabel.numberOfLines = 2;
        _textLabel.lineBreakMode = NSLineBreakByTruncatingTail;
    }
    return _textLabel;
}

- (UIImageView *)imageView {
    if (!_imageView) {
        _imageView = [[UIImageView alloc] init];
        _imageView.contentMode = UIViewContentModeScaleAspectFill;
        _imageView.layer.masksToBounds = YES;
        _imageView.layer.cornerRadius = 6;
        _imageView.backgroundColor = [UIColor colorWithHexString:@"#6D6F76"];
    }
    return _imageView;
}

- (UIImageView *)videoMarkView {
    if (!_videoMarkView) {
        _videoMarkView = [[UIImageView alloc] init];
        _videoMarkView.image = [GCIMModuleService imageNamed:@"im_icon_video_mark"];
        _videoMarkView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _videoMarkView;
}

- (UIButton *)cancelBtn {
    if (!_cancelBtn) {
        _cancelBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_cancelBtn setTitle:@"取消" forState:UIControlStateNormal];
        [_cancelBtn setTitleColor:GCColor_Text1 forState:UIControlStateNormal];
        _cancelBtn.titleLabel.font = GCFont_Regular(16);
        _cancelBtn.backgroundColor = [UIColor colorWithHexString:@"#F7F7F8"];
        _cancelBtn.layer.cornerRadius = 10.0f;
        _cancelBtn.layer.masksToBounds = YES;
        [_cancelBtn addTarget:self action:@selector(cancelAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _cancelBtn;
}

- (UIButton *)sendBtn {
    if (!_sendBtn) {
        _sendBtn  = [UIButton buttonWithType:UIButtonTypeCustom];
        [_sendBtn setTitle:@"发送" forState:UIControlStateNormal];
        [_sendBtn setTitleColor:UIColor.whiteColor forState:UIControlStateNormal];
        _sendBtn.titleLabel.font = GCFont_Regular(16);
        _sendBtn.backgroundColor = GCColor_Red;
        _sendBtn.layer.cornerRadius = 10.0f;
        _sendBtn.layer.masksToBounds = YES;
        [_sendBtn addTarget:self action:@selector(sendAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _sendBtn;
}

@end
