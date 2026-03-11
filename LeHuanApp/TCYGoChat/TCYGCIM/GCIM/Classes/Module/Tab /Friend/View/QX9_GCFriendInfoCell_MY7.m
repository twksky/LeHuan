//
//  GCFriendInfoCell.m
//  AFBrowser
//
//  Created by HuanZheng on 2022/1/14.
//

#import "QX9_GCFriendInfoCell_MY7.h"
#import <GCPublic/GCPublic.h>
#import <SDWebImage/UIImageView+WebCache.h>
#import "QX9_GCSexAgeTagView_MY7.h"
#import <GCPublic/GCIMModuleService.h>
#import <GCPublic/UIButton+Extension.h>
#import "QX9_GCFriendInfoAudioView_MY7.h"
#import <YYCategories/YYCategoriesMacro.h>
#import <YYCategories/NSObject+YYAddForKVO.h>
#import "MWCache+MemoryAndDisk.h"
#import "TCYGCGlobalConfigModel.h"

@interface QX9_GCFriendInfoCell_MY7 ()
//头像
@property (nonatomic, strong) UIImageView *iconView;
//名字
@property (nonatomic, strong) UILabel *nameLabel;
//性别+年龄
@property (nonatomic, strong) QX9_GCSexAgeTagView_MY7 *sexAgeView;
//音频
@property (nonatomic, strong) QX9_GCFriendInfoAudioView_MY7 *audioView;
//好友标识
@property (nonatomic, strong) UILabel *friendTagLabel;
//亲密度
@property (nonatomic, strong) UILabel *closeValue;
//亲密度icon
@property (nonatomic, strong) UIImageView *closeIconView;
//关注按钮
@property (nonatomic, strong) UIButton *attentionBtn;
//家族标识
@property (nonatomic, strong) UIButton *familymarkBtn;
// 离线、在线标识
@property (nonatomic, strong) UIImageView *onlineImg;



@end

@implementation QX9_GCFriendInfoCell_MY7

- (void)dealloc {
    [self.item removeObserverBlocks];
}

- (instancetype)initWithStyle:(UITableViewCellStyle)style reuseIdentifier:(NSString *)reuseIdentifier {
    self = [super initWithStyle:style reuseIdentifier:reuseIdentifier];
    if (self) {
        self.selectionStyle = UITableViewCellSelectionStyleNone;
        [self.contentView addSubview:self.iconView];
        [self.iconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.left.mas_equalTo(16);
            make.top.mas_equalTo(9);
            make.bottom.mas_equalTo(-9);
            make.size.mas_equalTo(CGSizeMake(50, 50));
        }];
        [self.iconView addSubview:self.familymarkBtn];
        
 
        
        [self.familymarkBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.right.bottom.equalTo(self.iconView);
            make.width.mas_equalTo(40);
            make.height.mas_equalTo(12);
        }];
        [self.contentView addSubview:self.nameLabel];
        [self.nameLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.top.mas_equalTo(12);
            make.left.equalTo(self.iconView.mas_right).offset(12);
            make.right.mas_equalTo(-50);
            make.height.mas_equalTo(22);
        }];
        [self.contentView addSubview:self.sexAgeView];
        [self.sexAgeView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.mas_equalTo(-12);
            make.left.equalTo(self.iconView.mas_right).offset(12);
            make.size.mas_equalTo(CGSizeMake(27, 14));
        }];
        [self.contentView addSubview:self.audioView];
        [self.audioView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
            make.left.equalTo(self.sexAgeView.mas_right).offset(3);
            make.size.mas_equalTo(CGSizeMake(38, 14));
        }];
        [self.contentView addSubview:self.friendTagLabel];
        [self.friendTagLabel mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.equalTo(self.sexAgeView.mas_centerY);
            make.left.equalTo(self.sexAgeView.mas_right).offset(44);
            make.size.mas_equalTo(CGSizeMake(28, 14));
        }];
        [self.contentView addSubview:self.closeValue];
        [self.closeValue mas_makeConstraints:^(MASConstraintMaker *make) {
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-16);
        }];
        [self.contentView addSubview:self.closeIconView];
        [self.closeIconView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(16, 16));
            make.centerY.mas_equalTo(0);
            make.right.equalTo(self.closeValue.mas_left).offset(0);
        }];
        [self.contentView addSubview:self.attentionBtn];
        [self.attentionBtn mas_makeConstraints:^(MASConstraintMaker *make) {
            make.size.mas_equalTo(CGSizeMake(56, 26));
            make.centerY.mas_equalTo(0);
            make.right.mas_equalTo(-16);
        }];
        UILongPressGestureRecognizer *longGesture = [[UILongPressGestureRecognizer alloc] initWithTarget:self action:@selector(longPressAction:)];
        [self.contentView addGestureRecognizer:longGesture];
        UITapGestureRecognizer *tapGesture = [[UITapGestureRecognizer alloc] initWithTarget:self action:@selector(tapAction)];
        [self.contentView addGestureRecognizer:tapGesture];
        
        [self.onlineImg mas_makeConstraints:^(MASConstraintMaker *make) {
            make.bottom.equalTo(self.iconView.mas_bottom);
            make.right.equalTo(self.iconView.mas_right);
            make.height.width.equalTo(@(12));
        }];
    }
    return self;
}

/// 通过item刷新cell
/// @param item item
- (void)reloadCellWithItem:(QX9_GCFriendInfoCellItem_MY7 *)item {
    _item = item;
    if (item.iconUrl.length) {
        [self.iconView sd_setImageWithURL:[NSURL URLWithString:[item.iconUrl gc_imageUrlWithQuality:20]] placeholderImage:PlaceholderImage_UserAvatar];
    } else {
        self.iconView.image = PlaceholderImage_UserAvatar;
    }
    self.nameLabel.text = item.name;
    self.nameLabel.textColor = item.showRedName ? GCColor_Red : GCColor_Text1;
    self.closeValue.hidden = !item.showCloseValue;
   // self.closeValue.text = [NSString stringWithFormat:@"%.f", floorf([item.closeValue floatValue])];
    self.closeValue.text = [NSString stringWithFormat:@"Lv.%@",@(item.closeLevel).stringValue];
    self.closeIconView.hidden = !item.showCloseIcon;
    self.attentionBtn.hidden = !item.showAttentionBtn;
    self.friendTagLabel.hidden = !item.isFriend;
    GCSexTagType sexType = item.isMan ? GCSexTagTypeMale : GCSexTagTypeFemale;
    [self.sexAgeView reloadViewWithSexType:sexType age:item.age];
    self.sexAgeView.hidden = item.hideSexAgeView;
    self.audioView.hidden = item.audioItem ? NO : YES;
    self.familymarkBtn.hidden = !item.isMyFamily;
    CGFloat left = 44;
    if (self.audioView.hidden) {
        left = 3;
    } else {
        [self.audioView setPlayState:item.isPlaying duration:@(item.audioItem.duration).stringValue];
    }
    [self.friendTagLabel mas_updateConstraints:^(MASConstraintMaker *make) {
        make.left.equalTo(self.sexAgeView.mas_right).offset(left);
    }];
    @weakify(self);
    item.audioStateChangeHandler = ^(BOOL isPlaying) {
        @strongify(self);
        [self.audioView setPlayState:isPlaying duration:@(self.item.audioItem.duration).stringValue];
    };
    [self bindKeyData];
    //更新在线状态
    [self updateOnlineView];
}

/// 局部控件绑定数据
- (void)bindKeyData {
    [self.item removeObserverBlocks];
    @weakify(self);
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, showAttentionBtn) block:^(id  _Nonnull obj, NSNumber*  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        @strongify(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            self.attentionBtn.hidden = !newVal.boolValue;
        });
    }];
    [self.item addObserverBlockForKeyPath:GCKeyPath(self.item, isFriend) block:^(id  _Nonnull obj, NSNumber*  _Nonnull oldVal, NSNumber*  _Nonnull newVal) {
        @strongify(self);
        dispatch_async(dispatch_get_main_queue(), ^{
            self.friendTagLabel.hidden = !newVal.boolValue;
        });
    }];
}

/// 长按事件
- (void)longPressAction:(UILongPressGestureRecognizer *)sender {
    if (sender.state == UIGestureRecognizerStateBegan) {
        self.contentView.backgroundColor = [UIColor colorWithHexString:@"#DBDBDD"];
        dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
            self.contentView.backgroundColor = UIColor.clearColor;
        });
        !self.item.longPressHanlder ?: self.item.longPressHanlder(self.item);
    }
}

/// 点击事件
- (void)tapAction {
    self.contentView.backgroundColor = [UIColor colorWithHexString:@"#DBDBDD"];
    dispatch_after(dispatch_time(DISPATCH_TIME_NOW, (int64_t)(0.3 * NSEC_PER_SEC)), dispatch_get_main_queue(), ^{
        self.contentView.backgroundColor = UIColor.clearColor;
    });
    !self.item.didSelectHandler ?: self.item.didSelectHandler(self.item);
}

/// 关注事件
- (void)attentionAction {
    !self.item.attentionHanlder ?: self.item.attentionHanlder(self.item);
}

- (void)updateOnlineView
{
    BOOL isShowOnline = YES;
    
    if(self.item.itemId == MWCache.globalConfig.helper.userId || self.item.itemId == MWCache.globalConfig.secretary.userId){
        isShowOnline = NO;
    }
    
    if(isShowOnline){
        self.onlineImg.hidden = NO;
        BOOL online = NO;
        if(self.item.onlineItem){
            online = [self.item.onlineItem isOnline];
        }
        if(online){
            self.onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
        }else{
            self.onlineImg.backgroundColor = [UIColor colorWithHexString:@"8e8988"];
        }
        self.onlineImg.hidden = !online;
    }else{
        self.onlineImg.hidden = YES;
    }
}

#pragma mark -Getter

- (UIImageView *)iconView {
    if (!_iconView) {
        _iconView = [[UIImageView alloc] init];
        _iconView.layer.masksToBounds = YES;
        _iconView.layer.cornerRadius = 8.f;
        _iconView.contentMode = UIViewContentModeScaleAspectFill;
    }
    return _iconView;
}

- (UILabel *)nameLabel {
    if (!_nameLabel) {
        _nameLabel = [[UILabel alloc] init];
        _nameLabel.font = GCFont_Regular(14);
        _nameLabel.textColor = GCColor_Text1;
        _nameLabel.textAlignment = NSTextAlignmentLeft;
    }
    return _nameLabel;
}

- (QX9_GCSexAgeTagView_MY7 *)sexAgeView {
    if (!_sexAgeView) {
        _sexAgeView = [[QX9_GCSexAgeTagView_MY7 alloc] initWithFrame:CGRectZero];
    }
    return _sexAgeView;
}

- (QX9_GCFriendInfoAudioView_MY7 *)audioView {
    if (!_audioView) {
        _audioView = [[QX9_GCFriendInfoAudioView_MY7 alloc] init];
        _audioView.layer.masksToBounds = YES;
        _audioView.layer.cornerRadius = 7;
        @weakify(self);
        _audioView.tapActionHandler = ^{
            @strongify(self);
            [self.item changePlayState];
        };
    }
    return _audioView;
}

- (UILabel *)friendTagLabel {
    if (!_friendTagLabel) {
        _friendTagLabel = [[UILabel alloc] init];
        _friendTagLabel.backgroundColor = [UIColor colorWithHexString:@"#DBDBDD"];
        _friendTagLabel.font = GCFont_Medium(8);
        _friendTagLabel.textColor = UIColor.whiteColor;
        _friendTagLabel.textAlignment = NSTextAlignmentCenter;
        _friendTagLabel.layer.masksToBounds = YES;
        _friendTagLabel.layer.cornerRadius = 6.f;
        _friendTagLabel.text = @"好友";
    }
    return _friendTagLabel;
}

- (UILabel *)closeValue {
    if (!_closeValue) {
        _closeValue = [[UILabel alloc] init];
        _closeValue.font = GCFont_Regular(11);
        _closeValue.textColor = [UIColor colorWithHexString:@"#F53A67"];
        _closeValue.textAlignment = NSTextAlignmentRight;
    }
    return _closeValue;
}

- (UIImageView *)closeIconView {
    if (!_closeIconView) {
        _closeIconView = [[UIImageView alloc] init];
        _closeIconView.image = [GCIMModuleService imageNamed:@"im_icon_redheart_16"];
    }
    return _closeIconView;
}

- (UIButton *)attentionBtn {
    if (!_attentionBtn) {
        _attentionBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        [_attentionBtn setTitle:@"关注" forState:UIControlStateNormal];
        [_attentionBtn setImage:[GCIMModuleService imageNamed:@"friend_icon_add"] forState:UIControlStateNormal];
        [_attentionBtn setTitleColor:[UIColor colorWithHexString:@"#F53A67"] forState:UIControlStateNormal];
        _attentionBtn.titleLabel.font = GCFont_Medium(12);
        _attentionBtn.backgroundColor = UIColor.clearColor;
        _attentionBtn.layer.cornerRadius = 13.f;
        _attentionBtn.layer.borderColor = [UIColor colorWithHexString:@"#F53A67"].CGColor;
        _attentionBtn.layer.borderWidth = 0.5;
        [_attentionBtn layoutButtonWithEdgeInsetsStyle:GCButtonEdgeInsetsStyleLeft imageTitleSpace:3];
        [_attentionBtn addTarget:self action:@selector(attentionAction) forControlEvents:UIControlEventTouchUpInside];
    }
    return _attentionBtn;
}

- (UIButton *)familymarkBtn {
    if (!_familymarkBtn) {
        _familymarkBtn = [UIButton buttonWithType:UIButtonTypeCustom];
        _familymarkBtn.titleLabel.font = GCFont_Semibold(9);
        NSArray *colors = @[GCColorFromStringA(@"#7B3AF6", 1.0),GCColorFromStringA(@"#C882FF", 0.9)];
        UIImage *img = [UIImage mwui_imageWithGradientColors:colors type:MWUIImageGradientTypeHorizontal locations:nil size:CGSizeMake(40, 12) cornerRadiusArray:@[@6,@0,@8,@0]];
        [_familymarkBtn setBackgroundImage:img forState:UIControlStateNormal];
        [_familymarkBtn setTitle:@"我的家族" forState:UIControlStateNormal];
        _familymarkBtn.enabled = NO;
        _familymarkBtn.hidden = YES;
    }
    return _familymarkBtn;
}

- (UIImageView *)onlineImg
{
    if(!_onlineImg){
        _onlineImg = [UIImageView new];
        [self.contentView addSubview:_onlineImg];
        _onlineImg.clipsToBounds = YES;
        _onlineImg.layer.cornerRadius = 6;
        _onlineImg.layer.borderColor = UIColor.whiteColor.CGColor;
        _onlineImg.layer.borderWidth = 2;
        _onlineImg.backgroundColor = [UIColor colorWithHexString:@"00c6ab"];
    }
    return _onlineImg;
}



@end
