//
//  GCGuardRankListTableViewCell.h
//  GCMine
//
//  Created by pst on 2022/2/26.
//
//  守护排行榜cell
#import <UIKit/UIKit.h>
@class GCGuardianModel;

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardRankListTableViewCell_MY7 : UITableViewCell

/*
 * 更新数据
 indexPath：索引
 model ：数据
 guardianModel：当前的守护天使
 */
-(void)updateWithIndexpath:(NSIndexPath *)indexPath model:(GCGuardianModel *)model guardianModel:(GCGuardianModel *)guardianModel;
@end

NS_ASSUME_NONNULL_END
