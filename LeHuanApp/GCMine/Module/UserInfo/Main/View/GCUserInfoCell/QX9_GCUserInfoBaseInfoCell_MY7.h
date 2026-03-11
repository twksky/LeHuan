//
//  GCUserInfoBaseInfoCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
// 用户信息 基本资料

#import "QX9_GCUserInfoBaseCell_MY7.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoBaseInfoCell_MY7 : QX9_GCUserInfoBaseCell_MY7


/// 获取基础资料展示数组【主要用于外部判断是否有值】
/// @param userInfo 用户信息
+ (NSMutableArray *)getBaseInfoArrWithUserInfo:(TAUserModel *)userInfo;

/// 设置数据
/// @param cellData 数据
- (void)setCellData:(TAUserModel *)userInfo title:(NSString *)title;

@end

NS_ASSUME_NONNULL_END
