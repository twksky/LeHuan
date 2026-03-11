//
//  GCGuardListTableViewCell.h
//  AFBrowser
//
//  Created by pst on 2022/3/1.
//
//  守护我/我守护 cell
#import <UIKit/UIKit.h>
#import <GCPublic/GCUserDetailModel.h>
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCGuardListTableViewCell_MY7 : UITableViewCell


/*
 * 更新data
 * 守护信息：guardianModel
 * 当前row的arr
 * 当前的索引
 */
-(void)updateWithGuardianModel:(GCGuardianModel *)guardianModel rowArr:(NSMutableArray *)rowArr indexPath:(NSIndexPath *)indexPath;
@end

NS_ASSUME_NONNULL_END
