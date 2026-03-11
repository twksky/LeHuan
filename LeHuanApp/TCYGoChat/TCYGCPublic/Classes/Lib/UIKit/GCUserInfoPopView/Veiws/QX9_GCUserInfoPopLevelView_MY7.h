//
//  GCUserInfoPopLevelView.h
//  AFBrowser
//
//  Created by xqh on 2022/4/13.
//
//  语聊房 - 用户信息 - 土豪、魅力、贵族等级

#import <UIKit/UIKit.h>
#import <GCPublic/QX9_GCSignView_MY7.h>

@class GCUserModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoPopLevelView_MY7 : UIView

- (void)attachData:(GCUserModel *)user;

@end

@interface GCUserInfoPopLevelItemView : UIButton

@property (nonatomic, strong) UILabel *signLab;
@property (nonatomic, strong) UIImageView *bgRightImgV;
@property (nonatomic, strong) QX9_GCSignView_MY7 *signView;

- (void)setDataWithType:(GCSignViewType)type level:(NSString *)level iconUrl:(NSString *)iconUrl;

@end

NS_ASSUME_NONNULL_END
