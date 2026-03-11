//
//  QX9_GCMineSecondOpCell_MY7.h
//  GCMine
//
//  Created by Apple on 2024/1/23.
//

#import <UIKit/UIKit.h>
#import "GCMineHeader.h"

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCMineSecondOpCell_MY7 : UITableViewCell

@property (nonatomic, copy)void(^operationHandler)(GCMineOption option);

@property (nonatomic ,strong)NSArray *dataArray;

@end

NS_ASSUME_NONNULL_END
