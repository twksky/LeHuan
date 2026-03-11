//
//  GCIntimacyLevelTableViewCell.h
//  GCIM
//
//  Created by 无涯 on 2022/8/3.
//
//  亲密度等级Cell

#import <UIKit/UIKit.h>

@class QX9_GCIntimacyItemModel_MY7;

@interface QX9_GCIntimacyLevelTableViewCell_MY7 : UITableViewCell

/// 绑定数据
- (void)attachData:(QX9_GCIntimacyItemModel_MY7 *)data level:(NSInteger)level atIndexPath:(NSIndexPath *)indexPath;


@end



