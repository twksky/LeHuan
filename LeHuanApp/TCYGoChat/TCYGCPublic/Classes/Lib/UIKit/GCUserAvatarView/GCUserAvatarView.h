//
//  GCUserAvatarView.h
//  GCPublic
//
//  Created by alfie on 2022/1/18.
//
//  用户头像

#import <UIKit/UIKit.h>
#if __has_include(<GCPublic/GCPublic.h>)
#import <GCPublic/GCPublic.h>
#else
#import "GCPublic.h"
#endif

@interface GCUserAvatarView : UIView

/** 头像 */
@property (nonatomic, strong) UIImageView            *avatarImgView;

/** 头像框装扮 */
@property (nonatomic, strong) UIImageView            *avatarDressImgView;

/** Json动画 */
@property (nonatomic, strong) MOAnimationView        *animationView;

/** 设置头像的大小，默认跟随父视图 */
@property (nonatomic, assign) CGFloat avatarSize;

/** 头像 */
@property (nonatomic, copy) NSString  *avatar;

/** 头像装扮 */
@property (nonatomic, copy) NSString  *avatarDress;

/// 开始动画
- (void)startAnimating;

/// 结束动画
- (void)stopAnimating;

@end



