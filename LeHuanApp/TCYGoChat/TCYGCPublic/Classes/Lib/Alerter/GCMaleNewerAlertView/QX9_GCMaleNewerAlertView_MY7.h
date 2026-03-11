//
//  QX9_GCMaleNewerAlertView_MY7.h
//  AFBrowser
//
//  Created by Apple on 2024/1/17.
//

#import <UIKit/UIKit.h>

NS_ASSUME_NONNULL_BEGIN

@class QX9_GCFreeCardModel_MY7;

@interface QX9_GCMaleNewerAlertView_MY7 : UIView


+ (void)showAlertWithModel:(QX9_GCFreeCardModel_MY7 *)freeCard
                   handler:(void(^)(NSInteger index))handler;

@property (nonatomic, copy)void(^btnHandler)(NSInteger index);

@property (nonatomic, copy)void(^closeHandler)(void);
//+ (void)showAlertView:(void(^)(NSInteger index))handler;

@end

NS_ASSUME_NONNULL_END
