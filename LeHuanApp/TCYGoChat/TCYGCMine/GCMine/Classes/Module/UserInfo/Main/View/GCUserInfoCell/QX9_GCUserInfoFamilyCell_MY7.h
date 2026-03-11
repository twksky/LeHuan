//
//  GCUserInfoFamilyCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
//  用户详情 家族

#import "QX9_GCUserInfoBaseCell_MY7.h"
#import <GCPublic/GCUserDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoFamilyCell_MY7 : QX9_GCUserInfoBaseCell_MY7


/// 设置数据
/// @param family 数据
- (void)setCellData:(GCFamilyModel *)family title:(NSString *)title;
@end

NS_ASSUME_NONNULL_END
