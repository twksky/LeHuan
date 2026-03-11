//
//  QX9_GCOpenTreasureBoxView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2023/7/13.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@interface QX9_GCOpenTreasureBoxView_MY7 : UIView

@property (nonatomic, copy)void (^bottomHandler)(NSInteger index);

- (void)updateData:(NSString *)iconUrl;
@end

NS_ASSUME_NONNULL_END
