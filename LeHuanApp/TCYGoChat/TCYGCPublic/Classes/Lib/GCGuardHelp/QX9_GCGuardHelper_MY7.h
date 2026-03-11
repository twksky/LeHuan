//
//  GCGuardHelper.h
//  AFBrowser
//
//  Created by pst on 2022/3/24.
//
//  守护工具类
#import <Foundation/Foundation.h>
#import <GCPublic/GCUserDetailModel.h>
#import <UIKit/UIKit.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardHelper_MY7 : NSObject
/// 获取守护天使等级对应的图片
/// @param guardianModel 守护天使
/// @param isSmall 是否是使用小头像 （弹窗：小图；页面/单个弹窗的头像：大图）
+(UIImage *)getGuardianImageWithGuardianModel:(GCGuardianModel *)guardianModel isSmall:(BOOL)isSmall;
@end

NS_ASSUME_NONNULL_END
