//
//  GCUserInfoPopView.h
//  AFBrowser
//
//  Created by xqh on 2022/4/13.
//
// 语聊房 用户信息 内容页面

#import <UIKit/UIKit.h>
#import <GCPublic/GCDefines_Enum.h>
#import "QX9_GCUserInfoPopViewModel_MY7.h"

@class GCUserModel,GCUserInfoPopView;
NS_ASSUME_NONNULL_BEGIN



@protocol QX9_GCUserInfoPopViewDelegate_MY7 <NSObject>

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickFunctionType:(GCUserInfoFuncType)funcType;

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickFamily:(int64_t)familyId;

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickGoUserDetail:(int64_t)userId;

- (void)userInfoPopView:(GCUserInfoPopView *)popView didClickAuctionHistory:(int64_t)userId;
@end



@interface GCUserInfoPopView : UIView

@property (nonatomic, weak) id<QX9_GCUserInfoPopViewDelegate_MY7> delegate;

- (void)attachData:(GCUserModel *)user functionTypeArray:(NSArray *)array;
- (void)attachViewModel:(QX9_GCUserInfoPopViewModel_MY7 *)viewModel functionTypeArray:(NSArray *)array;

+ (int)userBaseInfoLineWithUser:(GCUserModel *)user;

//+ (void)showWithData:(GCUserDetailModel *)userDetail functionTypeArray:(NSArray *)array inView:(UIView *)view;

@end

NS_ASSUME_NONNULL_END
