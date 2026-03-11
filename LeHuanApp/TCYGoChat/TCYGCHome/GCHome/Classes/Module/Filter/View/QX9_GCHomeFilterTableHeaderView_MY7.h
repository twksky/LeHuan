//
//  GCHomeFilterTableHeaderView.h
//  AFBrowser
//
//  Created by pst on 2022/2/10.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCHomeFilterTableHeaderView_MY7 : UIView

/** 点击搜索 */
@property (nonatomic, copy) void(^didSearchActionHandle)(NSString *account);
@end

NS_ASSUME_NONNULL_END
