//
//  QX9_GCSubPersonMomentViewController_MY7.h
//  GCMine
//
//  Created by Apple on 2024/3/26.
//

#import "LHOCBaseViewController.h"
#import "JXPagerView.h"
NS_ASSUME_NONNULL_BEGIN

@class GCUserDetailModel;

@interface QX9_GCSubPersonMomentViewController_MY7 : LHOCBaseViewController<JXPagerViewListViewDelegate>


- (void)startLoadDataWithUser:(GCUserDetailModel *)userDetail;

@end

NS_ASSUME_NONNULL_END
