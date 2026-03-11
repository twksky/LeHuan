//
//  GCNewCommentTableViewCell.h
//  GCMoment
//
//  Created by Apple on 2024/12/31.
//

#import <UIKit/UIKit.h>

@interface GCNewCommentTableViewCell : UITableViewCell
+ (instancetype)cellWithTableView:(UITableView *)tableView;
+ (float)getCell:(QX9_GCMomentModel_MY7 *)model;
@property(nonatomic,strong)QX9_GCMomentModel_MY7 *model;
@end

