//
//  GCGuardNicknameLabelView.h
//  GCMine
//
//  Created by pst on 2022/2/28.
//
//  昵称、标签view
#import <UIKit/UIKit.h>
#import <GCPublic/GCPublic.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardNicknameLabelView_MY7 : UIView
/* data */
@property(nonatomic,strong)GCUserModel *userModel;

//点击用户详情回调
@property (nonatomic, copy) void(^didUserDetailActionHandler)(int64_t userId);
@end

NS_ASSUME_NONNULL_END
