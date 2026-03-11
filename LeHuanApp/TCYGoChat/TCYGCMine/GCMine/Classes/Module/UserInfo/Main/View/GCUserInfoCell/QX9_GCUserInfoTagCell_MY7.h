//
//  GCUserInfoTagCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
// 个人中心 用户资料 标签显示

#import <UIKit/UIKit.h>
#import "QX9_GCUserInfoBaseCell_MY7.h"
#import <GCPublic/GCUserModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoTagCell_MY7 : QX9_GCUserInfoBaseCell_MY7

/// 设置数据
/// @param userInfo 数据
- (void)setCellData:(GCUserModel *)userInfo title:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
