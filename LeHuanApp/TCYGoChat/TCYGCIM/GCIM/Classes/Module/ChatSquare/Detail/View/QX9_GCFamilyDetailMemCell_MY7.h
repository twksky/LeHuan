//
//  GCFamilyDetailMemCell.h
//  AFBrowser
//
//  Created by Yufei on 2022/2/10.
//
// 家族详情 成员cell

#import <UIKit/UIKit.h>

@class GCFamilyDetailModel,GCFamilyMemberModel;
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCFamilyDetailMemCell_MY7 : UITableViewCell

/// 成员项点击
@property (nonatomic, copy) void(^itemClickBlk)(GCFamilyMemberModel * mem);

- (void)setCellData:(GCFamilyDetailModel *)data;



@end

NS_ASSUME_NONNULL_END
