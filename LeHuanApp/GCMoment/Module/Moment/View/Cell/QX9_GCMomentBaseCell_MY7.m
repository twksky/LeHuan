//
//  GCMomentBaseCell.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentBaseCell_MY7.h"
#import "GCPublic.h"xr
#import "QX9_GCMomentInteractView_MY7.h"
#import "QX9_GCMomentLikeView_MY7.h"
#import "QX9_GCMomentSexAgeView_MY7.h"
#import <SDWebImage/UIImageView+WebCache.h>
#import "GCMomentModuleService.h"
#import "YYCategoriesMacro.h"
#import <YYCategories/NSObject+YYAddForKVO.h>

@interface QX9_GCMomentBaseCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//昵称
@property (nonatomic, strong) UILabel *nickNameLabel;

//实名认证标识
@property (nonatomic, strong) UIImageView *realNameView;
//真人认证标识
@property (nonatomic, strong) UIImageView *realPersonView;
//各种标识布局
@property (nonatomic, strong) UIView *infosView;
//文本
@property (nonatomic, strong) UILabel *contentTextLabel;
//时间显示
@property (nonatomic, strong) UILabel *timeLabel;
//点赞
@property (nonatomic, strong) QX9_GCMomentInteractView_MY7 *praiseView;
//评论
@property (nonatomic, strong) QX9_GCMomentInteractView_MY7 *commentView;
//转发
@property (nonatomic, strong) QX9_GCMomentInteractView_MY7 *forwardView;
//社区交互区
@property (nonatomic, strong) UIStackView *interactView;
//心动
@property (nonatomic, strong) QX9_GCMomentLikeView_MY7 *likeView;
//分割线
@property (nonatomic, strong) UIView *lineView;



@end

@implementation QX9_GCMomentBaseCell_MY7

- (void)dealloc {
    [self.item removeObserverBlocks];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        
        self.backgroundColor = [UIColor clearColor];
        self.contentView.backgroundColor = [UIColor clearColor];
        
        
        [self.contentView addSubview:self.cornerView];
        
        UIView *cornerView = self.cornerView;
        CGFloat corOffsetX = 0;
        
       // GCViewRadius(self.cornerView, 10);
        
        [self.cornerView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.offset(0);
            make.left.offset(corOffsetX);
            make.right.offset(-corOffsetX);
            make.bottom.offset(-0);
        }];
        
        [cornerView addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.mas_equalTo(16);
            make.size.mas_equalTo(CGSizeMake(40, 40));
        }];
        [cornerView addSubview:self.nickNameLabel];
        [self.nickNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(16);
            make.left.equalTo(self.avatarView.mas_right).offset(3);
            make.right.mas_lessThanOrEqualTo(-30);
            make.height.mas_equalTo(14);
        }];
        
        [cornerView addSubview:self.infosView];
        [self.infosView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.top.equalTo(self.nickNameLabel.mas_bottom).offset(3);
            make.height.mas_equalTo(23);
            make.width.mas_equalTo(120);
        }];
        [self.infosView addSubview:self.realPersonView];
        [self.realPersonView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(28, 12));
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(0);
        }];
        [self.infosView addSubview:self.realNameView];
        [self.realNameView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(35, 12));
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.realPersonView.mas_right).offset(2);
        }];

        
        [cornerView addSubview:self.contentTextLabel];
        [self.contentTextLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.infosView.mas_bottom).offset(7);
        }];
        [cornerView addSubview:self.bodyView];
        [self.bodyView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.contentTextLabel.mas_bottom).offset(10);
            make.height.mas_greaterThanOrEqualTo(10);
        }];
        [cornerView addSubview:self.timeLabel];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.bodyView.mas_bottom).offset(6);
            make.height.mas_equalTo(10);
            make.bottom.mas_equalTo(-55);
        }];
        
        [cornerView addSubview:self.forwardView];
        [self.forwardView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.top.equalTo(self.timeLabel.mas_bottom).offset(12);
            make.width.mas_equalTo(53);
            make.height.mas_equalTo(22);
        }];
        
        
        [cornerView addSubview:self.interactView];
        CGFloat interactViewWidth = 114;
        //self.interactView.backgroundColor = [UIColor redColor];
        
        [self.interactView mas_makeConstraints:^(MASConstraintMaker *make) {
           // make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.equalTo(self.contentView.mas_right).offset(-10);
            make.top.equalTo(self.timeLabel.mas_bottom).offset(12);
           // make.width.mas_equalTo(171);
            make.width.mas_equalTo(interactViewWidth);
            make.height.mas_equalTo(22);
        }];
        
        [cornerView addSubview:self.likeView];
        [self.likeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-13);
           // make.bottom.mas_equalTo(-19);
            make.centerY.equalTo(self.nickNameLabel.mas_centerY);
            make.size.mas_equalTo(CGSizeMake(74, 26));
        }];
        self.likeView.layer.cornerRadius = 13;
        self.likeView.layer.masksToBounds = YES;
        
        
        [cornerView addSubview:self.lineView];
        self.lineView.hidden = YES;
        [self.lineView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.right.mas_equalTo(-16);
            make.height.mas_equalTo(3);
            make.bottom.mas_equalTo(0);
        }];
        
        
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(contentClickAction)];
        [self.contentView addGestureRecognizer:tap];
    }
    return self;
}

/// 通过item加载cell
- (void)reloadWithItem:(GCMomentBaseCellItem *)item {
    [self.item removeObserverBlocks];
    _item = item;
    item.cell = self;
    if (item.avatarUrl.length) {
        [self.avatarView sd_setImageWithURL:[NSURL URLWithString:item.avatarUrl] placeholderImage:PlaceholderImage_UserAvatar];
    } else {
        self.avatarView.image = PlaceholderImage_UserAvatar;
    }
    self.nickNameLabel.text = item.nickName;
    self.nickNameLabel.textColor = item.showRedName ? GCColor_Red : Color(@"#1B1B1B");
    self.contentTextLabel.text = item.textContent;
    self.timeLabel.text = item.publishTime;
    self.likeView.hidden = !item.showLikeView;
    self.likeView.isLiked = item.isLiked;
    //self.lineView.hidden = !item.isShowLine;
    [self.praiseView reloadWithViewModel:item.praiseModel];
    [self.commentView reloadWithViewModel:item.commentModel];
    [self.forwardView reloadWithViewModel:item.forwardModel];
    
    self.forwardView.hidden = YES;
    
    self.realPersonView.hidden = !item.passRealPerson;
    self.realNameView.hidden = !item.passRealName;
    if (item.passRealName) {
        CGFloat realNameLeft = 4;
        if (item.passRealPerson) {
            realNameLeft = 30;
        }
        [self.realNameView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.realPersonView.mas_right).offset(2);
        }];
    }

    if (item.textContent.length) {
        [self.bodyView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.contentTextLabel.mas_bottom).offset(7);
            make.height.mas_greaterThanOrEqualTo(10);
        }];
    } else {
        [self.bodyView mas_remakeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.infosView.mas_bottom).offset(7);
            make.height.mas_greaterThanOrEqualTo(10);
        }];
    }
    [self bindKeyData];
}

/// 关键数据绑定
- (void)bindKeyData {
    @weakify(self);
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, isPraised) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self.praiseView reloadWithViewModel:self.item.praiseModel];
    }];
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, praiseNum) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self.praiseView reloadWithViewModel:self.item.praiseModel];
    }];
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, commentNum) block:^(id  _Nonnull obj, id  _Nonnull oldVal, id  _Nonnull newVal) {
        @strongify(self);
        [self.commentView reloadWithViewModel:self.item.commentModel]; 
    }];
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, isLiked) block:^(id  _Nonnull obj, id  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        @strongify(self);
        self.likeView.isLiked = newVal.boolValue;
    }];
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, nickName) block:^(id  _Nonnull obj, id  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        @strongify(self);
        self.nickNameLabel.text = self.item.nickName;
    }];
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, avatarUrl) block:^(id  _Nonnull obj, id  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        @strongify(self);
        if (self.item.avatarUrl.length) {
            [self.avatarView sd_setImageWithURL:[NSURL URLWithString:self.item.avatarUrl] placeholderImage:PlaceholderImage_UserAvatar];
        } else {
            self.avatarView.image = PlaceholderImage_UserAvatar;
        }
    }];
}

/// 头像点击事件
- (void)avatarClickAction {
    !self.item.avatarClickHandler ?: self.item.avatarClickHandler(self.item);
}

/// 内容点击事件
- (void)contentClickAction {
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}

#pragma mark - Getter

- (UIView *)cornerView
{
    if (!_cornerView) {
        _cornerView = UIView.new;
        _cornerView.backgroundColor = UIColor.clearColor;
    }
    return _cornerView;
}

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 6.0f;
        _avatarView.contentMode = UIViewContentModeScaleAspectFill;
        _avatarView.userInteractionEnabled = YES;
        UITapGestureRecognizer *tap = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarClickAction)];
        [_avatarView addGestureRecognizer:tap];
    }
    return _avatarView;
}

- (UILabel *)nickNameLabel {
    if (!_nickNameLabel) {
        _nickNameLabel = [[UILabel alloc] init];
        //_nickNameLabel.font = Fnt(12);
        _nickNameLabel.font = Fnt(12);
       // _nickNameLabel.textColor = GCColor_Text3;
        _nickNameLabel.textAlignment = NSTextAlignmentLeft;
        _nickNameLabel.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarClickAction)];
        [_nickNameLabel addGestureRecognizer:tapGesture];
    }
    return _nickNameLabel;
}

- (UIImageView *)realNameView {
    if (!_realNameView) {
        _realNameView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 35, 12)];
        _realNameView.image = [UIImage imageNamed:@"icon_label_realname"];
        _realNameView.contentMode = UIViewContentModeCenter;
        _realNameView.layer.masksToBounds = YES;
    }
    return _realNameView;
}

- (UIImageView *)realPersonView {
    if (!_realPersonView) {
        _realPersonView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 28, 12)];
        _realPersonView.image = [UIImage imageNamed:@"icon_label_real"];
    }
    return _realPersonView;
}

- (UIView *)infosView {
    if (!_infosView) {
        _infosView = [[UIView alloc] init];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarClickAction)];
        [_infosView addGestureRecognizer:tapGesture];
    }
    return _infosView;
}

- (UILabel *)contentTextLabel {
    if (!_contentTextLabel) {
        _contentTextLabel = [[UILabel alloc] init];
        _contentTextLabel.font = Fnt(14);
        _contentTextLabel.textColor = GCColor_Text1;
        _contentTextLabel.textAlignment = NSTextAlignmentLeft;
        _contentTextLabel.numberOfLines = 0;
    }
    return _contentTextLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font = Fnt(10);
        _timeLabel.textColor = GCColor_Text4;
        _timeLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _timeLabel;
}

- (UIStackView *)interactView {
    if (!_interactView) {
        _interactView = [[UIStackView alloc] initWithArrangedSubviews:@[self.commentView, self.praiseView]];
        _interactView.alignment = UIStackViewAlignmentCenter;
        _interactView.distribution = UIStackViewDistributionEqualSpacing;
        _interactView.axis = UILayoutConstraintAxisHorizontal;
        _interactView.spacing = 8;
    }
    return _interactView;
}

- (QX9_GCMomentInteractView_MY7 *)praiseView {
    if (!_praiseView) {
        _praiseView = [[QX9_GCMomentInteractView_MY7 alloc] initWithFrame:CGRectMake(0, 0, 53, 22)];
    }
    return _praiseView;
}

- (QX9_GCMomentInteractView_MY7 *)commentView {
    if (!_commentView) {
        _commentView = [[QX9_GCMomentInteractView_MY7 alloc] initWithFrame:CGRectMake(0, 0, 53, 22)];
    }
    return _commentView;
}

- (QX9_GCMomentInteractView_MY7 *)forwardView {
    if (!_forwardView) {
        _forwardView = [[QX9_GCMomentInteractView_MY7 alloc] initWithFrame:CGRectMake(0, 0, 53, 22)];
    }
    return _forwardView;
}

- (QX9_GCMomentLikeView_MY7 *)likeView {
    if (!_likeView) {
        _likeView = [[QX9_GCMomentLikeView_MY7 alloc] init];
        @weakify(self);
        _likeView.clickHandler = ^{
            @strongify(self);
            !self.item.likeClickHandler ?: self.item.likeClickHandler(self.item);
        };
    }
    return _likeView;
}

- (UIView *)bodyView {
    if (!_bodyView) {
        _bodyView = [[UIView alloc] init];
    }
    return _bodyView;
}

- (UIView *)lineView {
    if (!_lineView) {
        _lineView = [[UIView alloc] init];
        _lineView.backgroundColor  = Color(@"#2F2F31,0.02");
    }
    return _lineView;
}


- (UIView *)getTopLikeView
{
    return self.likeView;
}
@end
