//
//  QX9_GCMineUserInfoCell_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import <UIKit/UIKit.h>
#import "GCMineHeader.h"

NS_ASSUME_NONNULL_BEGIN
@class TAUserModel;
@interface QX9_GCMineUserInfoCell_MY7 : UITableViewCell
@property (nonatomic, copy)void(^operationHandler)(GCMineOption option);

- (void)updateCell:(TAUserModel *)user;
@end

NS_ASSUME_NONNULL_END
