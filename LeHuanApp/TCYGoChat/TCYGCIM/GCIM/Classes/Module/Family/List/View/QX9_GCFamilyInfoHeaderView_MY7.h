//
//  GCFamilyInfoHeaderView.h
//  GCIM
//
//  Created by Yufei on 2022/2/11.
//
// 家族列表页，我的家族信息 头部显示

#import <UIKit/UIKit.h>
#import <GCPublic/GCFamilyDetailModel.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyInfoHeaderView_MY7 : UIView

/// 去家族详情
@property (nonatomic, copy) void(^goDetailBlk)(int64_t familyId);
/// 成员项点击
@property (nonatomic, copy) void(^itemClickBlk)(GCFamilyMemberModel * mem);

- (void)setInfoData:(GCFamilyDetailModel *)data;

@end

NS_ASSUME_NONNULL_END
