//
//  GCUserAvatarView.m
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//

#import "GCUserAvatarView.h"

@interface GCUserAvatarView ()


@end


@implementation GCUserAvatarView

#pragma mark - Getter
/// json
- (MOAnimationView *)animationView {
    if (!_animationView) {
        _animationView = [[MOAnimationView alloc] initWithFrame:CGRectZero];
        [_animationView makebackgroundBehavior:MOLottieBehaviorTypePauseAndRestore];
        [_animationView makeContentModel:UIViewContentModeScaleAspectFill];
        [_animationView makeAnimationWithName:@"speaking" subdirectory:@"Json" bundle:GCRoomModuleService.assetsBundle];
        [self addSubview:_animationView];
//        [self insertSubview:_animationView atIndex:0];
        [_animationView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _animationView;
}

/// 头像
- (UIImageView *)avatarImgView {
    if (!_avatarImgView) {
        _avatarImgView = UIImageView.new;
        _avatarImgView.contentMode = UIViewContentModeScaleAspectFill;
        [self addSubview:_avatarImgView];
        if (_avatarSize > 0) {
            [_avatarImgView roundCornerRadius:_avatarSize/2.0 borderWidth:0 borderColor:nil];
            [_avatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.center.offset(0);
                make.width.height.offset(_avatarSize);
            }];
        } else {
            [_avatarImgView mas_makeConstraints:^(MASConstraintMaker *make) {
                make.edges.offset(0);
            }];
        }
    }
    return _avatarImgView;
}

/// 头像装扮
- (UIImageView *)avatarDressImgView {
    if (!_avatarDressImgView) {
        _avatarDressImgView = UIImageView.new;
        _avatarDressImgView.contentMode = UIViewContentModeScaleAspectFill;
        [self addSubview:_avatarDressImgView];
        [_avatarDressImgView mas_makeConstraints:^(MASConstraintMaker *make) {
            make.edges.offset(0);
        }];
    }
    return _avatarDressImgView;
}

/// 设置头像
- (void)setAvatar:(NSString *)avatar {
    _avatar = avatar;
    if (!avatar.length) {
        self.avatarImgView.image = PlaceholderImage_UserAvatar;
        return;
    }
    [self.avatarImgView sd_setImageWithURL:[NSURL URLWithString:avatar ?: @""] placeholderImage:PlaceholderImage_UserAvatar];
}

/// 设置头像装扮
- (void)setAvatarDress:(NSString *)avatarDress {
    _avatarDress = avatarDress;
    if (!_avatarDress.length) {
        self.avatarDressImgView.image = nil;
        return;
    }
    _avatarDress = avatarDress;
    
#ifdef DEBUG
    [self.avatarDressImgView sd_setImageWithURL:[NSURL URLWithString:_avatarDress ?: @""] placeholderImage:[GCRoomModuleService imageNamed:@"debug_room_avatarDress"]];
#else
    [self.avatarDressImgView sd_setImageWithURL:[NSURL URLWithString:_avatarDress ?: @""]];
#endif
}

/// 开始动画
- (void)startAnimating {
    _animationView.hidden = NO;
    [self.animationView playWithPlayTimes:0 completeBlock:^(BOOL complete){}];
}

/// 结束动画
- (void)stopAnimating {
    [_animationView stop];
    _animationView.hidden = YES;
}

@end
