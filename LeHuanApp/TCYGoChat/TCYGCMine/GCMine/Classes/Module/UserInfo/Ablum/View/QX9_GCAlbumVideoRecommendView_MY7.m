//
//  GCAlbumVideoRecommendView.m
//  GCMine
//
//  Created by HuanZheng on 2022/7/8.
//

#import "QX9_GCAlbumVideoRecommendView_MY7.h"
#import <GCPublic/GCPublic.h>

@interface QX9_GCAlbumVideoRecommendView_MY7()
/// 封面
@property (nonatomic, strong) UIImageView *coverView;
/// 视频
@property (nonatomic, strong) UIImageView *videoView;
//标题
@property (nonatomic, strong) UILabel *titleLab;
//按钮
@property (nonatomic, strong) UIButton *submitBtn;
//状态
@property (nonatomic, strong) UILabel *statusLab;
@end

@implementation QX9_GCAlbumVideoRecommendView_MY7

- (instancetype)initWithFrame:(CGRect)frame {
    self = [super initWithFrame:frame];
    if (self) {
        [self addSubview:self.titleLab];
        [self.titleLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(0);
            make.left.mas_equalTo(16);
        }];
        [self addSubview:self.coverView];
        [self.coverView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(66);
            make.top.equalTo(self.titleLab.mas_bottom).offset(12);
            make.left.mas_equalTo(16);
            make.bottom.mas_equalTo(0);
        }];
        [self addSubview:self.videoView];
        [self.videoView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(66);
            make.top.equalTo(self.titleLab.mas_bottom).offset(12);
            make.left.equalTo(self.coverView.mas_right).offset(6);
        }];
        [self addSubview:self.submitBtn];
        [self.submitBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(64, 26));
            make.centerY.equalTo(self.coverView.mas_centerY);
            make.right.mas_equalTo(-16);
        }];
        [self addSubview:self.statusLab];
        [self.statusLab mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(40, 26));
            make.centerY.equalTo(self.coverView.mas_centerY);
            make.right.mas_equalTo(-16);
        }];
    }
    return self;
}

/// 刷新数据
- (void)reloadWithCover:(NSString *)cover videoFirstFrame:(NSString *)videoFirstFrame underReview:(BOOL)underReview {
    [self.coverView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(cover)] placeholderImage:PlaceholderImage_Default];
    [self.videoView sd_setImageWithURL:[NSURL URLWithString:NoneNullString(videoFirstFrame)] placeholderImage:PlaceholderImage_Default];
    self.submitBtn.hidden = underReview;
    self.statusLab.hidden = !underReview;
}

#pragma mark - Action

- (void)submitBtnClickAction {
    !self.didClickHandler ?: self.didClickHandler(GCAlbumVideoRecommendViewActionTypeReSubmit);
}

- (void)coverClickAction {
    !self.didClickHandler ?: self.didClickHandler(GCAlbumVideoRecommendViewActionTypeCover);
}

- (void)videoClickAction {
    !self.didClickHandler ?: self.didClickHandler(GCAlbumVideoRecommendViewActionTypeVideo);
}

#pragma mark - Getter

- (UIImageView *)coverView {
    if (!_coverView) {
        _coverView = [[UIImageView alloc] init];
        _coverView.contentMode = UIViewContentModeScaleAspectFill;
        _coverView.layer.masksToBounds = YES;
        _coverView.layer.cornerRadius = 8.f;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(coverClickAction)];
        [_coverView addGestureRecognizer:tapGesture];
        _coverView.userInteractionEnabled = YES;
    }
    return _coverView;
}

- (UIImageView *)videoView {
    if (!_videoView) {
        _videoView = [[UIImageView alloc] init];
        _videoView.contentMode = UIViewContentModeScaleAspectFill;
        _videoView.layer.masksToBounds = YES;
        _videoView.layer.cornerRadius = 8.f;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(videoClickAction)];
        [_videoView addGestureRecognizer:tapGesture];
        _videoView.userInteractionEnabled = YES;
        UIImageView *markView = [[UIImageView alloc] initWithImage:[GCMineModuleService imageNamed:@"mine_album_video_mark"]];
        [_videoView addSubview:markView];
        [markView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.width.height.mas_equalTo(20);
            make.centerY.mas_equalTo(0);
            make.centerX.mas_equalTo(0);
        }];
    }
    return _videoView;
}

- (UILabel *)titleLab {
    if (!_titleLab) {
        _titleLab = [[UILabel alloc] init];
        _titleLab.font = GCFont_Semibold(14);
        _titleLab.textColor = GCColor_Text1;
        _titleLab.textAlignment = NSTextAlignmentLeft;
        _titleLab.text = @"推荐视频及封面";
    }
    return _titleLab;
}

- (UIButton *)submitBtn {
    if (!_submitBtn) {
        _submitBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_submitBtn setTitle:@"重新上传" forState:UIControlStateNormal];
        [_submitBtn setTitleColor:GCColor_Red forState:UIControlStateNormal];
        _submitBtn.titleLabel.font = GCFont_Regular(12);
        _submitBtn.backgroundColor = GCColorFromStringA(@"#F53A67", 0.05);
        _submitBtn.layer.cornerRadius = 13.0f;
        _submitBtn.layer.cornerRadius = 8.f;
        [_submitBtn addTarget:self action:@selector(submitBtnClickAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _submitBtn;
}

- (UILabel *)statusLab {
    if (!_statusLab) {
        _statusLab = [[UILabel alloc] init];
        _statusLab.font = GCFont_Regular(12);
        _statusLab.textColor = GCColor_Text4;
        _statusLab.textAlignment = NSTextAlignmentRight;
        _statusLab.text = @"审核中";
    }
    return _statusLab;
}

@end
