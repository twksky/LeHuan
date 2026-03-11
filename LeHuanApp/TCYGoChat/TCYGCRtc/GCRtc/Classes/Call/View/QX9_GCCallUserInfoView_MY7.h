//
//  QX9_GCCallUserInfoView_MY7.h
//  GCRtc
//
//  Created by Apple on 2023/7/7.
//

#import <UIKit/UIKit.h>

@class GCUserModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCCallUserInfoView_MY7 : UIView


- (void)updateUserInfo:(GCUserModel *)remoteUser;

@end

NS_ASSUME_NONNULL_END
