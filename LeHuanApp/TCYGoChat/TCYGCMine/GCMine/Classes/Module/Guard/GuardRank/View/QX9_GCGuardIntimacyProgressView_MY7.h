//
//  GCGuardIntimacyProgressView.h
//  GCMine
//
//  Created by pst on 2022/2/28.
//
//  守护亲密度进度条
#import <UIKit/UIKit.h>
#import <GCPublic/GCUserDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardIntimacyProgressView_MY7 : UIView
/*
 * 更新data
 * targetUserId:目标用户信息
 * guardianModel:守护信息
 */
-(void)updateWithTargetUserId:(int64_t)targetUserId guardianModel:(GCGuardianModel *)guardianModel;
@end

NS_ASSUME_NONNULL_END
