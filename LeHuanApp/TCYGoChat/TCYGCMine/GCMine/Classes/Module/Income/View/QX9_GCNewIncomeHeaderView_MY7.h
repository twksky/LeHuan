//
//  QX9_GCNewIncomeHeaderView_MY7.h
//  GCMine
//
//  Created by Apple on 2024/3/14.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN
@class GCWallet,GCWallethefu;
@interface QX9_GCNewIncomeHeaderView_MY7 : UIView

//@property (nonatomic, copy)void(^opHandler)(NSInteger index);

//@property (nonatomic, copy)void(^secondHandler)(NSInteger index);

- (void)updateWithWalletData:(GCWallet *)walletData;
+ (CGFloat)height;

@property (nonatomic, strong) GCWallethefu * model;

@end

NS_ASSUME_NONNULL_END
