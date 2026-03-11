//
//  GCUserInfoIntroduceCell.h
//  GCMine
//
//  Created by Yufei on 2022/1/18.
//
//  用户详情 自我介绍cell

#import "QX9_GCUserInfoBaseCell_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCUserInfoIntroduceCell_MY7 : QX9_GCUserInfoBaseCell_MY7

/// 图片点击回调
@property (nonatomic, copy) void(^itemImgClickBlk)(NSString * imgUrl,int index);
/// 设置数据
/// @param userInfo 数据
/// @param statusTitle 审核中，显示“审核中”，否则空
- (void)setCellData:(TAUserModel *)userInfo title:(NSString *)title statusTitle:(NSString *)statusTitle;


- (UIView *)getBrowerIndex:(NSInteger)index;
@end

NS_ASSUME_NONNULL_END
