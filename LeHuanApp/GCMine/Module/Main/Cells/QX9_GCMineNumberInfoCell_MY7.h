//
//  QX9_GCMineNumberInfoCell_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/11/1.
//

#import <UIKit/UIKit.h>
#import "GCMineHeader.h"

NS_ASSUME_NONNULL_BEGIN
@class QX9_GCMyPageModel_MY7,QX9_GCVisitMeInfo_MY7;

@interface QX9_GCMineNumberInfoCell_MY7 : UITableViewCell
- (void)updateCell:(QX9_GCMyPageModel_MY7 *)myPage;
@property (nonatomic, copy)void(^operationHandler)(GCMineOption option);

- (void)updateVisitMeInfo:(QX9_GCVisitMeInfo_MY7 *)visitInfo;


@end

NS_ASSUME_NONNULL_END
