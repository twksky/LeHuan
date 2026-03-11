//
//  GCReportCenterTableViewCell.h
//  GCReport
//
//  Created by alfie on 2022/8/2.
//
//  举报中心Cell

#import <UIKit/UIKit.h>

@class QX9_GCReportModel_MY7;

@interface QX9_GCReportCenterTableViewCell_MY7 : UITableViewCell

/// 绑定数据
- (void)attachData:(QX9_GCReportModel_MY7 *)data atIndexPath:(NSIndexPath *)indexPath;

@end



