//
//  GCUserAvatarView.h
//  GCPublic
//
//  Created by apple on 2022/1/18.
//
//  用户头像

#import <UIKit/UIKit.h>
#import "GCPublic.h"

@interface GCUserAvatarView : UIView

/** 头像 */
@property (nonatomic, strong) UIImageView            *avatarImgView;

/** 头像框装扮 */
@property (nonatomic, strong) UIImageView            *avatarDressImgView;

/** 设置头像的大小，默认跟随父视图 */
@property (nonatomic, assign) CGFloat avatarSize;

/** 头像 */
@property (nonatomic, copy) NSString  *avatar;

/** 头像装扮 */
@property (nonatomic, copy) NSString  *avatarDress;


- (void)setAvatarImage:(UIImage *)aImage;

@end



