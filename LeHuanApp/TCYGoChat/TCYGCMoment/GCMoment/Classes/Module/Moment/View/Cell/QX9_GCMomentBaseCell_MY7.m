//
//  GCMomentBaseCell.m
//  GCIM
//
//  Created by HuanZheng on 2022/1/19.
//

#import "QX9_GCMomentBaseCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import "QX9_GCMomentInteractView_MY7.h"
#import "QX9_GCMomentLikeView_MY7.h"
#import "QX9_GCMomentSexAgeView_MY7.h"
#import <SDWebImage/UIImageView+WebCache.h>
#import <GCPublic/GCMomentModuleService.h>
#import <YYCategories/YYCategoriesMacro.h>
#import <YYCategories/NSObject+YYAddForKVO.h>

#import <GCPublic/QX9_GCSignView_MY7.h>
#import <GCPublic/QX9_GCOnlineLabelView_MY7.h>

@interface QX9_GCMomentBaseCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *avatarView;
//昵称
@property (nonatomic, strong) UILabel *nickNameLabel;
//性别年龄
@property (nonatomic, strong) QX9_GCSignView_MY7 *sexAgeView;

@property (nonatomic, strong) UIImageView *vipImgView;
//实名认证标识
@property (nonatomic, strong) UIImageView *realNameView;
//真人认证标识
@property (nonatomic, strong) UIImageView *realPersonView;
// 在线标识
@property (nonatomic ,strong) QX9_GCOnlineLabelView_MY7 *onlineView;

//贵族标识
@property (nonatomic, strong) UIImageView *nobleView;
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
        [self.contentView addSubview:self.avatarView];
        [self.avatarView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.top.mas_equalTo(16);
            make.size.mas_equalTo(CGSizeMake(40, 40));
        }];
        [self.contentView addSubview:self.nickNameLabel];
        [self.nickNameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(16);
            make.left.equalTo(self.avatarView.mas_right).offset(3);
            make.right.mas_lessThanOrEqualTo(-30);
            make.height.mas_equalTo(14);
        }];
        [self.contentView addSubview:self.vipImgView];
        
        [self.vipImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.nickNameLabel.mas_centerY);
            make.left.equalTo(self.nickNameLabel.mas_right).offset(8);
            make.width.equalTo(@(20));
            make.height.mas_equalTo(10);
        }];
        
        
        
        [self.contentView addSubview:self.infosView];
        [self.infosView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.top.equalTo(self.nickNameLabel.mas_bottom).offset(3);
            make.height.mas_equalTo(23);
            make.width.mas_equalTo(120);
        }];
        [self.infosView addSubview:self.sexAgeView];
        [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.size.mas_equalTo(CGSizeMake(32, 14));
            make.centerY.mas_equalTo(0);
            make.left.mas_equalTo(0);
        }];
        [self.infosView addSubview:self.realPersonView];
        [self.realPersonView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(35, 14));
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.sexAgeView.mas_right).offset(4);
        }];
        [self.infosView addSubview:self.realNameView];
        [self.realNameView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(22, 16));
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.sexAgeView.mas_right).offset(43);
        }];

//        [self.infosView addSubview:self.nobleView];
//        [self.nobleView mas_makeConstraints:^(MASConstraintMaker *make) {
//            make.size.mas_equalTo(CGSizeMake(14, 14));
//            make.centerY.mas_equalTo(0);
//            make.left.equalTo(self.sexAgeView.mas_right).offset(69);
//        }];
         
        [self.infosView addSubview:self.onlineView];
        CGFloat onlineH = [self.onlineView height];
        
        [self.onlineView mas_makeConstraints:^(MASConstraintMaker *make) {
            //make.size.mas_equalTo(CGSizeMake(14, 14));
            make.centerY.mas_equalTo(0);
            make.left.equalTo(self.sexAgeView.mas_right).offset(69);
            make.height.equalTo(@(onlineH));
          
        }];

        
        [self.contentView addSubview:self.contentTextLabel];
        [self.contentTextLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.infosView.mas_bottom).offset(7);
        }];
        [self.contentView addSubview:self.bodyView];
        [self.bodyView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.contentTextLabel.mas_bottom).offset(10);
            make.height.mas_greaterThanOrEqualTo(10);
        }];
        [self.contentView addSubview:self.timeLabel];
        [self.timeLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.right.mas_equalTo(-35);
            make.top.equalTo(self.bodyView.mas_bottom).offset(6);
            make.height.mas_equalTo(10);
            make.bottom.mas_equalTo(-55);
        }];
        [self.contentView addSubview:self.interactView];
        [self.interactView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.nickNameLabel.mas_left).offset(0);
            make.top.equalTo(self.timeLabel.mas_bottom).offset(12);
            make.width.mas_equalTo(171);
            make.height.mas_equalTo(22);
        }];
        [self.contentView addSubview:self.likeView];
        [self.likeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.mas_equalTo(-16);
            make.bottom.mas_equalTo(-19);
            make.size.mas_equalTo(CGSizeMake(58, 26));
        }];
        [self.contentView addSubview:self.lineView];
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
    self.nickNameLabel.textColor = item.showRedName ? GCColor_Red : GCColor_Text3;
    self.contentTextLabel.text = item.textContent;
    self.timeLabel.text = item.publishTime;
    self.likeView.hidden = !item.showLikeView;
    self.likeView.isLiked = item.isLiked;
    self.lineView.hidden = !item.isShowLine;
    [self.praiseView reloadWithViewModel:item.praiseModel];
    [self.commentView reloadWithViewModel:item.commentModel];
    [self.forwardView reloadWithViewModel:item.forwardModel];
    
    if(GCHasShareOperation == 1){
        self.forwardView.hidden = NO;
    }else{
        self.forwardView.hidden = YES;
    }
    
    GCSignViewType ageType = item.isMale ? GCSignViewTypeAgeMale : GCSignViewTypeAgeFemale;
    [self.sexAgeView setDataWithType:ageType level:item.age iconUrl:@""];
    
    self.realPersonView.hidden = !item.passRealPerson;
    self.realNameView.hidden = !item.passRealName;
   // self.nobleView.hidden = item.nobleIconUrl.length == 0;
    //self.nobleView.hidden = YES;
    self.vipImgView.hidden = !item.showRedName;
    if (item.passRealName) {
        CGFloat realNameLeft = 4;
        if (item.passRealPerson) {
            realNameLeft = 43;
        }
        [self.realNameView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexAgeView.mas_right).offset(realNameLeft);
        }];
    }
//    if (item.nobleIconUrl.length > 0) {
//        CGFloat nobleLeft = 4;
//        if (item.passRealPerson) {
//            nobleLeft += 39;
//        }
//        if (item.passRealName) {
//            nobleLeft += 26;
//        }
//        [self.nobleView mas_updateConstraints:^(MASConstraintMaker *make) {
//            make.left.equalTo(self.sexAgeView.mas_right).offset(nobleLeft);
//        }];
//        [self.nobleView sd_setImageWithURL:[NSURL URLWithString:item.nobleIconUrl] placeholderImage:PlaceholderImage_Default];
//    }
    
    BOOL hasOnlineView = YES;
    
    if(hasOnlineView){
        CGFloat nobleLeft = 4;
        if (item.passRealPerson) {
            nobleLeft += 39;
        }
        if (item.passRealName) {
            nobleLeft += 26;
        }
        
        if(item.onlineItem){
            //[self.onlineView reloadWithOnlineTime:item.onlineItem.timestamp serverTime:item.onlineItem.serverTimestamp];
            
            [self.onlineView reloadWithOnlineItem:item.onlineItem];
        }else{
            [self.onlineView reloadWithText:@"离线" online:NO];
        }
        
        [self.onlineView mas_updateConstraints:^(MASConstraintMaker *make) {
            make.left.equalTo(self.sexAgeView.mas_right).offset(nobleLeft);
           // make.width.equalTo(@(width));
        }];
        self.onlineView.hidden = (item.cellLocation == GCMomentListCellLocation_Detail || item.cellLocation == GCMomentListCellLocation_OtherUser);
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

- (UIImageView *)avatarView {
    if (!_avatarView) {
        _avatarView = [[UIImageView alloc] init];
        _avatarView.layer.masksToBounds = YES;
        _avatarView.layer.cornerRadius = 20.f;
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
        _nickNameLabel.font = GCFont_Regular(12);
        _nickNameLabel.textColor = GCColor_Text3;
        _nickNameLabel.textAlignment = NSTextAlignmentLeft;
        _nickNameLabel.userInteractionEnabled = YES;
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(avatarClickAction)];
        [_nickNameLabel addGestureRecognizer:tapGesture];
    }
    return _nickNameLabel;
}

- (QX9_GCSignView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSignView_MY7 alloc] init];
    }
    return _sexAgeView;
}

- (UIImageView *)vipImgView
{
    if(!_vipImgView){
        _vipImgView = UIImageView.new;
        _vipImgView.image = [GCMineModuleService imageNamed:@"vip_label_title"];
    }
    return _vipImgView;
}

- (UIImageView *)realNameView {
    if (!_realNameView) {
        _realNameView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 22, 14)];
        _realNameView.image = [GCMomentModuleService imageNamed:@"moment_icon_realname"];
        _realNameView.contentMode = UIViewContentModeCenter;
        _realNameView.layer.masksToBounds = YES;
    }
    return _realNameView;
}

- (UIImageView *)realPersonView {
    if (!_realPersonView) {
        _realPersonView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 35, 14)];
        _realPersonView.image = [GCMomentModuleService imageNamed:@"moment_icon_realperson"];
    }
    return _realPersonView;
}

- (QX9_GCOnlineLabelView_MY7 *)onlineView
{
    if(!_onlineView){
        _onlineView = [[QX9_GCOnlineLabelView_MY7 alloc] initWithFontSize:10 style:GCOnlineLabelViewStyle_Block];
    }
    return _onlineView;
}

- (UIImageView *)nobleView {
    if (!_nobleView) {
        _nobleView = [[UIImageView alloc] initWithFrame:CGRectMake(0, 0, 14, 14)];
        _nobleView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _nobleView;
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
        _contentTextLabel.font = GCFont_Regular(14);
        _contentTextLabel.textColor = GCColor_Text1;
        _contentTextLabel.textAlignment = NSTextAlignmentLeft;
        _contentTextLabel.numberOfLines = 0;
    }
    return _contentTextLabel;
}

- (UILabel *)timeLabel {
    if (!_timeLabel) {
        _timeLabel = [[UILabel alloc] init];
        _timeLabel.font = GCFont_Regular(10);
        _timeLabel.textColor = GCColor_Text4;
        _timeLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _timeLabel;
}

- (UIStackView *)interactView {
    if (!_interactView) {
        _interactView = [[UIStackView alloc] initWithArrangedSubviews:@[self.praiseView, self.commentView, self.forwardView]];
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
        _lineView.backgroundColor  = [UIColor colorWithHexString:@"#2F2F31" alpha:0.02];
    }
    return _lineView;
}

@end
