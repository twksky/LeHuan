//
//  GCGuardListProgressView.h
//  AFBrowser
//
//  Created by pst on 2022/3/1.
//
//  守护列表进度条View
#import <UIKit/UIKit.h>
#import <GCPublic/GCUserDetailModel.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardListProgressView_MY7 : UIView


/*
 * 更新data
 * fullWidth:总长度
 * guardianModel:守护信息
 */
-(void)updateWithFullWith:(CGFloat)fullWidth guardianModel:(GCGuardianModel *)guardianModel;
@end

NS_ASSUME_NONNULL_END
