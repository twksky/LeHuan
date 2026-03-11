//
//  GCEditInfoCellFactory.h
//  GCMine
//
//  Created by pst on 2022/1/28.
//
//  编辑资料cell 工厂类
#import <Foundation/Foundation.h>
#import "QX9_GCEditInfoBaseTableViewCell_MY7.h"
#import "QX9_GCEditInfoItemModel_MY7.h"
NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCEditInfoCellFactory_MY7 : NSObject

+(QX9_GCEditInfoBaseTableViewCell_MY7 *)tableView:(UITableView *)tableView itemModel:(QX9_GCEditInfoItemModel_MY7 *)itemModel;
@end

NS_ASSUME_NONNULL_END
