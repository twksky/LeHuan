//
//  GCDisplayUserView.m
//  GCPublic
//
//  Created by alfie on 2022/4/19.
//

#import "QX9_GCDisplayUserView_MY7.h"
#import <GCPublic/GCPublic.h>
#import "GCUserModel+Logic.h"

@interface QX9_GCDisplayUserView_MY7 ()

/** 头像 */
@property (nonatomic, strong) UIImageView   *avatarImgView;

/** 族长icon */
@property (nonatomic, strong) UIImageView   *roleImgView;

/** 贵族 */
@property (nonatomic, strong) UIImageView   *nobleImgView;

/** 土豪魅力等级图片 */
@property (nonatomic, strong) UIImageView   *levelImgView;

/** 房间角色 */
@property (nonatomic, strong) UIImageView   *roomRoleImgView;

/** 土豪魅力等级文本 */
@property (nonatomic, strong) UILabel       *levelLb;

/** 昵称 */
@property (nonatomic, strong) UILabel       *nicknameLb;

///娱乐房 家族名
@property (nonatomic, strong) UIButton    *familyNameBtn;
/// 娱乐房 家族角色
@property (nonatomic, strong) UIButton *familyRoleBtn;

@end


@implementation QX9_GCDisplayUserView_MY7

#pragma mark - Getter
/// 用户头像
- (UIImageView *)avatarImgView {
    if (!_avatarImgView) {
        _avatarImgView = UIImageView.new;
        [_avatarImgView roundCornerRadius:8 borderWidth:0 borderColor:nil];
        _avatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        [self addSubview:_avatarImgView];
    }
    return _avatarImgView;
}

/// 族长Icon
- (UIImageView *)roleImgView {
    if (!_roleImgView) {
        _roleImgView = UIImageView.new;
        [self addSubview:_roleImgView];
    }
    return _roleImgView;
}

/// 贵族等级Icon
- (UIImageView *)nobleImgView {
    if (!_nobleImgView) {
        _nobleImgView = UIImageView.new;
        [self addSubview:_nobleImgView];
    }
    return _nobleImgView;
}

/// 土豪魅力等级Icon
- (UIImageView *)levelImgView {
    if (!_levelImgView) {
        _levelImgView = UIImageView.new;
        [self addSubview:_levelImgView];
    }
    return _levelImgView;
}

/// 房间角色
- (UIImageView *)roomRoleImgView {
    if (!_roomRoleImgView) {
        _roomRoleImgView = UIImageView.new;
        [self addSubview:_roomRoleImgView];
    }
    return _roomRoleImgView;
}

/// 土豪魅力等级文本
- (UILabel *)levelLb {
    if (!_levelLb) {
        _levelLb = [[UILabel.new makeTextColor:UIColor.whiteColor] makeFont:GCFont_GilroyExtraBoldItalic(7)];
        [self addSubview:_levelLb];
        [_levelLb mas_makeConstraints:^(MASConstraintMaker *make) {
            
            make.centerX.equalTo(self.levelImgView.mas_right).offset(-6.5);
            make.centerY.offset(0);
        }];
    }
    return _levelLb;
}

/// 昵称
- (UILabel *)nicknameLb {
    if (!_nicknameLb) {
        _nicknameLb = [[UILabel.new makeTextColor:GCColor_Yellow] makeFont:GCFont_Regular(13)];
        [self addSubview:_nicknameLb];
    }
    return _nicknameLb;
}

- (UIButton *)familyNameBtn {
    if (!_familyNameBtn) {
        _familyNameBtn = [UIButton new];
        [_familyNameBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 2, 0, 2)];
        [_familyNameBtn setTitleColor:GCColorFromStringA(@"#FFFFFF", .9) forState:UIControlStateNormal];
        _familyNameBtn.titleLabel.font = GCFont_Regular(9);
        [self addSubview:_familyNameBtn];
    }
    return _familyNameBtn;
}


- (UIButton *)familyRoleBtn {
    if (!_familyRoleBtn) {
        _familyRoleBtn = [UIButton new];
        [_familyRoleBtn setContentEdgeInsets:UIEdgeInsetsMake(0, 2, 0, 0)];
        [_familyRoleBtn setTitleColor:GCColorFromStringA(@"#FFFFFF", .9) forState:UIControlStateNormal];
        _familyRoleBtn.titleLabel.font = GCFont_Regular(9);
        [_familyRoleBtn setBackgroundImage:[GCRoomModuleService imageNamed:@"room_msg_user_familyLeft"] forState:UIControlStateNormal];
        [self addSubview:_familyRoleBtn];
    }
    return _familyRoleBtn;
}


#pragma mark - 展示家族语聊房样式
- (void)attachFamilyAudioRoomUserMsg:(GCMessage *)msg {
    
    int offset = 2;
    UIView *lastView;
    GCMessageExt *ext = msg.ext;
    
    // 用户头像
    [self.avatarImgView sd_setImageWithURL:MWURL(ext.avatar) placeholderImage:PlaceholderImage_UserAvatar];
    lastView = self.avatarImgView;
    [self.avatarImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.left.offset(0);
        make.centerY.offset(0);
        make.width.height.offset(16);
    }];
    
    // 角色标识
    switch (ext.familyRole) {
        case GCFamilyMemberRoleTypeLeader:
            self.roleImgView.image = [GCRoomModuleService imageNamed:@"room_familyRole_leader"];
            break;
            
        case GCFamilyMemberRoleTypeDeputyLeader:
            self.roleImgView.image = [GCRoomModuleService imageNamed:@"room_familyRole_deputyLeader"];
            break;

        case GCFamilyMemberRoleTypeElder:
            self.roleImgView.image = [GCRoomModuleService imageNamed:@"room_familyRole_elder"];
            break;

        default:
            _roleImgView.image = nil;
            break;
    }
    if (_roleImgView.image) {
        [self.roleImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            
            if (lastView) {
                make.left.equalTo(lastView.mas_right).offset(offset);
            } else {
                make.left.offset(0);
            }
            make.centerY.offset(0);
            make.width.height.offset(12);
        }];
        lastView = self.roleImgView;
    }
    
    // 财富魅力等级
    int64_t level = (ext.gender == GCGenderTypeMale) ? ext.wealthLevel : ext.charmLevel;
    if (level > 0) {
        self.levelImgView.image = ext.levelIconImage;
        self.levelLb.text = [NSString stringWithFormat:@"%lld", level];
        [self.levelImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            if (lastView) {
                make.left.equalTo(lastView.mas_right).offset(offset);
            } else {
                make.left.offset(0);
            }
            make.centerY.offset(0);
            make.width.offset(level > 9 ? 28 : 23);
            make.height.offset(16);
        }];
        lastView = self.levelImgView;
    } else {
        _levelImgView.image = nil;
        _levelLb.text = @"";
    }

    // 贵族等级
    if (ext.nobleLevel > 0) {
        [self.nobleImgView sd_setImageWithURL:[NSURL URLWithString:ext.nobleIcon ?: @""]];
        [self.nobleImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            if (lastView) {
                make.left.equalTo(lastView.mas_right).offset(offset);
            } else {
                make.left.offset(0);
            }
            make.centerY.offset(0);
            make.width.height.offset(16);
        }];
        lastView = self.nobleImgView;
    } else {
        _nobleImgView.image = nil;
    }
    /// 移除无效视图
    MWRemoveView(_roomRoleImgView);
    MWRemoveView(_familyNameBtn);
    MWRemoveView(_familyRoleBtn);

}


#pragma mark - 展示娱乐语聊房样式
- (void)attachPlayAudioRoomUserMsg:(GCMessage *)msg {
    
    int offset = 2;
    UIView *lastView;
    GCMessageExt *ext = msg.ext;
    // 用户头像
    [self.avatarImgView sd_setImageWithURL:MWURL(ext.avatar) placeholderImage:PlaceholderImage_UserAvatar];
    lastView = self.avatarImgView;
    [self.avatarImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
        
        make.left.offset(0);
        make.centerY.offset(0);
        make.width.height.offset(16);
    }];
    
    // 财富魅力等级
    int64_t level = (ext.gender == GCGenderTypeMale) ? ext.wealthLevel : ext.charmLevel;
    if (level > 0) {
        self.levelImgView.image = ext.levelIconImage;
        self.levelLb.text = [NSString stringWithFormat:@"%lld", level];
        [self.levelImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            if (lastView) {
                make.left.equalTo(lastView.mas_right).offset(offset);
            } else {
                make.left.offset(0);
            }
            make.centerY.offset(0);
            make.width.offset(level > 9 ? 28 : 23);
            make.height.offset(16);
        }];
        lastView = self.levelImgView;
    } else {
        _levelImgView.image = nil;
        _levelLb.text = @"";
    }

    // 贵族等级
    if (ext.nobleLevel > 0) {
        [self.nobleImgView sd_setImageWithURL:[NSURL URLWithString:ext.nobleIcon ?: @""]];
        [self.nobleImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            if (lastView) {
                make.left.equalTo(lastView.mas_right).offset(offset);
            } else {
                make.left.offset(0);
            }
            make.centerY.offset(0);
            make.width.height.offset(16);
        }];
        lastView = self.nobleImgView;
    } else {
        _nobleImgView.image = nil;
    }
    
    // 房间角色
    switch (ext.roomRole) {
        case GCRoomRoleOwner:
            self.roomRoleImgView.image = [GCRoomModuleService imageNamed:@"room_message_owner"];
            break;
            
        case GCRoomRoleAdmin:
            self.roomRoleImgView.image = [GCRoomModuleService imageNamed:@"room_message_admin"];
            break;

        default:
            _roomRoleImgView.image = nil;
            break;
    }
    if (_roomRoleImgView.image) {
        [self.roomRoleImgView mas_remakeConstraints:^(MASConstraintMaker *make) {
            if (lastView) {
                make.left.equalTo(lastView.mas_right).offset(offset);
            } else {
                make.left.offset(0);
            }
            make.centerY.offset(0);
            make.width.offset(18);
            make.height.offset(11);
        }];
        lastView = self.roomRoleImgView;
    }
    /// 移除无效视图
    MWRemoveView(_roleImgView);
    
    if (msg.ext.familyName.length) {

        [self.familyNameBtn setTitle:msg.ext.familyName forState:UIControlStateNormal];
        if (msg.ext.familyRole > GCFamilyMemberRoleTypeNormal) {
            NSString *roleStr = @"";
            switch (msg.ext.familyRole) {
                case GCFamilyMemberRoleTypeLeader:
                    roleStr = @"族长";
                    break;
                case GCFamilyMemberRoleTypeDeputyLeader:
                    roleStr = @"副族长";
                    break;
                case GCFamilyMemberRoleTypeElder:
                    roleStr = @"长老";
                    break;

                default:
                    break;
            }
            [self.familyRoleBtn setTitle:roleStr forState:UIControlStateNormal];
            [self.familyRoleBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(lastView.mas_right).offset(2);
                make.centerY.offset(0);
                make.top.bottom.equalTo(self.familyNameBtn);
            }];
            
            [self.familyNameBtn setBackgroundImage:[GCRoomModuleService imageNamed:@"room_msg_user_familyRight"] forState:UIControlStateNormal];
            [self.familyNameBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(self.familyRoleBtn.mas_right);
                make.centerY.offset(0);
                make.height.mas_equalTo(11);
            }];
            
        } else {
            MWRemoveView(_familyRoleBtn);
            [self.familyNameBtn setBackgroundImage:[GCRoomModuleService imageNamed:@"room_msg_user_familyBg"] forState:UIControlStateNormal];
            [self.familyNameBtn mas_remakeConstraints:^(MASConstraintMaker *make) {
                make.left.equalTo(lastView.mas_right).offset(2);
                make.centerY.offset(0);
                make.height.mas_equalTo(11);
            }];
        }
        lastView = self.familyNameBtn;
    } else {
        MWRemoveView(_familyNameBtn);
        MWRemoveView(_familyRoleBtn);
    }
}

@end
