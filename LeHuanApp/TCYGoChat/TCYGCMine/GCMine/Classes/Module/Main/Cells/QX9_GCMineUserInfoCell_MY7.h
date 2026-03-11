//
//  QX9_GCMineUserInfoCell_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import <UIKit/UIKit.h>
#import "QX9_GCMineHeader_MY7.h"

NS_ASSUME_NONNULL_BEGIN
@class GCUserModel;
@interface QX9_GCMineUserInfoCell_MY7 : UITableViewCell
@property (nonatomic, copy)void(^operationHandler)(GCMineOption option);

- (void)updateCell:(GCUserModel *)user;
@end

NS_ASSUME_NONNULL_END
