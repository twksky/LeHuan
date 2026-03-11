//
//  GCGuardInfoView.h
//  GCMine
//
//  Created by pst on 2022/2/28.
//
//  守护信息 (进度条/守护天数等)
#import <UIKit/UIKit.h>
#import <GCPublic/GCUserDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardInfoView_MY7 : UIView
/*
 * 更新data
 * targetUser:目标用户信息
 * guardianModel:守护信息
 */
-(void)updateWithTargetUser:(GCUserModel *)targetUser guardianModel:(GCGuardianModel *)guardianModel;

//点击切换守护按钮
@property (nonatomic, copy) void(^didGuardBtnActionHandler)(void);
@end

NS_ASSUME_NONNULL_END
